# Card de gastos — aba Mês, semana de domingo e valor ao tocar — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** No `SpendingSummaryCard` da dashboard, semana de domingo a sábado, aba "Semanas" trocada por "Mês" (semanas completas, parte de outro mês apagada), setinhas ‹ › nas duas abas e balão com o valor ao tocar/segurar uma barra.

**Architecture:** As contas de datas e somas saem do widget para funções puras (`spending_period_utils.dart`) que devolvem um `SpendingSummary` pronto para desenhar. As barras + balão viram um widget próprio (`SpendingBarsChart`) que recebe o `TextStyle` base por parâmetro — assim não depende de `google_fonts` e pode ter teste de widget. O card só guarda aba + deslocamento do período e monta as duas peças.

**Tech Stack:** Flutter/Dart, `flutter_test`, `intl` (só `NumberFormat` via `CurrencyFormatter`), `google_fonts` (só no card).

**Spec:** `docs/superpowers/specs/2026-12-02-card-gastos-mes-semanas-design.md`

## Global Constraints

- Branch única para as 3 tasks: `feat/card-gastos-mes` a partir de `main`. Parar ao fim e abrir PR para `main` (pt-BR, ## Resumo / ## Mudanças / ## Como testar). **Nunca dar merge.**
- Commits e PR **sem** `Co-Authored-By` e sem "Generated with Claude Code".
- Cores só de `AppColors` (nada de `Color(0xFF…)` inline). Modelo só `TransactionModel`.
- Semana = **domingo a sábado**. Datas sempre "só dia" (`DateTime(y, m, d)`); somar dias com `DateTime(y, m, d + n)`, nunca `Duration(days:)` (evita erro de horário de verão).
- Nada de `DateFormat` com locale (`pt_BR` só é inicializado em `main.dart`; nos testes quebraria). Nomes de meses/dias em listas `const` em pt-BR.
- Valores em dinheiro sempre via `CurrencyFormatter.format` (o `NumberFormat` usa espaço não separável — nos testes, comparar com `CurrencyFormatter.format(x)`, nunca com literal `'R$ 30,00'`).
- Transações com data **depois de hoje** não entram em nenhuma soma (topo, barras, comparação).
- Só despesas (`TransactionType.expense`) entram nas somas.
- Textos fixos: rótulos de dia `Dom Seg Ter Qua Qui Sex Sáb`; rótulos de semana `Sem 1`…`Sem 6`; títulos `Gastos essa semana` / `Gastos da semana` / `Gastos esse mês` / `Gastos do mês`; abas `Semana` / `Mês`.

## Review Focus

1. **Transação com data futura** (lançada para daqui a uns dias) — não pode inflar o total do mês atual nem a barra da semana em andamento. → teste `ignora despesas depois de hoje` (Task 1).
2. **Mês atual no dia 31 com mês anterior mais curto** (31/03 vs. fevereiro) — a comparação usa fevereiro inteiro, sem estourar a data. → teste `dia 31 limita ao último dia do mês anterior` (Task 1).
3. **Mês que cabe em exatamente 4 semanas** (fevereiro/2026: 1º é domingo, 28 é sábado) — 4 barras, nenhuma com nota de outro mês. → teste `fevereiro de 2026 tem exatamente 4 semanas` (Task 1).
4. **Semana que atravessa o ano** (27/12/2026–02/01/2027) — rótulo e soma corretos nas duas pontas. → testes `semana que vira o ano` e `dezembro de 2026 e janeiro de 2027 compartilham a semana 27/12` (Task 1).
5. **Trocar de período com o balão aberto** — o balão não pode continuar aberto mostrando a barra de índice igual de outro período. → `ValueKey` no `SpendingBarsChart` (Task 3, passo de verificação manual) + teste `novas barras fecham o balão` (Task 2).

---

### Task 1: Funções puras de período (`spending_period_utils.dart`)

**Files:**
- Create: `lib/features/dashboard/utils/spending_period_utils.dart`
- Test: `test/features/dashboard/utils/spending_period_utils_test.dart`

**Interfaces:**
- Consumes: `TransactionModel`, `TransactionType` (`lib/features/transactions/models/transaction_model.dart`); `CurrencyFormatter.format(double)`.
- Produces (usado pelas Tasks 2 e 3):

```dart
class WeekRange { final DateTime start; final DateTime endExclusive; const WeekRange(this.start, this.endExclusive); }

class SpendingBar {
  final String label;        // eixo: 'Dom'… / 'Sem 1'…
  final String detailTitle;  // balão: 'Ter, 01/12' / 'Semana 5 · 29/03–04/04'
  final double total;        // altura da barra (semana/dia inteiro, até hoje)
  final double inPeriod;     // parte em cor normal (== total na aba Semana)
  final String? partialNote; // '<R$ X> em março' só se a semana cruza o mês; senão null
  final bool isPlaceholder;  // período inteiro depois de hoje
  const SpendingBar({...todos required, partialNote opcional, isPlaceholder = false});
}

class SpendingSummary {
  final String title;          // 'Gastos essa semana' etc.
  final String periodLabel;    // '29/11 – 05/12' / 'MARÇO 2026'
  final double total;
  final double? deltaPercent;  // null quando o período anterior somou 0
  final List<SpendingBar> bars;
}

DateTime sundayOf(DateTime date);
List<WeekRange> weeksOfMonth(int year, int month);
SpendingSummary buildWeekSummary(List<TransactionModel> txs, {required DateTime weekStart, required DateTime today});
SpendingSummary buildMonthSummary(List<TransactionModel> txs, {required int year, required int month, required DateTime today});
```

Regras (do spec): topo do Mês = mês do calendário até `min(fim do mês, hoje)`; barra do Mês = semana Dom→Sáb inteira até hoje, `inPeriod` = parte dentro do mês. Comparação: período atual → período anterior até o mesmo dia (no mês, dia limitado ao último dia do mês anterior); período passado → período anterior inteiro. `deltaPercent = (total − anterior) / anterior × 100`. Placeholder: Semana → dia depois de hoje; Mês → semana com `start` depois de hoje. "Atual" = `weekStart == sundayOf(today)` / ano+mês de `today`.

- [ ] **Step 1: Criar a branch e versionar o spec e o plano**

```bash
git checkout -b feat/card-gastos-mes
git add docs/superpowers/specs/2026-12-02-card-gastos-mes-semanas-design.md docs/superpowers/plans/2026-12-02-card-gastos-mes-semanas.md
git commit -m "docs(dashboard): spec e plano do card de gastos por mes"
```

- [ ] **Step 2: Escrever os testes (falhando)**

Helper `_exp(double v, DateTime d)` / `_inc(...)` igual ao de `test/features/profile/profile_synthesis_utils_test.dart`. Casos:

```dart
group('sundayOf', () {
  test('quarta 02/12/2026 → domingo 29/11/2026', () => expect(sundayOf(DateTime(2026, 12, 2)), DateTime(2026, 11, 29)));
  test('domingo devolve o próprio dia', () => expect(sundayOf(DateTime(2026, 11, 29)), DateTime(2026, 11, 29)));
  test('descarta a hora', () => expect(sundayOf(DateTime(2026, 12, 2, 15, 30)), DateTime(2026, 11, 29)));
});

group('weeksOfMonth', () {
  test('março de 2026: 5 semanas, de 01/03 a 04/04', () {
    final w = weeksOfMonth(2026, 3);
    expect(w.length, 5);
    expect(w.first.start, DateTime(2026, 3, 1));
    expect(w.last.start, DateTime(2026, 3, 29));
    expect(w.last.endExclusive, DateTime(2026, 4, 5));
  });
  test('abril de 2026 começa na semana de 29/03', () {
    final w = weeksOfMonth(2026, 4);
    expect(w.length, 5);
    expect(w.first.start, DateTime(2026, 3, 29));
    expect(w.last.start, DateTime(2026, 4, 26));
  });
  test('agosto de 2026 tem 6 semanas', () {
    final w = weeksOfMonth(2026, 8);
    expect(w.length, 6);
    expect(w.first.start, DateTime(2026, 7, 26));
    expect(w.last.start, DateTime(2026, 8, 30));
  });
  test('fevereiro de 2026 tem exatamente 4 semanas', () {
    final w = weeksOfMonth(2026, 2);
    expect(w.length, 4);
    expect(w.first.start, DateTime(2026, 2, 1));
    expect(w.last.endExclusive, DateTime(2026, 3, 1));
  });
  test('dezembro de 2026 e janeiro de 2027 compartilham a semana 27/12', () {
    expect(weeksOfMonth(2026, 12).last.start, DateTime(2026, 12, 27));
    expect(weeksOfMonth(2027, 1).first.start, DateTime(2026, 12, 27));
  });
});

group('buildMonthSummary', () {
  // today = 15/04/2026; despesas: 02/03 100, 31/03 50, 02/04 30, 27/02 20; receita 10/03 999
  test('março (passado): total do mês do calendário e semana 5 em dois tons', () {
    final s = buildMonthSummary(txs, year: 2026, month: 3, today: DateTime(2026, 4, 15));
    expect(s.title, 'Gastos do mês');
    expect(s.periodLabel, 'MARÇO 2026');
    expect(s.total, 150);
    expect(s.bars.length, 5);
    expect(s.bars[4].label, 'Sem 5');
    expect(s.bars[4].detailTitle, 'Semana 5 · 29/03–04/04');
    expect(s.bars[4].total, 80);
    expect(s.bars[4].inPeriod, 50);
    expect(s.bars[4].partialNote, '${CurrencyFormatter.format(50)} em março');
    expect(s.bars[0].partialNote, isNull);
    expect(s.deltaPercent, 650); // (150 − 20) / 20 × 100
  });
  test('abril (atual): semana 1 compartilhada e semanas futuras em placeholder', () {
    final s = buildMonthSummary(txs, year: 2026, month: 4, today: DateTime(2026, 4, 15));
    expect(s.title, 'Gastos esse mês');
    expect(s.total, 30);
    expect(s.bars[0].total, 80);
    expect(s.bars[0].inPeriod, 30);
    expect(s.bars[0].partialNote, '${CurrencyFormatter.format(30)} em abril');
    expect(s.bars[2].isPlaceholder, isFalse); // semana de 12/04 contém hoje
    expect(s.bars[3].isPlaceholder, isTrue);
    expect(s.bars[4].isPlaceholder, isTrue);
  });
  test('ignora despesas depois de hoje', () {
    // + despesa 500 em 20/04/2026, today 15/04
    expect(s.total, 30);
    expect(s.bars[3].total, 0);
  });
  test('mês atual compara com o mês anterior até o mesmo dia', () {
    // today 15/03/2026; despesas 10/02 40, 20/02 60, 05/03 80
    expect(s.deltaPercent, 100);
  });
  test('dia 31 limita ao último dia do mês anterior', () {
    // today 31/03/2026; despesas 28/02 40, 05/03 80
    expect(s.deltaPercent, 100);
  });
  test('deltaPercent é null quando o mês anterior não teve gastos', ...);
});

group('buildWeekSummary', () {
  // today = 02/12/2026 (quarta); despesas 30/11 25, 02/12 10, 23/11 70, 27/11 100
  test('semana atual: Dom→Sáb, dias futuros em placeholder, compara até o mesmo dia', () {
    final s = buildWeekSummary(txs, weekStart: DateTime(2026, 11, 29), today: DateTime(2026, 12, 2));
    expect(s.title, 'Gastos essa semana');
    expect(s.periodLabel, '29/11 – 05/12');
    expect(s.bars.map((b) => b.label), ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb']);
    expect(s.bars[2].detailTitle, 'Ter, 01/12');
    expect(s.bars.where((b) => b.isPlaceholder).length, 3);
    expect(s.total, 35);
    expect(s.deltaPercent, -50); // anterior: 22/11–25/11 = 70 (27/11 fica fora)
    expect(s.bars.every((b) => b.partialNote == null && b.inPeriod == b.total), isTrue);
  });
  test('semana passada: inteira, sem placeholder', () {
    final s = buildWeekSummary(txs, weekStart: DateTime(2026, 11, 22), today: DateTime(2026, 12, 2));
    expect(s.title, 'Gastos da semana');
    expect(s.total, 170);
    expect(s.bars.any((b) => b.isPlaceholder), isFalse);
  });
  test('semana que vira o ano', () {
    final s = buildWeekSummary([], weekStart: DateTime(2026, 12, 27), today: DateTime(2027, 1, 2));
    expect(s.periodLabel, '27/12 – 02/01');
  });
});
```

- [ ] **Step 3: Rodar e ver falhar**

Run: `flutter test test/features/dashboard/utils/spending_period_utils_test.dart`
Expected: FAIL (arquivo `spending_period_utils.dart` não existe).

- [ ] **Step 4: Implementar `spending_period_utils.dart`** com as assinaturas do bloco Interfaces. `weeksOfMonth`: começa em `sundayOf(dia 1)` e avança de 7 em 7 enquanto `start` ≤ último dia do mês. Uma função privada `_sum(txs, start, endExclusive, today)` que já corta em `today + 1 dia` resolve a regra de "depois de hoje" em todos os lugares.

- [ ] **Step 5: Rodar e ver passar**

Run: `flutter test test/features/dashboard/utils/spending_period_utils_test.dart`
Expected: todos PASS.

- [ ] **Step 6: Commit**

```bash
git add lib/features/dashboard/utils/spending_period_utils.dart test/features/dashboard/utils/spending_period_utils_test.dart
git commit -m "feat(dashboard): calculo de semanas de domingo e resumo de gastos por mes"
```

---

### Task 2: Barras com balão (`SpendingBarsChart`)

**Files:**
- Create: `lib/features/dashboard/widgets/spending_bars_chart.dart`
- Test: `test/features/dashboard/widgets/spending_bars_chart_test.dart`

**Interfaces:**
- Consumes: `SpendingBar` (Task 1), `AppColors`, `CurrencyFormatter`.
- Produces (usado pela Task 3):

```dart
class SpendingBarsChart extends StatefulWidget {
  const SpendingBarsChart({super.key, required this.bars, required this.textStyle, required this.labelColor, required this.gridColor});
  final List<SpendingBar> bars;
  final TextStyle textStyle;  // estilo base (o card passa GoogleFonts.inter(); o teste passa const TextStyle())
  final Color labelColor;     // rótulos do eixo e tracejado (o antigo textTertiary)
  final Color gridColor;
}
```

Comportamento (do spec): leva junto o desenho atual do card — área de 160px, barras até 120px, mínimo 6px para valor > 0, linha guia no topo, rótulo `R$ <topo do eixo>` à direita (`topo = maior total × 1,3`, ou 200 se tudo 0), placeholder tracejado. Barra em dois tons: parte `inPeriod` embaixo em `AppColors.primary`; `total − inPeriod` em cima em `AppColors.primary` com alpha ~0,35, a pílula inteira com cantos arredondados. Seleção = índice local (`int?`):
- `onTapUp` numa barra: abre; na mesma barra aberta: fecha. Placeholder: não abre.
- `onLongPressStart`/`onLongPressMoveUpdate`: seleciona a barra sob o dedo (`(dx / (largura / n)).floor().clamp(0, n − 1)`), ignorando placeholder; soltar mantém.
- `TapRegion(onTapOutside:)` fecha.
- `didUpdateWidget` com `bars` diferente (identidade da lista) → fecha.
- Balão acima da área das barras, centralizado na barra e preso dentro de `[0, largura − larguraDoBalão]`. Conteúdo: `detailTitle`, `CurrencyFormatter.format(total)` em negrito, e `partialNote` numa terceira linha quando não for null.

- [ ] **Step 1: Escrever os testes (falhando)**

Montar com `MaterialApp(home: Scaffold(body: SizedBox(width: 350, child: SpendingBarsChart(...))))` e 5 barras (a 4ª e a 5ª: a 4ª com `partialNote: 'R\$ 30,00 em março'`, a 5ª `isPlaceholder: true`). Achar as barras pelos rótulos (`find.text('Sem 2')`).

```dart
testWidgets('tocar numa barra mostra título e valor', (t) async {
  await t.tap(find.text('Sem 2')); await t.pump();
  expect(find.text('Semana 2 · 08/03–14/03'), findsOneWidget);
  expect(find.text(CurrencyFormatter.format(120)), findsOneWidget);
});
testWidgets('tocar de novo na mesma barra fecha o balão', ...);       // findsNothing no título
testWidgets('barra com partialNote mostra a terceira linha', ...);     // find.text('R\$ 30,00 em março')
testWidgets('placeholder não abre balão', ...);                        // tap 'Sem 5' → nenhum detailTitle
testWidgets('segurar e arrastar move o balão para outra barra', (t) async {
  final g = await t.startGesture(t.getCenter(find.text('Sem 1')));
  await t.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  await g.moveTo(t.getCenter(find.text('Sem 3'))); await t.pump();
  await g.up(); await t.pump();
  expect(find.text('Semana 3 · 15/03–21/03'), findsOneWidget);
  expect(find.text('Semana 1 · 01/03–07/03'), findsNothing);
});
testWidgets('novas barras fecham o balão', ...); // abre, faz pumpWidget com outra lista → título some
```

- [ ] **Step 2: Rodar e ver falhar**

Run: `flutter test test/features/dashboard/widgets/spending_bars_chart_test.dart`
Expected: FAIL (widget não existe).

- [ ] **Step 3: Implementar `SpendingBarsChart`** conforme a interface e o comportamento acima. Sem `google_fonts` neste arquivo — todo texto deriva de `widget.textStyle.copyWith(...)`.

- [ ] **Step 4: Rodar e ver passar**

Run: `flutter test test/features/dashboard/widgets/spending_bars_chart_test.dart`
Expected: todos PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/dashboard/widgets/spending_bars_chart.dart test/features/dashboard/widgets/spending_bars_chart_test.dart
git commit -m "feat(dashboard): barras de gastos com balao ao tocar e barra em dois tons"
```

---

### Task 3: Card usa abas Semana/Mês com setinhas + documentação

**Files:**
- Modify: `lib/features/dashboard/widgets/spending_summary_card.dart` (substitui `_PeriodMode.weeks`, `_mondayOf`, `_sumExpenses`, o bloco de cálculo das linhas 58–105 e `_buildBarColumn`)
- Modify: `CLAUDE.md` (estrutura de pastas + itens "Card de gastos da dashboard (RF011)" e "Consistência visual" + RF011 na tabela)

**Interfaces:**
- Consumes: `sundayOf`, `buildWeekSummary`, `buildMonthSummary`, `SpendingSummary` (Task 1); `SpendingBarsChart` (Task 2).
- Produces: nada novo — `SpendingSummaryCard({required List<TransactionModel> transactions})` mantém a mesma assinatura (`recent_transactions_section.dart` não muda).

Estado: `_PeriodMode { week, month }` e `int _offset = 0` (0 = atual, −1 = anterior…). Semana: `weekStart = DateTime(s.year, s.month, s.day + 7 * _offset)` com `s = sundayOf(hoje)`. Mês: `DateTime(hoje.year, hoje.month + _offset)`. Trocar de aba → `_offset = 0`. Layout: cabeçalho (título do `SpendingSummary` + toggle `Semana`/`Mês`), linha `IconButton(Icons.chevron_left)` · `periodLabel` · `IconButton(Icons.chevron_right)` (› com `onPressed: null` quando `_offset == 0`), valor + variação (código atual), `SpendingBarsChart(key: ValueKey('${_mode.name}$_offset'), bars: …, textStyle: GoogleFonts.inter(), …)`.

- [ ] **Step 1: Reescrever o card** conforme acima, removendo o código morto (`weeksCount`, `_mondayOf`, `_sumExpenses`, `_Bar`, `_buildBarColumn`, import de `intl` se sobrar sem uso).

- [ ] **Step 2: Atualizar `CLAUDE.md`** — novos arquivos na árvore (`dashboard/utils/spending_period_utils.dart`, `dashboard/widgets/spending_bars_chart.dart`), descrição do card (semana Dom→Sáb, aba Mês com semanas completas e parte de outro mês apagada, topo = mês do calendário, setinhas, balão) e os novos testes no débito técnico #1.

- [ ] **Step 3: Análise e suíte inteira**

Run: `flutter analyze` → Expected: `No issues found!`
Run: `flutter test` → Expected: `All tests passed!`

- [ ] **Step 4: Verificação manual no celular/emulador** (`flutter run`), conferindo:
  - Aba Semana mostra Dom…Sáb, dias depois de hoje tracejados, › desabilitada; ‹ volta uma semana e o rótulo muda (ex.: `22/11 – 28/11`).
  - Aba Mês mostra `DEZEMBRO 2026`, Sem 1 = 29/11–05/12 com a parte de novembro apagada; ‹ vai para novembro e a Sem 5 é a mesma semana, com a parte de dezembro apagada.
  - Número do topo de um mês = total de despesas desse mês na tela de Extratos.
  - Tocar abre/fecha o balão; segurar e arrastar move; com o balão aberto, tocar ‹ fecha o balão.
  - Tema claro e escuro.

- [ ] **Step 5: Commit, push e PR (sem merge)**

```bash
git add lib/features/dashboard/widgets/spending_summary_card.dart CLAUDE.md
git commit -m "feat(dashboard): card de gastos com abas Semana/Mes, setinhas e balao"
git push -u origin feat/card-gastos-mes
gh pr create --base main --title "feat(dashboard): card de gastos por mes, semana de domingo e valor ao tocar" --body "<## Resumo / ## Mudanças / ## Como testar, em pt-BR, sem atribuição>"
```
Parar aqui e avisar o usuário para revisar.
