import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { logger } from "firebase-functions";

import { computeBalance, needsBalanceBackfill } from "./balance";
import { TransactionData } from "./limit_calc";

const db = getFirestore();

/**
 * Recalcula o saldo a partir de todas as transações e grava em
 * users/{uid}.balance (+ balanceUpdatedAt). Recalcular tudo (em vez de somar
 * a diferença) evita que o valor acumule erro se um evento for reentregue.
 * Roda em transação para que duas escritas simultâneas não gravem um saldo
 * antigo por cima de um novo. Se o documento do usuário não existe (conta
 * excluída), não faz nada — para não recriar o documento.
 */
export async function syncBalance(userId: string): Promise<void> {
  const userRef = db.collection("users").doc(userId);

  const balance = await db.runTransaction(async (tx) => {
    const userSnapshot = await tx.get(userRef);
    if (!userSnapshot.exists) return undefined;

    const transactions = await tx.get(userRef.collection("transacoes"));
    const value = computeBalance(
      transactions.docs.map((doc) => doc.data() as TransactionData),
    );
    tx.update(userRef, {
      balance: value,
      balanceUpdatedAt: FieldValue.serverTimestamp(),
    });
    return value;
  });

  if (balance === undefined) {
    logger.info("Saldo não atualizado: usuário não existe", { userId });
  }
}

/** A cada criação, edição ou exclusão de transação (app ou agente). */
export const onTransactionBalanceSync = onDocumentWritten(
  { document: "users/{userId}/transacoes/{transactionId}", region: "southamerica-east1" },
  async (event) => {
    await syncBalance(event.params.userId);
  },
);

/**
 * Preenche o saldo de contas que ainda não têm o campo (criadas antes desta
 * função): o app escreve em users/{uid} a cada abertura (token FCM).
 */
export const onUserBalanceBackfill = onDocumentWritten(
  { document: "users/{userId}", region: "southamerica-east1" },
  async (event) => {
    const after = event.data?.after.data();
    if (!needsBalanceBackfill(after)) return;
    await syncBalance(event.params.userId);
  },
);
