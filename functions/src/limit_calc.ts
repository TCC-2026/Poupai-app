// Lógica pura dos alertas de limite. Não importar firebase-admin nem
// firebase-functions aqui: este módulo é carregado pelos testes (node:test).

export const ALERT_LEVELS = [50, 80, 100] as const;

export type TransactionData = {
  value?: number;
  category?: string;
  type?: string;
  date?: string | { toDate?: () => Date };
};

export type LimitData = { tipo?: unknown; limitemax?: unknown };

export type ReachedLevel = {
  category: string;
  level: (typeof ALERT_LEVELS)[number];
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

export function getAlertId(period: string, category: string, level: number): string {
  return `${period}_${encodeURIComponent(category)}_${level}`;
}

export function computeReachedLevels(
  transactions: TransactionData[],
  limits: LimitData[],
  period: string,
): ReachedLevel[] {
  const expensesByCategory = new Map<string, number>();
  for (const transaction of transactions) {
    if (transaction.type !== "expense" || getPeriod(transaction) !== period) continue;

    const category = transaction.category ?? "";
    const value = Number(transaction.value ?? 0);
    if (!category || !Number.isFinite(value)) continue;
    expensesByCategory.set(category, (expensesByCategory.get(category) ?? 0) + value);
  }

  const reached: ReachedLevel[] = [];
  for (const limit of limits) {
    const category = String(limit.tipo ?? "");
    const maximum = Number(limit.limitemax ?? 0);
    if (!category || !Number.isFinite(maximum) || maximum <= 0) continue;

    const spent = expensesByCategory.get(category) ?? 0;
    const percentage = (spent / maximum) * 100;
    for (const level of ALERT_LEVELS) {
      if (percentage >= level) reached.push({ category, level, spent, limit: maximum });
    }
  }
  return reached;
}
