import { getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { logger } from "firebase-functions";

import {
  buildAlertText,
  computeCategorySpending,
  decideAlert,
  getAlertId,
  getPeriod,
  LimitData,
  TransactionData,
} from "./limit_calc";

const db = getFirestore();

/**
 * Reavalia as [categories] do [period] e envia push quando o gasto passou de
 * 50% do limite e subiu desde o último alerta. O último gasto alertado fica
 * em users/{uid}/limitAlerts/{periodo}_{categoria}.lastSpent e é gravado em
 * transação antes do envio: dois eventos simultâneos não mandam o mesmo push.
 */
export async function checkPeriod(
  userId: string,
  period: string,
  categories: Set<string>,
): Promise<void> {
  const userRef = db.collection("users").doc(userId);
  const [limitsSnapshot, transactionsSnapshot, userSnapshot] = await Promise.all([
    userRef.collection("limites").where("periodo", "==", period).get(),
    userRef.collection("transacoes").get(),
    userRef.get(),
  ]);

  const token = userSnapshot.data()?.fcmToken as string | undefined;
  if (!token) {
    logger.info("Usuario sem token FCM", { userId });
    return;
  }

  const spending = computeCategorySpending(
    transactionsSnapshot.docs.map((doc) => doc.data() as TransactionData),
    limitsSnapshot.docs.map((doc) => doc.data() as LimitData),
    period,
    categories,
  );

  for (const { category, spent, limit } of spending) {
    const alertRef = userRef.collection("limitAlerts").doc(getAlertId(period, category));

    const shouldSend = await db.runTransaction(async (tx) => {
      const snapshot = await tx.get(alertRef);
      const stored = Number(snapshot.data()?.lastSpent ?? 0);
      const lastSpent = Number.isFinite(stored) ? stored : 0;
      const decision = decideAlert(spent, limit, lastSpent);
      if (decision.lastSpent !== lastSpent || !snapshot.exists) {
        tx.set(
          alertRef,
          {
            category,
            period,
            limit,
            lastSpent: decision.lastSpent,
            updatedAt: new Date(),
            ...(decision.alert ? { lastAlertAt: new Date() } : {}),
          },
          { merge: true },
        );
      }
      return decision.alert;
    });
    if (!shouldSend) continue;

    const { title, body } = buildAlertText(category, spent, limit);
    await getMessaging().send({
      token,
      notification: { title, body },
      data: {
        route: "/notifications",
        category,
        period,
        spent: String(spent),
        limit: String(limit),
      },
      android: { priority: "high" },
      apns: { payload: { aps: { sound: "default" } } },
    });

    logger.info("Alerta de limite enviado", { userId, category, period, spent, limit });
  }
}

/** Mês e categoria de uma despesa (antes ou depois do evento). */
function expenseKey(data: TransactionData | undefined): [string, string] | undefined {
  if (!data || data.type !== "expense" || !data.category) return undefined;
  const period = getPeriod(data);
  return period ? [period, data.category] : undefined;
}

export const onTransactionWritten = onDocumentWritten(
  { document: "users/{userId}/transacoes/{transactionId}", region: "southamerica-east1" },
  async (event) => {
    const before = event.data?.before.data() as TransactionData | undefined;
    const after = event.data?.after.data() as TransactionData | undefined;

    // Só as categorias e meses afetados por esta escrita.
    const affected = new Map<string, Set<string>>();
    for (const key of [expenseKey(before), expenseKey(after)]) {
      if (!key) continue;
      const [period, category] = key;
      if (!affected.has(period)) affected.set(period, new Set());
      affected.get(period)!.add(category);
    }

    for (const [period, categories] of affected) {
      await checkPeriod(event.params.userId, period, categories);
    }
  },
);
