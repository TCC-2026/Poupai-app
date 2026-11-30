// Lógica pura dos alertas de limite. Não importar firebase-admin nem
// firebase-functions aqui: este módulo é carregado pelos testes (node:test).
//
// Regra (igual à do app, em limit_alert_rules.dart): a partir de 50% do
// limite, cada aumento do gasto da categoria no mês gera um alerta com o %
// exato usado e o que falta. O último gasto alertado fica guardado; se o
// gasto cair (exclusão), a referência desce junto.

export const ALERT_THRESHOLD_PERCENT = 50;

export type TransactionData = {
  value?: number;
  category?: string;
  type?: string;
  date?: string | { toDate?: () => Date };
};

export type LimitData = { tipo?: unknown; limitemax?: unknown };

export type CategorySpending = {
  category: string;
  spent: number;
  limit: number;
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

export function getPeriod(data: TransactionData | undefined): string | undefined {
  if (!data) return undefined;
  const date = asDate(data.date);
  if (!date) return undefined;
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, "0")}`;
}

/** Id do documento em users/{uid}/limitAlerts (um por categoria e mês). */
export function getAlertId(period: string, category: string): string {
  return `${period}_${encodeURIComponent(category)}`;
}

const toCents = (value: number) => Math.round(value * 100);

/**
 * Gasto do mês em cada categoria que tem limite válido. Se [categories] for
 * informado, só essas categorias (as afetadas pelo evento).
 */
export function computeCategorySpending(
  transactions: TransactionData[],
  limits: LimitData[],
  period: string,
  categories?: Set<string>,
): CategorySpending[] {
  const expensesByCategory = new Map<string, number>();
  for (const transaction of transactions) {
    if (transaction.type !== "expense" || getPeriod(transaction) !== period) continue;

    const category = transaction.category ?? "";
    const value = Number(transaction.value ?? 0);
    if (!category || !Number.isFinite(value)) continue;
    expensesByCategory.set(category, (expensesByCategory.get(category) ?? 0) + value);
  }

  const result: CategorySpending[] = [];
  for (const limit of limits) {
    const category = String(limit.tipo ?? "");
    const maximum = Number(limit.limitemax ?? 0);
    if (!category || !Number.isFinite(maximum) || maximum <= 0) continue;
    if (categories && !categories.has(category)) continue;
    result.push({ category, spent: expensesByCategory.get(category) ?? 0, limit: maximum });
  }
  return result;
}

/**
 * Decide se alerta e qual gasto guardar como referência.
 * - gasto ≥ 50% do limite e maior que o último alertado → alerta;
 * - gasto menor que o último alertado → só rebaixa a referência;
 * - senão, nada muda.
 * Compara em centavos para não alertar por ruído de ponto flutuante.
 */
export function decideAlert(
  spent: number,
  limit: number,
  lastSpent: number,
): { alert: boolean; lastSpent: number } {
  const spentCents = toCents(spent);
  const limitCents = toCents(limit);
  const lastCents = toCents(lastSpent);

  const reachedThreshold = spentCents * 100 >= limitCents * ALERT_THRESHOLD_PERCENT;
  if (reachedThreshold && spentCents > lastCents) return { alert: true, lastSpent: spent };
  if (spentCents < lastCents) return { alert: false, lastSpent: spent };
  return { alert: false, lastSpent };
}

const brlFormatter = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });

export function formatBRL(value: number): string {
  return brlFormatter.format(value);
}

/** Texto do alerta. % usado arredondado para baixo, calculado em centavos. */
export function buildAlertText(
  category: string,
  spent: number,
  limit: number,
): { title: string; body: string } {
  const spentCents = toCents(spent);
  const limitCents = toCents(limit);
  const usedPercent = Math.floor((spentCents * 100) / limitCents);

  if (spentCents < limitCents) {
    const remaining = formatBRL((limitCents - spentCents) / 100);
    return {
      title: `Limite de ${category}: ${usedPercent}% usado`,
      body:
        `Você já usou ${usedPercent}% do limite de ${category}. ` +
        `Restam ${remaining} (${100 - usedPercent}%).`,
    };
  }
  if (spentCents === limitCents) {
    return {
      title: `Limite de ${category} atingido`,
      body: `Você usou 100% do limite de ${category}.`,
    };
  }
  const over = formatBRL((spentCents - limitCents) / 100);
  return {
    title: `Limite de ${category} ultrapassado`,
    body: `Você passou ${over} do limite de ${category} (usou ${usedPercent}%).`,
  };
}
