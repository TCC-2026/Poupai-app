import 'package:flutter/material.dart';

import '../widgets/profile_subpage_scaffold.dart';

/// Perguntas frequentes (botão "Ajuda & FAQ" do Perfil). Conteúdo fixo.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const faq = <(String, String)>[
    (
      'Como registro um gasto ou uma receita?',
      'Toque no botão "+" da tela inicial, escolha Despesa ou Receita, '
          'preencha título, valor, categoria e data e salve. Você também pode '
          'registrar pelo WhatsApp, conversando com o Poupaí.',
    ),
    (
      'Como uso o Poupaí pelo WhatsApp?',
      'No Perfil, toque em "Falar com o Poupaí" (ou use o widget na tela '
          'inicial do Android). Escreva ou mande um áudio, por exemplo: '
          '"gastei 35 reais no mercado" ou "qual é o meu saldo?". O agente '
          'reconhece você pelo telefone informado no cadastro, e o lançamento '
          'aparece no app em seguida.',
    ),
    (
      'Como edito ou excluo um lançamento?',
      'Na aba Extratos, arraste o lançamento para a esquerda para editar ou '
          'para a direita para excluir. Também dá para tocar no lançamento e '
          'usar o botão "Editar".',
    ),
    (
      'Como funcionam os limites de gastos?',
      'Na aba Limites, defina quanto quer gastar em cada categoria no mês. '
          'A barra mostra quanto já foi usado, e você recebe alertas no sino '
          'da tela inicial e por notificação quando o gasto se aproxima ou '
          'passa do limite. Dá para copiar os limites de um mês para o outro.',
    ),
    (
      'Como o saldo é calculado?',
      'Saldo = todas as receitas − todas as despesas. O saldo inicial '
          'informado no cadastro entra como uma receita chamada '
          '"Saldo Inicial". Toque no ícone de olho para ocultar os valores.',
    ),
    (
      'Como exporto meu extrato?',
      'Na aba Extratos, toque no ícone de download e escolha o formato '
          '(Excel ou CSV) e o período: o mês exibido, com os filtros, ou todo '
          'o histórico. No Perfil, "Exportar meus dados" gera o histórico '
          'completo.',
    ),
    (
      'Esqueci minha senha. E agora?',
      'Na tela de login, toque em "Esqueci minha senha" e informe seu e-mail: '
          'você recebe um link para criar uma nova. Logado, dá para trocar a '
          'senha em Perfil → Segurança.',
    ),
    (
      'Não estou recebendo notificações.',
      'Confira em Perfil → Notificações se elas estão permitidas para o '
          'Poupaí. Se estiverem bloqueadas, toque em "Abrir configurações" e '
          'ative.',
    ),
    (
      'Como excluo minha conta?',
      'Em Perfil → Excluir Conta. Depois de confirmar sua identidade, suas '
          'transações, limites e dados de cadastro são apagados '
          'definitivamente.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ProfileSubpageScaffold(
      title: 'Ajuda & FAQ',
      children: [
        ProfileSectionCard(
          title: 'PERGUNTAS FREQUENTES',
          children: [
            for (final (question, answer) in faq)
              Theme(
                // Remove as linhas que o ExpansionTile desenha ao abrir.
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(
                    question,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  iconColor: colorScheme.primary,
                  collapsedIconColor: colorScheme.onSurfaceVariant,
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(
                      answer,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
