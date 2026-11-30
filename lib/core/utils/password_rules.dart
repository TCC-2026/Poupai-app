/// Regras de senha do app (RN003): mínimo de 8 caracteres, com letra
/// maiúscula, número e símbolo. Usadas no cadastro e no "Alterar senha".
class PasswordRules {
  PasswordRules._();

  static bool hasMinLength(String password) => password.length >= 8;
  static bool hasUppercase(String password) =>
      password.contains(RegExp(r'[A-Z]'));
  static bool hasNumber(String password) => password.contains(RegExp(r'[0-9]'));
  static bool hasSymbol(String password) =>
      password.contains(RegExp(r'[!@#%^&*(),.?":{}|<>]'));

  static bool isValid(String password) =>
      hasMinLength(password) &&
      hasUppercase(password) &&
      hasNumber(password) &&
      hasSymbol(password);

  /// Mensagem da primeira regra que falta, ou `null` se a senha é válida.
  /// Pronto para usar como `validator` de formulário.
  static String? validate(String? password) {
    final value = password ?? '';
    if (value.isEmpty) return 'Informe a nova senha';
    if (!hasMinLength(value)) return 'Mínimo de 8 caracteres';
    if (!hasUppercase(value)) return 'Inclua uma letra maiúscula';
    if (!hasNumber(value)) return 'Inclua um número';
    if (!hasSymbol(value)) return 'Inclua um símbolo (ex.: @ ! #)';
    return null;
  }
}
