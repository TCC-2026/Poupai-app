// Lógica pura do saldo persistido em users/{uid}.balance. Não importar
// firebase-admin nem firebase-functions aqui: este módulo é carregado pelos
// testes (node:test).

import { TransactionData } from "./limit_calc";

/**
 * Saldo = receitas − despesas (RN009), com a mesma regra do app
 * (`dashboard_page.dart`): `type: "income"` soma, qualquer outro valor
 * (inclusive ausente) subtrai. Valores não numéricos são ignorados.
 * O resultado é arredondado para centavos.
 */
export function computeBalance(transactions: TransactionData[]): number {
  let cents = 0;
  for (const tx of transactions) {
    const value = tx.value;
    if (typeof value !== "number" || !Number.isFinite(value)) continue;
    const valueCents = Math.round(value * 100);
    cents += tx.type === "income" ? valueCents : -valueCents;
  }
  return cents / 100;
}

/**
 * true se o documento do usuário existe e ainda não tem `balance` numérico
 * (contas criadas antes desta função). Também evita laço: depois que a
 * função grava o saldo, a nova escrita no documento não dispara outro cálculo.
 */
export function needsBalanceBackfill(userData: Record<string, unknown> | undefined): boolean {
  if (!userData) return false;
  return typeof userData.balance !== "number";
}
