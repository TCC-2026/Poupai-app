import { DocumentData, getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { logger } from "firebase-functions";

const db = getFirestore();
const ALERT_LEVELS = [50, 80, 100] as const;

type TransactionData = {
  value?: number;
  category?: string;
  type?: string;
  date?: string | { toDate?: () => Date };
};

function asDate(value: TransactionData["date"]): Date | undefined {
  if (!value) return undefined;
  if (typeof value === "string") {
    const parsed = new Date(value);
    return Number.isNaN(parsed.getTime()) ? undefined : parsed;
  }
  if (typeof value.toDate === "function") return value.toDate();
  return undefined;
}

function getPeriod(data: DocumentData | undefined): string | undefined {
  if (!data) return undefined;
  const date = asDate(data.date as TransactionData["date"]);
  if (!date) return undefined;
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, "0")}`;
}

function getAlertId(period: string, category: string, level: number): string {
  return `${period}_${encodeURIComponent(category)}_${level}`;
}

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

  const expensesByCategory = new Map<string, number>();
  for (const transactionDoc of transactionsSnapshot.docs) {
    const transaction = transactionDoc.data() as TransactionData;
    const transactionPeriod = getPeriod(transaction);
    if (transaction.type !== "expense" || transactionPeriod !== period) continue;

    const category = transaction.category ?? "";
    const value = Number(transaction.value ?? 0);
    if (!category || !Number.isFinite(value)) continue;
    expensesByCategory.set(
      category,
      (expensesByCategory.get(category) ?? 0) + value,
    );
  }

  for (const limitDoc of limitsSnapshot.docs) {
    const limit = limitDoc.data();
    const category = String(limit.tipo ?? "");
    const maximum = Number(limit.limitemax ?? 0);
    if (!category || !Number.isFinite(maximum) || maximum <= 0) continue;

    const spent = expensesByCategory.get(category) ?? 0;
    const percentage = (spent / maximum) * 100;

    for (const level of ALERT_LEVELS) {
      if (percentage < level) continue;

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
}

export const onTransactionWritten = onDocumentWritten(
  { document: "users/{userId}/transacoes/{transactionId}", region: "southamerica-east1" },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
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
