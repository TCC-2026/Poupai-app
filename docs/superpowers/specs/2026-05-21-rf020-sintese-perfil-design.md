# RF020 — Síntese de dados no perfil

**Data:** 2026-05-21  
**Status:** Aprovado — pronto para implementação  
**Arquivo alvo:** `lib/features/profile/pages/profile_page.dart`

---

## Objetivo

Exibir uma síntese financeira na tela de perfil — saldo acumulado, total de receitas e total de despesas com contagem de lançamentos — alternável entre mês atual e ano atual via segmented control.

---

## O que muda

### Novo bloco: card de síntese com toggle de período

Inserido entre o cabeçalho de perfil (nome/email) e os cards de estatísticas existentes (transações totais e meses ativo).

**Composição visual (de cima para baixo):**
- Label de seção acima do card — dinâmica conforme período selecionado:
  - Modo ano: `"RESUMO 2026"`
  - Modo mês: `"RESUMO MAI 2026"` (mês abreviado + ano)
- Card com gradiente verde sutil (igual ao padrão de destaque do app)
- Linha superior do card com dois elementos lado a lado:
  - **Esquerda:** segmented control pill `"Mês / Ano"` — botão ativo em verde com fundo `AppColors.primary.withValues(alpha: 0.15)`, inativo em cinza
  - **Direita:** `Icons.visibility_outlined` / `Icons.visibility_off_outlined` — alterna visibilidade dos valores
- Valor principal: **Saldo acumulado** com cor dinâmica (positivo → `AppColors.positive`, negativo → `AppColors.negative`)
- Subtítulo dinâmico conforme período:
  - Modo ano: `"jan–mai 2026"` (mês da 1ª transação do ano até o mês atual)
  - Modo mês: `"mai 2026"`
- Divisor horizontal
- Duas pills lado a lado:
  - **Receitas** — valor em `AppColors.positive` + `"{n} lançamento(s)"`
  - **Despesas** — valor em `AppColors.negative` + `"{n} lançamento(s)"`
  - Singular (`lançamento`) quando n=1, plural (`lançamentos`) quando n≠1

**Cards de estatística existentes** (`Transações` e `Meses ativo`) permanecem abaixo, sem alteração.  
Ícones dos cards de estatística atualizados para Material Icons:
- Transações: `Icons.receipt_long`
- Meses ativo: `Icons.calendar_month`

---

## Estado

Dois novos campos em `_ProfilePageState`:

```dart
bool _isVisible = true;           // visibilidade dos valores
bool _modoAno = true;             // true = ano atual, false = mês atual
```

- `_isVisible`: botão de olho chama `setState(() => _isVisible = !_isVisible)`
- `_modoAno`: segmented control chama `setState(() => _modoAno = !_modoAno)`

---

## Dados e cálculo

O `StreamBuilder<List<TransactionModel>>` já existente busca todas as transações via `getCombinedTransactions()`. Nenhum novo stream ou query ao Firestore.

Cálculo dentro do builder, ramificado pelo estado `_modoAno`:

```dart
final agora = DateTime.now();

final txsFiltradas = _modoAno
    ? txs.where((tx) => tx.date.year == agora.year).toList()
    : txs.where((tx) => tx.date.year == agora.year && tx.date.month == agora.month).toList();

final receitas = txsFiltradas
    .where((tx) => tx.type == TransactionType.income)
    .fold<double>(0, (sum, tx) => sum + tx.value);

final despesas = txsFiltradas
    .where((tx) => tx.type == TransactionType.expense)
    .fold<double>(0, (sum, tx) => sum + tx.value);

final saldo = receitas - despesas;

final nReceitas = txsFiltradas.where((tx) => tx.type == TransactionType.income).length;
final nDespesas = txsFiltradas.where((tx) => tx.type == TransactionType.expense).length;
```

**Subtítulo dinâmico:**

```dart
String _subtitulo(List<TransactionModel> txsFiltradas) {
  final meses = ['jan','fev','mar','abr','mai','jun','jul','ago','set','out','nov','dez'];
  final agora = DateTime.now();

  if (!_modoAno) return '${meses[agora.month - 1]} ${agora.year}';
  if (txsFiltradas.isEmpty) return '${agora.year}';

  final inicio = txsFiltradas
      .map((tx) => tx.date)
      .reduce((a, b) => a.isBefore(b) ? a : b);

  if (inicio.month == agora.month) return '${meses[agora.month - 1]} ${agora.year}';
  return '${meses[inicio.month - 1]}–${meses[agora.month - 1]} ${agora.year}';
}
```

**Label da seção:**

```dart
String _labelSecao() {
  final meses = ['jan','fev','mar','abr','mai','jun','jul','ago','set','out','nov','dez'];
  final agora = DateTime.now();
  return _modoAno
      ? 'RESUMO ${agora.year}'
      : 'RESUMO ${meses[agora.month - 1].toUpperCase()} ${agora.year}';
}
```

---

## Ícones

Todos de `Icons.*` — sem nova dependência:

| Elemento | Ícone |
|---|---|
| Visibilidade (aberto) | `Icons.visibility_outlined` |
| Visibilidade (fechado) | `Icons.visibility_off_outlined` |
| Card Transações | `Icons.receipt_long` |
| Card Meses ativo | `Icons.calendar_month` |

---

## Cores

Seguir `AppColors` — nenhuma cor inline:

| Elemento | Cor |
|---|---|
| Saldo (positivo) | `AppColors.positive` |
| Saldo (negativo) | `AppColors.negative` |
| Receitas | `AppColors.positive` |
| Despesas | `AppColors.negative` |
| Fundo do card | `AppColors.primary.withValues(alpha: 0.15)` → `AppColors.primary.withValues(alpha: 0.04)` |
| Borda do card | `AppColors.primary.withValues(alpha: 0.22)` |
| Segmented btn ativo — fundo | `AppColors.primary.withValues(alpha: 0.15)` |
| Segmented btn ativo — texto | `AppColors.primary` |
| Segmented btn inativo — texto | `colorScheme.onSurfaceVariant` |
| Track do segmented control | `Colors.black.withValues(alpha: 0.35)` |

---

## Estrutura do código

Extrair o card para um método privado consistente com os demais do arquivo:

```dart
Widget _buildFinancialSynthesis({
  required double saldo,
  required double receitas,
  required double despesas,
  required int nReceitas,
  required int nDespesas,
  required String subtitulo,
  required Color primaryTextColor,
  required Color secondaryTextColor,
})
```

O `_labelSecao()` e `_subtitulo()` ficam como métodos privados de `_ProfilePageState`.  
O segmented control é construído inline dentro de `_buildFinancialSynthesis` — não justifica widget separado.

---

## Fora do escopo

- Nenhuma mudança na tela de dashboard (issue separado)
- Nenhum novo endpoint Firestore
- Nenhuma nova dependência de pacote
- Sem gráficos no perfil
- Sem comparação entre períodos (ex: mês atual vs mês anterior)
- Sem persistência do período selecionado entre sessões (sempre inicia em "Ano")
