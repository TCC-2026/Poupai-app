"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onTransactionWritten = void 0;
const firestore_1 = require("firebase-admin/firestore");
const messaging_1 = require("firebase-admin/messaging");
const firestore_2 = require("firebase-functions/v2/firestore");
const firebase_functions_1 = require("firebase-functions");
const db = (0, firestore_1.getFirestore)();
const ALERT_LEVELS = [50, 80, 100];
function asDate(value) {
    if (!value)
        return undefined;
    if (typeof value === "string") {
        const parsed = new Date(value);
        return Number.isNaN(parsed.getTime()) ? undefined : parsed;
    }
    if (typeof value.toDate === "function")
        return value.toDate();
    return undefined;
}
function getPeriod(data) {
    if (!data)
        return undefined;
    const date = asDate(data.date);
    if (!date)
        return undefined;
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, "0")}`;
}
function getAlertId(period, category, level) {
    return `${period}_${encodeURIComponent(category)}_${level}`;
}
async function checkPeriod(userId, period) {
    const userRef = db.collection("users").doc(userId);
    const [limitsSnapshot, transactionsSnapshot, userSnapshot] = await Promise.all([
        userRef.collection("limites").where("periodo", "==", period).get(),
        userRef.collection("transacoes").get(),
        userRef.get(),
    ]);
    const token = userSnapshot.data()?.fcmToken;
    if (!token) {
        firebase_functions_1.logger.info("Usuario sem token FCM", { userId });
        return;
    }
    const expensesByCategory = new Map();
    for (const transactionDoc of transactionsSnapshot.docs) {
        const transaction = transactionDoc.data();
        const transactionPeriod = getPeriod(transaction);
        if (transaction.type !== "expense" || transactionPeriod !== period)
            continue;
        const category = transaction.category ?? "";
        const value = Number(transaction.value ?? 0);
        if (!category || !Number.isFinite(value))
            continue;
        expensesByCategory.set(category, (expensesByCategory.get(category) ?? 0) + value);
    }
    for (const limitDoc of limitsSnapshot.docs) {
        const limit = limitDoc.data();
        const category = String(limit.tipo ?? "");
        const maximum = Number(limit.limitemax ?? 0);
        if (!category || !Number.isFinite(maximum) || maximum <= 0)
            continue;
        const spent = expensesByCategory.get(category) ?? 0;
        const percentage = (spent / maximum) * 100;
        for (const level of ALERT_LEVELS) {
            if (percentage < level)
                continue;
            const alertRef = userRef.collection("limitAlerts").doc(getAlertId(period, category, level));
            if ((await alertRef.get()).exists)
                continue;
            await (0, messaging_1.getMessaging)().send({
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
            await alertRef.set({ category, period, level, spent, limit: maximum, sentAt: new Date() });
            firebase_functions_1.logger.info("Alerta de limite enviado", { userId, category, period, level });
        }
    }
}
exports.onTransactionWritten = (0, firestore_2.onDocumentWritten)({ document: "users/{userId}/transacoes/{transactionId}", region: "southamerica-east1" }, async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    const periods = new Set();
    const beforePeriod = getPeriod(before);
    const afterPeriod = getPeriod(after);
    if (beforePeriod)
        periods.add(beforePeriod);
    if (afterPeriod)
        periods.add(afterPeriod);
    for (const period of periods) {
        await checkPeriod(event.params.userId, period);
    }
});
