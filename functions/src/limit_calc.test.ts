import { test } from "node:test";
import assert from "node:assert/strict";

import {
  computeReachedLevels,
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

function levels(transactions: TransactionData[], limits: LimitData[] = [LIMIT]): number[] {
  return computeReachedLevels(transactions, limits, "2026-11").map((r) => r.level);
}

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

test("gasto de 50% atinge só o nível 50", () => {
  assert.deepEqual(computeReachedLevels([expense(50)], [LIMIT], "2026-11"), [
    { category: "Alimentação", level: 50, spent: 50, limit: 100 },
  ]);
});

test("gasto de 79,99% atinge só o nível 50", () => {
  assert.deepEqual(levels([expense(79.99)]), [50]);
});

test("gasto de 80% atinge 50 e 80", () => {
  assert.deepEqual(levels([expense(80)]), [50, 80]);
});

test("gasto acima do limite atinge 50, 80 e 100", () => {
  assert.deepEqual(levels([expense(130)]), [50, 80, 100]);
});

test("soma várias despesas da mesma categoria", () => {
  const [reached] = computeReachedLevels([expense(30), expense(25)], [LIMIT], "2026-11");
  assert.equal(reached.spent, 55);
});

test("ignora receitas", () => {
  assert.deepEqual(levels([expense(100, { type: "income" })]), []);
});

test("ignora despesas de outra categoria", () => {
  assert.deepEqual(levels([expense(100, { category: "Transporte" })]), []);
});

test("ignora despesas de outro período", () => {
  assert.deepEqual(levels([expense(100, { date: OUT })]), []);
});

test("ignora valor não numérico", () => {
  assert.deepEqual(levels([expense(Number.NaN), expense(50)]), [50]);
});

test("ignora limite zero, negativo ou não numérico", () => {
  assert.deepEqual(levels([expense(500)], [{ tipo: "Alimentação", limitemax: 0 }]), []);
  assert.deepEqual(levels([expense(500)], [{ tipo: "Alimentação", limitemax: -5 }]), []);
  assert.deepEqual(levels([expense(500)], [{ tipo: "Alimentação", limitemax: "x" }]), []);
});

test("ignora limite sem categoria", () => {
  assert.deepEqual(levels([expense(500)], [{ limitemax: 100 }]), []);
});

test("getAlertId codifica a categoria", () => {
  assert.equal(getAlertId("2026-11", "Alimentação", 80), "2026-11_Alimenta%C3%A7%C3%A3o_80");
});
