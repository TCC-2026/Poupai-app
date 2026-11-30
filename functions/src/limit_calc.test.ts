import { test } from "node:test";
import assert from "node:assert/strict";

import {
  buildAlertText,
  computeCategorySpending,
  decideAlert,
  formatBRL,
  getAlertId,
  getPeriod,
  LimitData,
  TransactionData,
} from "./limit_calc";

// Datas ao meio-dia do dia 15: o resultado não depende do fuso da máquina.
const NOV = "2026-11-15T12:00:00";
const OUT = "2026-10-15T12:00:00";
const LIMIT: LimitData = { tipo: "Alimentação", limitemax: 100 };

function expense(value: number, overrides: Partial<TransactionData> = {}): TransactionData {
  return { value, category: "Alimentação", type: "expense", date: NOV, ...overrides };
}

function spent(transactions: TransactionData[], limits: LimitData[] = [LIMIT]): number[] {
  return computeCategorySpending(transactions, limits, "2026-11").map((s) => s.spent);
}

// Intl usa espaço não separável entre "R$" e o número.
const brl = (text: string) => text.replace(/ /g, " ");

test("getPeriod lê string ISO", () => {
  assert.equal(getPeriod({ date: NOV }), "2026-11");
});

test("getPeriod lê objeto com toDate (Timestamp)", () => {
  assert.equal(getPeriod({ date: { toDate: () => new Date(2026, 10, 15, 12) } }), "2026-11");
});

test("getPeriod devolve undefined para data inválida ou ausente", () => {
  assert.equal(getPeriod({ date: "abc" }), undefined);
  assert.equal(getPeriod({}), undefined);
  assert.equal(getPeriod(undefined), undefined);
});

test("computeCategorySpending soma as despesas da categoria no período", () => {
  assert.deepEqual(
    computeCategorySpending([expense(30), expense(25)], [LIMIT], "2026-11"),
    [{ category: "Alimentação", spent: 55, limit: 100 }],
  );
});

test("computeCategorySpending devolve gasto zero se não houver despesas", () => {
  assert.deepEqual(spent([]), [0]);
});

test("ignora receitas, outra categoria, outro período e valor inválido", () => {
  assert.deepEqual(
    spent([
      expense(100, { type: "income" }),
      expense(100, { category: "Transporte" }),
      expense(100, { date: OUT }),
      expense(Number.NaN),
      expense(10),
    ]),
    [10],
  );
});

test("ignora limite zero, negativo, não numérico ou sem categoria", () => {
  assert.deepEqual(spent([expense(500)], [{ tipo: "Alimentação", limitemax: 0 }]), []);
  assert.deepEqual(spent([expense(500)], [{ tipo: "Alimentação", limitemax: -5 }]), []);
  assert.deepEqual(spent([expense(500)], [{ tipo: "Alimentação", limitemax: "x" }]), []);
  assert.deepEqual(spent([expense(500)], [{ limitemax: 100 }]), []);
});

test("computeCategorySpending filtra pelas categorias pedidas", () => {
  const limits = [LIMIT, { tipo: "Transporte", limitemax: 50 }];
  const result = computeCategorySpending(
    [expense(10), expense(20, { category: "Transporte" })],
    limits,
    "2026-11",
    new Set(["Transporte"]),
  );
  assert.deepEqual(result, [{ category: "Transporte", spent: 20, limit: 50 }]);
});

test("decideAlert: abaixo de 50% não alerta", () => {
  assert.deepEqual(decideAlert(49.99, 100, 0), { alert: false, lastSpent: 0 });
});

test("decideAlert: a partir de 50% alerta e guarda o gasto", () => {
  assert.deepEqual(decideAlert(50, 100, 0), { alert: true, lastSpent: 50 });
});

test("decideAlert: cada aumento depois de 50% gera novo alerta", () => {
  assert.deepEqual(decideAlert(63, 100, 50), { alert: true, lastSpent: 63 });
  assert.deepEqual(decideAlert(120, 100, 63), { alert: true, lastSpent: 120 });
});

test("decideAlert: mesmo gasto não repete o alerta (reentrega ou edição sem mudar valor)", () => {
  assert.deepEqual(decideAlert(63, 100, 63), { alert: false, lastSpent: 63 });
});

test("decideAlert: gasto que cai rebaixa a referência sem alertar", () => {
  assert.deepEqual(decideAlert(40, 100, 63), { alert: false, lastSpent: 40 });
  // e volta a alertar quando sobe de novo
  assert.deepEqual(decideAlert(55, 100, 40), { alert: true, lastSpent: 55 });
});

test("decideAlert compara em centavos (sem ruído de ponto flutuante)", () => {
  assert.deepEqual(decideAlert(0.1 + 0.2, 0.6, 0.3), { alert: false, lastSpent: 0.3 });
  assert.equal(decideAlert(0.1 + 0.2, 0.6, 0).alert, true);
});

test("buildAlertText abaixo de 100%: % usado, valor e % que faltam", () => {
  const { title, body } = buildAlertText("Alimentação", 252, 400);
  assert.equal(title, "Limite de Alimentação: 63% usado");
  assert.equal(brl(body), "Você já usou 63% do limite de Alimentação. Restam R$ 148,00 (37%).");
});

test("buildAlertText arredonda o % usado para baixo", () => {
  // 58% exato em ponto flutuante dá 57,999...; em centavos fica certo.
  assert.equal(buildAlertText("Lazer", 0.58, 1).title, "Limite de Lazer: 58% usado");
  assert.equal(buildAlertText("Lazer", 99.99, 100).title, "Limite de Lazer: 99% usado");
});

test("buildAlertText exatamente no limite", () => {
  const { title, body } = buildAlertText("Alimentação", 400, 400);
  assert.equal(title, "Limite de Alimentação atingido");
  assert.equal(body, "Você usou 100% do limite de Alimentação.");
});

test("buildAlertText acima do limite", () => {
  const { title, body } = buildAlertText("Alimentação", 448, 400);
  assert.equal(title, "Limite de Alimentação ultrapassado");
  assert.equal(brl(body), "Você passou R$ 48,00 do limite de Alimentação (usou 112%).");
});

test("formatBRL usa o padrão brasileiro", () => {
  assert.equal(brl(formatBRL(1234.5)), "R$ 1.234,50");
});

test("getAlertId codifica a categoria", () => {
  assert.equal(getAlertId("2026-11", "Alimentação"), "2026-11_Alimenta%C3%A7%C3%A3o");
});
