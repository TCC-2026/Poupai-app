import { test } from "node:test";
import assert from "node:assert/strict";

import { isAvailable, parsePhone } from "./phone";

test("parsePhone aceita telefone no formato do cadastro", () => {
  assert.equal(parsePhone("+5519999998888"), "+5519999998888");
});

test("parsePhone remove espaços nas pontas", () => {
  assert.equal(parsePhone("  +5519999998888 "), "+5519999998888");
});

test("parsePhone rejeita formatos inválidos", () => {
  assert.equal(parsePhone("5519999998888"), null);
  assert.equal(parsePhone(""), null);
  assert.equal(parsePhone("+55 19 9999"), null);
  assert.equal(parsePhone("+5519"), null);
  assert.equal(parsePhone("+5519999998888123456"), null);
});

test("parsePhone rejeita valores que não são texto", () => {
  assert.equal(parsePhone(5519), null);
  assert.equal(parsePhone(undefined), null);
  assert.equal(parsePhone(null), null);
});

test("isAvailable: ninguém usa o número", () => {
  assert.equal(isAvailable([]), true);
});

test("isAvailable: outra conta usa o número", () => {
  assert.equal(isAvailable(["a"]), false);
});

test("isAvailable: o próprio usuário já gravou o número", () => {
  assert.equal(isAvailable(["a"], "a"), true);
});

test("isAvailable: o número está no próprio usuário e em outra conta", () => {
  assert.equal(isAvailable(["a", "b"], "a"), false);
});
