import 'package:flutter/material.dart';

import '../../../core/constants/app_config.dart';
import '../widgets/profile_subpage_scaffold.dart';

/// Privacidade (o que o app guarda e por quê — LGPD) e Sobre (versão e
/// autores do TCC). Conteúdo fixo.
class AboutPrivacyPage extends StatelessWidget {
  const AboutPrivacyPage({super.key});

  static const authors = [
    'Eric Henrique Pereira',
    'Igor Landgraf',
    'Lucas Sartorelli Leinatti',
    'Luiz Guilherme Botelho da Silva',
    'Thiago Vinícius Olivério',
    'Vital Vieira da Silva Junior',
  ];

  static const advisor = 'Prof. Sergio Luis Antonello';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    Widget bullet(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7, right: 10),
            child: Icon(Icons.circle, size: 6, color: colorScheme.primary),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );

    return ProfileSubpageScaffold(
      title: 'Privacidade e Sobre',
      children: [
        ProfileSectionCard(
          title: 'DADOS QUE GUARDAMOS',
          children: [
            const SizedBox(height: 14),
            bullet('Cadastro: nome, e-mail, telefone e saldo inicial.'),
            bullet(
              'Seus lançamentos (título, valor, categoria, data e '
              'descrição) e seus limites de gastos.',
            ),
            bullet(
              'O saldo atual, calculado a partir dos lançamentos, para o '
              'assistente do WhatsApp responder rápido.',
            ),
            bullet(
              'O identificador de notificações do seu aparelho, para '
              'enviar os alertas de limite.',
            ),
            const SizedBox(height: 4),
          ],
        ),
        const ProfileSectionCard(
          title: 'COMO USAMOS',
          children: [
            ProfileParagraph(
              'Os dados servem só para mostrar suas finanças, enviar alertas '
              'e permitir o uso pelo WhatsApp. Ficam no Google Firebase. A '
              'senha é guardada pelo Firebase Authentication de forma '
              'criptografada, e cada conta só tem acesso aos próprios dados.\n\n'
              'As mensagens enviadas ao Poupaí pelo WhatsApp passam pela '
              'Twilio (o serviço que conecta o WhatsApp) e são interpretadas '
              'por inteligência artificial (Google Gemini) para registrar '
              'lançamentos e responder.',
            ),
          ],
        ),
        ProfileSectionCard(
          title: 'SEUS DIREITOS (LGPD)',
          children: [
            const SizedBox(height: 14),
            bullet(
              'Acessar e levar seus dados: Perfil → Exportar meus dados '
              '(Excel ou CSV).',
            ),
            bullet(
              'Corrigir: edite seu nome tocando no cartão do Perfil e '
              'seus lançamentos na aba Extratos.',
            ),
            bullet(
              'Excluir: Perfil → Excluir Conta apaga suas transações, '
              'limites e dados de cadastro.',
            ),
            const SizedBox(height: 4),
          ],
        ),
        ProfileSectionCard(
          title: 'SOBRE',
          children: [
            ProfileParagraph(
              'Poupaí v${AppConfig.appVersion}\n'
              'Trabalho de Conclusão de Curso — Sistemas de Informação\n'
              'Centro Universitário Hermínio Ometto (FHO), Araras – SP, 2026\n\n'
              'Autores: ${authors.join(', ')}.\n'
              'Orientação: $advisor.',
            ),
          ],
        ),
      ],
    );
  }
}
