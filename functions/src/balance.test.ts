import { test } from "node:test";
import assert from "node:assert/strict";

import { computeBalance, needsBalanceBackfill } from "./balance";

test("computeBalance: receitas somam e despesas subtraem", () => {
  assert.equal(
    computeBalance([
      { type: "income", value: 1000 },
      { type: "expense", value: 250.5 },
      { type: "expense", value: 49.5 },
    ]),
    700,
  );
});

test("computeBalance: sem transações o saldo é zero", () => {
  assert.equal(computeBalance([]), 0);
});

test("computeBalance: saldo pode ficar negativo", () => {
  assert.equal(computeBalance([{ type: "expense", value: 30 }]), -30);
});

test("computeBalance: sem type conta como despesa (igual ao app)", () => {
  assert.equal(computeBalance([{ type: "income", value: 100 }, { value: 40 }]), 60);
});

test("computeBalance: ignora valores inválidos", () => {
  assert.equal(
    computeBalance([
      { type: "income", value: 100 },
      { type: "expense", value: Number.NaN },
      { type: "expense", value: "50" as unknown as number },
      { type: "expense" },
    ]),
    100,
  );
});

test("computeBalance: arredonda para centavos", () => {
  assert.equal(
    computeBalance([
      { type: "income", value: 0.1 },
      { type: "income", value: 0.2 },
    ]),
    0.3,
  );
});

test("needsBalanceBackfill", () => {
  assert.equal(needsBalanceBackfill(undefined), false, "documento apagado");
  assert.equal(needsBalanceBackfill({ name: "x" }), true, "sem balance");
  assert.equal(needsBalanceBackfill({ balance: null }), true, "balance nulo");
  assert.equal(needsBalanceBackfill({ balance: 0 }), false, "balance zero já existe");
  assert.equal(needsBalanceBackfill({ balance: 123.45 }), false);
});
