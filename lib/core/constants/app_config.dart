/// Configurações fixas do app.
class AppConfig {
  AppConfig._();

  /// Número do WhatsApp do agente Poupaí, sem `+` (formato do wa.me).
  /// Hoje é o sandbox da Twilio — trocar pelo número de produção antes do
  /// lançamento. Usado pelo widget Android e pelo "Falar com o Poupaí".
  static const whatsappAgentPhone = '14155238886';

  /// Link que abre a conversa com o agente no WhatsApp.
  static Uri get whatsappAgentUri =>
      Uri.parse('https://wa.me/$whatsappAgentPhone');

  static const appVersion = '1.0.0';
}
