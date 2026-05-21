# RF020 — Síntese de dados no perfil

**Data:** 2026-05-21  
**Status:** Aprovado — pronto para implementação  
**Arquivo alvo:** `lib/features/profile/pages/profile_page.dart`

---

## Objetivo

Exibir uma síntese financeira do ano atual na tela de perfil: saldo acumulado, total de receitas e total de despesas, com contagem de lançamentos de cada tipo. O usuário passa a ter uma visão consolidada do seu histórico anual sem precisar sair do perfil.

---

## O que muda

### Novo bloco: card de síntese anual

Inserido entre o cabeçalho de perfil (nome/email) e os cards de estatísticas existentes (transações totais e meses ativo).

**Composição visual:**
- Label de seção: `"RESUMO {ANO}"` (ex: `"RESUMO 2026"`) — dinâmico
- Card com gradiente verde sutil (igual ao padrão de destaque do app)
- Tag `"ANO ATUAL"` no canto superior esquerdo
- Botão `Icons.visibility_outlined` no canto superior direito — alterna visibilidade dos valores (mesmo padrão do `FinancialHeader`)
- Valor principal: **Saldo acumulado** (receitas − despesas do ano) em verde (`AppColors.positive`)
- Subtítulo dinâmico: `"receitas − despesas · {mês_início}–{mês_atual} {ano}"` (ex: `"jan–mai 2026"`)
- Divisor horizontal
- Duas pills lado a lado:
  - **Receitas** — valor em verde + `"{n} lançamento(s)"` (singular quando n=1)
  - **Despesas** — valor em vermelho + `"{n} lançamento(s)"` (singular quando n=1)

**Cards de estatística existentes** (`Transações` e `Meses ativo`) permanecem abaixo, sem alteração.  
Ícones dos cards de estatística:
- Transações: `Icons.receipt_long`
- Meses ativo: `Icons.calendar_month`

---

## Dados e cálculo

O `StreamBuilder<List<TransactionModel>>` já existente em `profile_page.dart` busca **todas** as transações do usuário via `transactionRepository.getCombinedTransactions()`. Não é necessário novo stream ou query ao Firestore.

Filtro a aplicar dentro do builder:

```dart
final ano = DateTime.now().year;
final txsAno = txs.where((tx) => tx.date.year == ano).toList();

final receitasAno = txsAno
    .where((tx) => tx.type == TransactionType.income)
    .fold<double>(0, (sum, tx) => sum + tx.value);

final despesasAno = txsAno
    .where((tx) => tx.type == TransactionType.expense)
    .fold<double>(0, (sum, tx) => sum + tx.value);

final saldoAno = receitasAno - despesasAno;

final nReceitas = txsAno.where((tx) => tx.type == TransactionType.income).length;
final nDespesas = txsAno.where((tx) => tx.type == TransactionType.expense).length;
```

**Subtítulo dinâmico:** determinar o mês da transação mais antiga do ano para o rótulo `"jan–mai 2026"`:

```dart
String _subtituloPeriodo(List<TransactionModel> txsAno) {
  if (txsAno.isEmpty) return '${DateTime.now().year}';
  final meses = ['jan','fev','mar','abr','mai','jun','jul','ago','set','out','nov','dez'];
  final inicio = txsAno.map((tx) => tx.date).reduce((a, b) => a.isBefore(b) ? a : b);
  final agora = DateTime.now();
  if (inicio.month == agora.month) return '${meses[agora.month - 1]} ${agora.year}';
  return '${meses[inicio.month - 1]}–${meses[agora.month - 1]} ${agora.year}';
}
```

---

## Estado de visibilidade

Adicionar `bool _isVisible = true` ao `_ProfilePageState` (já é `StatefulWidget`).  
O botão de olho chama `setState(() => _isVisible = !_isVisible)`.  
Quando `_isVisible == false`, exibir `"R\$ •••••"` nos três valores (saldo, receitas, despesas).

---

## Ícones

Todos de `Icons.*` (Material Icons) — sem nova dependência:

| Elemento | Ícone |
|---|---|
| Botão de visibilidade (aberto) | `Icons.visibility_outlined` |
| Botão de visibilidade (fechado) | `Icons.visibility_off_outlined` |
| Card Transações | `Icons.receipt_long` |
| Card Meses ativo | `Icons.calendar_month` |

Os ícones dos itens de menu (`credit_card`, `notifications_none`, etc.) já usam `Icons.*` e não mudam.

---

## Cores

Seguir `AppColors` — nenhuma cor inline:

| Elemento | Cor |
|---|---|
| Saldo acumulado (positivo) | `AppColors.positive` |
| Saldo acumulado (negativo) | `AppColors.negative` |
| Receitas | `AppColors.positive` |
| Despesas | `AppColors.negative` |
| Fundo do card (gradiente) | `AppColors.primary.withValues(alpha: 0.15)` → `AppColors.primary.withValues(alpha: 0.04)` |
| Borda do card | `AppColors.primary.withValues(alpha: 0.22)` |
| Tag "ANO ATUAL" fundo | `AppColors.primary.withValues(alpha: 0.12)` |
| Tag "ANO ATUAL" texto | `AppColors.primary` |

---

## Estrutura do código

Extrair o card de síntese para um método privado dentro de `_ProfilePageState`:

```
_buildFinancialSynthesis({
  required double saldoAno,
  required double receitasAno,
  required double despesasAno,
  required int nReceitas,
  required int nDespesas,
  required String subtitulo,
  required Color cardColor,
  required Color primaryTextColor,
  required Color secondaryTextColor,
})
```

Isso mantém o `build()` legível e é consistente com o padrão `_buildStatCard`, `_buildMenuTile` já existentes no arquivo.

---

## Fora do escopo

- Nenhuma mudança na tela de dashboard (será tratada em issue separado)
- Nenhum novo endpoint Firestore
- Nenhuma nova dependência de pacote
- Sem gráficos dentro do perfil (apenas valores numéricos)
- Sem comparação com ano anterior
