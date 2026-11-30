import { initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { logger } from "firebase-functions";

initializeApp();
const db = getFirestore();

type WhatsappRegistration = {
  userId?: string;
  limitLevel?: string | number;
  title?: string;
  body?: string;
};

/**
 * O chatbot deve criar um documento em:
 * whatsappRegistrations/{eventId}
 * { userId: "...", limitLevel: 80, title?: "...", body?: "..." }
 */
const onWhatsappRegistration = onDocumentCreated(
  "whatsappRegistrations/{eventId}",
  async (event) => {
    const registration = event.data?.data() as WhatsappRegistration | undefined;
    if (!registration?.userId) {
      logger.warn("Registro do WhatsApp sem userId", { eventId: event.params.eventId });
      return;
    }

    const userRef = db.collection("users").doc(registration.userId);
    const user = await userRef.get();
    const userData = user.data();
    const token = userData?.fcmToken as string | undefined;
    if (!token) {
      logger.info("Usuário sem token FCM", { userId: registration.userId });
      return;
    }

    const level = String(registration.limitLevel ?? "80");
    try {
      await getMessaging().send({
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
    } catch (error: unknown) {
      const code = error instanceof Error ? error.message : String(error);
      if (code.includes("registration-token-not-registered") || code.includes("invalid-registration-token")) {
        await userRef.set({ fcmToken: null }, { merge: true });
      }
      throw error;
    }
  },
);

export { onTransactionWritten } from "./limit_notifications";
export { isPhoneAvailable } from "./phone_availability";
export { onTransactionBalanceSync, onUserBalanceBackfill } from "./balance_sync";
