// Lógica pura da checagem de telefone. Não importar firebase-admin nem
// firebase-functions aqui: este módulo é carregado pelos testes (node:test).

const PHONE_PATTERN = /^\+\d{8,15}$/;

/** Telefone no formato gravado pelo app (`+` + dígitos), ou `null` se inválido. */
export function parsePhone(input: unknown): string | null {
  if (typeof input !== "string") return null;
  const phone = input.trim();
  return PHONE_PATTERN.test(phone) ? phone : null;
}

/**
 * O número está livre se nenhuma conta o usa, ou se a única que o usa é a
 * do próprio chamador (cadastro Google voltando ao passo do telefone).
 */
export function isAvailable(ownerUids: string[], callerUid?: string): boolean {
  return ownerUids.every((uid) => uid === callerUid);
}
