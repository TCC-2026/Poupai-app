"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onTransactionWritten = void 0;
const app_1 = require("firebase-admin/app");
const firestore_1 = require("firebase-admin/firestore");
const messaging_1 = require("firebase-admin/messaging");
const firestore_2 = require("firebase-functions/v2/firestore");
const firebase_functions_1 = require("firebase-functions");
(0, app_1.initializeApp)();
const db = (0, firestore_1.getFirestore)();
/**
 * O chatbot deve criar um documento em:
 * whatsappRegistrations/{eventId}
 * { userId: "...", limitLevel: 80, title?: "...", body?: "..." }
 */
const onWhatsappRegistration = (0, firestore_2.onDocumentCreated)("whatsappRegistrations/{eventId}", async (event) => {
    const registration = event.data?.data();
    if (!registration?.userId) {
        firebase_functions_1.logger.warn("Registro do WhatsApp sem userId", { eventId: event.params.eventId });
        return;
    }
    const userRef = db.collection("users").doc(registration.userId);
    const user = await userRef.get();
    const userData = user.data();
    const token = userData?.fcmToken;
    if (!token) {
        firebase_functions_1.logger.info("Usuário sem token FCM", { userId: registration.userId });
        return;
    }
    const level = String(registration.limitLevel ?? "80");
    try {
        await (0, messaging_1.getMessaging)().send({
            token,
            notification: {
                title: registration.title ?? "Alerta de Uso",
                body: registration.body ?? `Você atingiu ${level}% do seu limite estipulado.`,
            },
            data: {
                route: "/notifications",
                limit_level: level,
                click_action: "FLUTTER_NOTIFICATION_CLICK",
            },
            android: { priority: "high" },
            apns: { payload: { aps: { sound: "default" } } },
        });
    }
    catch (error) {
        const code = error instanceof Error ? error.message : String(error);
        if (code.includes("registration-token-not-registered") || code.includes("invalid-registration-token")) {
            await userRef.set({ fcmToken: null }, { merge: true });
        }
        throw error;
    }
});
var limit_notifications_1 = require("./limit_notifications");
Object.defineProperty(exports, "onTransactionWritten", { enumerable: true, get: function () { return limit_notifications_1.onTransactionWritten; } });
