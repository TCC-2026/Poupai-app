import { getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { isAvailable, parsePhone } from "./phone";

/**
 * Checa se um telefone já está cadastrado em outra conta, sem o app precisar
 * ler a coleção `users` (que as regras do Firestore fecham ao dono).
 * Aceita chamada sem login: o cadastro por e-mail checa antes de criar a conta.
 * Devolve só `{ available }` — nenhum dado de outro usuário.
 */
export const isPhoneAvailable = onCall(
  { region: "southamerica-east1" },
  async (request): Promise<{ available: boolean }> => {
    const phone = parsePhone((request.data as { phone?: unknown } | undefined)?.phone);
    if (!phone) {
      throw new HttpsError("invalid-argument", "Telefone inválido.");
    }

    const snapshot = await getFirestore()
      .collection("users")
      .where("phone", "==", phone)
      .limit(2)
      .get();

    return {
      available: isAvailable(snapshot.docs.map((doc) => doc.id), request.auth?.uid),
    };
  },
);
