import { getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { logger } from "firebase-functions";

import {
  computeReachedLevels,
  getAlertId,
  getPeriod,
  LimitData,
  TransactionData,
} from "./limit_calc";

const db = getFirestore();

export async function checkPeriod(userId: string, period: string): Promise<void> {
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

  const reachedLevels = computeReachedLevels(
    transactionsSnapshot.docs.map((doc) => doc.data() as TransactionData),
    limitsSnapshot.docs.map((doc) => doc.data() as LimitData),
    period,
  );

  for (const { category, level, spent, limit: maximum } of reachedLevels) {
    const alertRef = userRef
      .collection("limitAlerts")
      .doc(getAlertId(period, category, level));
    if ((await alertRef.get()).exists) continue;

    await getMessaging().send({
      token,
      notification: {
        title: "Alerta de limite",
        body: `Voce atingiu ${level}% do limite de ${category}.`,
      },
      data: {
        route: "/notifications",
        limit_level: String(level),
        category,
        period,
      },
      android: { priority: "high" },
      apns: { payload: { aps: { sound: "default" } } },
    });

    await alertRef.set({
      category,
      period,
      level,
      spent,
      limit: maximum,
      sentAt: new Date(),
    });

    logger.info("Alerta de limite enviado", { userId, category, period, level });
  }
}

export const onTransactionWritten = onDocumentWritten(
  { document: "users/{userId}/transacoes/{transactionId}", region: "southamerica-east1" },
  async (event) => {
    const before = event.data?.before.data() as TransactionData | undefined;
    const after = event.data?.after.data() as TransactionData | undefined;
    const periods = new Set<string>();

    const beforePeriod = getPeriod(before);
    const afterPeriod = getPeriod(after);
    if (beforePeriod) periods.add(beforePeriod);
    if (afterPeriod) periods.add(afterPeriod);

    for (const period of periods) {
      await checkPeriod(event.params.userId, period);
    }
  },
);
