import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/core/utils/password_rules.dart';

void main() {
  test('senha válida atende todas as regras', () {
    const senha = 'Poupai@2026';
    expect(PasswordRules.hasMinLength(senha), isTrue);
    expect(PasswordRules.hasUppercase(senha), isTrue);
    expect(PasswordRules.hasNumber(senha), isTrue);
    expect(PasswordRules.hasSymbol(senha), isTrue);
    expect(PasswordRules.isValid(senha), isTrue);
  });

  test('cada regra falha isoladamente', () {
    expect(PasswordRules.isValid('Pa@1'), isFalse, reason: 'curta');
    expect(
      PasswordRules.isValid('poupai@2026'),
      isFalse,
      reason: 'sem maiúscula',
    );
    expect(PasswordRules.isValid('Poupai@abcd'), isFalse, reason: 'sem número');
    expect(PasswordRules.isValid('Poupai2026'), isFalse, reason: 'sem símbolo');
  });

  test('8 caracteres é o mínimo exato', () {
    expect(PasswordRules.hasMinLength('Abcde1@x'), isTrue);
    expect(PasswordRules.hasMinLength('Abcd1@x'), isFalse);
  });

  test('validate devolve a primeira regra que falta', () {
    expect(PasswordRules.validate(''), 'Informe a nova senha');
    expect(PasswordRules.validate('Pa@1'), 'Mínimo de 8 caracteres');
    expect(PasswordRules.validate('poupai@2026'), 'Inclua uma letra maiúscula');
    expect(PasswordRules.validate('Poupai@abcd'), 'Inclua um número');
    expect(
      PasswordRules.validate('Poupai2026'),
      'Inclua um símbolo (ex.: @ ! #)',
    );
    expect(PasswordRules.validate('Poupai@2026'), isNull);
  });
}
