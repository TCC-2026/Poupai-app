# RF020 — Síntese de dados no perfil — Plano de Implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Adicionar um card de síntese financeira à tela de perfil exibindo saldo acumulado, receitas e despesas do período selecionado (mês ou ano atual), com segmented control para alternar e botão de olho para ocultar valores.

**Architecture:** Funções de cálculo puras extraídas para `profile_synthesis_utils.dart` (testáveis via TDD). A `profile_page.dart` recebe dois novos campos de estado (`_isVisible`, `_modoAno`) e três novos métodos de widget (`_buildFinancialSynthesis`, `_buildSegmentedControl`, `_buildPill`). O `StreamBuilder` já existente é expandido para computar os totais do período.

**Tech Stack:** Flutter · Material Icons (já disponível) · `AppColors` · `CurrencyFormatter` · `GoogleFonts.inter`

---

## Mapa de arquivos

| Ação | Arquivo |
|---|---|
| Criar | `lib/features/profile/utils/profile_synthesis_utils.dart` |
| Criar | `test/features/profile/profile_synthesis_utils_test.dart` |
| Modificar | `lib/features/profile/pages/profile_page.dart` |

---

## Task 1: Testes para as funções de cálculo

**Files:**
- Create: `test/features/profile/profile_synthesis_utils_test.dart`

- [ ] **Criar o arquivo de teste**

```dart
// test/features/profile/profile_synthesis_utils_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:poupai_app/features/profile/utils/profile_synthesis_utils.dart';
import 'package:poupai_app/features/transactions/models/transaction_model.dart';

TransactionModel _tx({
  required TransactionType type,
  required double value,
  required DateTime date,
}) =>
    TransactionModel(
      id: 'test',
      titulo: 'Teste',
      value: value,
      date: date,
      category: 'Outros',
      type: type,
    );

void main() {
  final jan = DateTime(2026, 1, 10);
  final mar = DateTime(2026, 3, 5);
  final mai = DateTime(2026, 5, 15);
  final agora = DateTime(2026, 5, 21);

  final txs = [
    _tx(type: TransactionType.income,  value: 1000, date: jan),
    _tx(type: TransactionType.expense, value: 400,  date: mar),
    _tx(type: TransactionType.income,  value: 500,  date: mai),
    _tx(type: TransactionType.expense, value: 200,  date: mai),
  ];

  group('filtrarPorPeriodo', () {
    test('modo ano retorna todas as transações do ano corrente', () {
      final resultado = filtrarPorPeriodo(txs, true, agora);
      expect(resultado.length, 4);
    });

    test('modo mês retorna apenas as transações do mês corrente', () {
      final resultado = filtrarPorPeriodo(txs, false, agora);
      expect(resultado.length, 2);
    });

    test('modo ano exclui transações de outro ano', () {
      final outroAno = [_tx(type: TransactionType.income, value: 100, date: DateTime(2025, 12, 1))];
      expect(filtrarPorPeriodo(outroAno, true, agora), isEmpty);
    });
  });

  group('calcSubtitulo', () {
    test('modo mês retorna mês e ano atual', () {
      expect(calcSubtitulo([], false, agora), 'mai 2026');
    });

    test('modo ano com transações de jan a mai retorna intervalo', () {
      final filtradas = filtrarPorPeriodo(txs, true, agora);
      expect(calcSubtitulo(filtradas, true, agora), 'jan–mai 2026');
    });

    test('modo ano sem transações retorna só o ano', () {
      expect(calcSubtitulo([], true, agora), '2026');
    });

    test('modo ano com única transação no mês atual retorna mês e ano', () {
      final filtradas = [_tx(type: TransactionType.income, value: 100, date: mai)];
      expect(calcSubtitulo(filtradas, true, agora), 'mai 2026');
    });
  });

  group('calcLabelSecao', () {
    test('modo ano retorna RESUMO + ano', () {
      expect(calcLabelSecao(true, agora), 'RESUMO 2026');
    });

    test('modo mês retorna RESUMO + mês maiúsculo + ano', () {
      expect(calcLabelSecao(false, agora), 'RESUMO MAI 2026');
    });
  });

  group('pluralLancamento', () {
    test('retorna singular quando n = 1', () {
      expect(pluralLancamento(1), '1 lançamento');
    });

    test('retorna plural quando n = 0', () {
      expect(pluralLancamento(0), '0 lançamentos');
    });

    test('retorna plural quando n > 1', () {
      expect(pluralLancamento(5), '5 lançamentos');
    });
  });
}
```

- [ ] **Rodar os testes — confirmar que falham por arquivo inexistente**

```bash
flutter test test/features/profile/profile_synthesis_utils_test.dart
```

Esperado: erro de compilação (`Target of URI doesn't exist`).

---

## Task 2: Criar `profile_synthesis_utils.dart`

**Files:**
- Create: `lib/features/profile/utils/profile_synthesis_utils.dart`

- [ ] **Criar o arquivo com as funções puras**

```dart
// lib/features/profile/utils/profile_synthesis_utils.dart
import 'package:poupai_app/features/transactions/models/transaction_model.dart';

const _meses = ['jan','fev','mar','abr','mai','jun','jul','ago','set','out','nov','dez'];

List<TransactionModel> filtrarPorPeriodo(
  List<TransactionModel> txs,
  bool modoAno,
  DateTime agora,
) {
  return modoAno
      ? txs.where((tx) => tx.date.year == agora.year).toList()
      : txs.where((tx) =>
          tx.date.year == agora.year && tx.date.month == agora.month).toList();
}

String calcSubtitulo(
  List<TransactionModel> txsFiltradas,
  bool modoAno,
  DateTime agora,
) {
  if (!modoAno) return '${_meses[agora.month - 1]} ${agora.year}';
  if (txsFiltradas.isEmpty) return '${agora.year}';
  final inicio = txsFiltradas
      .map((tx) => tx.date)
      .reduce((a, b) => a.isBefore(b) ? a : b);
  if (inicio.month == agora.month) return '${_meses[agora.month - 1]} ${agora.year}';
  return '${_meses[inicio.month - 1]}–${_meses[agora.month - 1]} ${agora.year}';
}

String calcLabelSecao(bool modoAno, DateTime agora) {
  return modoAno
      ? 'RESUMO ${agora.year}'
      : 'RESUMO ${_meses[agora.month - 1].toUpperCase()} ${agora.year}';
}

String pluralLancamento(int n) => n == 1 ? '1 lançamento' : '$n lançamentos';
```

- [ ] **Rodar os testes — confirmar que passam**

```bash
flutter test test/features/profile/profile_synthesis_utils_test.dart
```

Esperado: `All tests passed`.

- [ ] **Commitar**

```bash
git add lib/features/profile/utils/profile_synthesis_utils.dart test/features/profile/profile_synthesis_utils_test.dart
git commit -m "feat: funções de cálculo para síntese do perfil (RF020)"
```

---

## Task 3: Adicionar estado e métodos de widget ao `profile_page.dart`

**Files:**
- Modify: `lib/features/profile/pages/profile_page.dart`

- [ ] **Adicionar import do utils e do AppColors no topo do arquivo** (após os imports existentes)

```dart
import '../utils/profile_synthesis_utils.dart';
import '../../../core/constants/app_colors.dart';
```

> `AppColors` pode já estar importado — verificar antes de duplicar.

- [ ] **Adicionar os dois campos de estado em `_ProfilePageState`** (logo após a linha `final transactionRepository = TransactionRepository();`)

```dart
bool _isVisible = true;
bool _modoAno = true;
```

- [ ] **Adicionar o método `_buildSegmentedControl`** (antes do método `build`)

```dart
Widget _buildSegmentedControl(Color secondaryTextColor) {
  final colorScheme = Theme.of(context).colorScheme;
  return Container(
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(30),
    ),
    padding: const EdgeInsets.all(3),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSegBtn('Mês', !_modoAno, colorScheme),
        _buildSegBtn('Ano', _modoAno, colorScheme),
      ],
    ),
  );
}

Widget _buildSegBtn(String label, bool ativo, ColorScheme colorScheme) {
  return GestureDetector(
    onTap: () => setState(() => _modoAno = label == 'Ano'),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: ativo ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: ativo ? AppColors.primary : colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}
```

- [ ] **Adicionar o método `_buildPill`** (após `_buildSegBtn`)

```dart
Widget _buildPill({
  required String label,
  required double valor,
  required Color cor,
  required int lancamentos,
  required Color secondaryTextColor,
}) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(14),
    ),
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.inter(
                color: secondaryTextColor.withValues(alpha: 0.7),
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          _isVisible ? CurrencyFormatter.format(valor) : 'R\$ •••',
          style: GoogleFonts.inter(
            color: cor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          pluralLancamento(lancamentos),
          style: GoogleFonts.inter(
            color: secondaryTextColor.withValues(alpha: 0.5),
            fontSize: 10,
          ),
        ),
      ],
    ),
  );
}
```

- [ ] **Adicionar o método `_buildFinancialSynthesis`** (após `_buildPill`)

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
}) {
  final saldoColor = saldo >= 0 ? AppColors.positive : AppColors.negative;

  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.primary.withValues(alpha: 0.15),
          AppColors.primary.withValues(alpha: 0.04),
        ],
      ),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
      borderRadius: BorderRadius.circular(20),
    ),
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSegmentedControl(secondaryTextColor),
            GestureDetector(
              onTap: () => setState(() => _isVisible = !_isVisible),
              child: Icon(
                _isVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: secondaryTextColor,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Saldo acumulado',
          style: GoogleFonts.inter(color: secondaryTextColor, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Text(
          _isVisible ? CurrencyFormatter.format(saldo) : 'R\$ •••••••',
          style: GoogleFonts.inter(
            color: saldoColor,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitulo,
          style: GoogleFonts.inter(
            color: secondaryTextColor.withValues(alpha: 0.6),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 18),
        Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildPill(
                label: 'Receitas',
                valor: receitas,
                cor: AppColors.positive,
                lancamentos: nReceitas,
                secondaryTextColor: secondaryTextColor,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildPill(
                label: 'Despesas',
                valor: despesas,
                cor: AppColors.negative,
                lancamentos: nDespesas,
                secondaryTextColor: secondaryTextColor,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
```

- [ ] **Verificar que o arquivo compila sem erros**

```bash
flutter analyze lib/features/profile/pages/profile_page.dart
```

Esperado: sem erros (pode haver warnings sobre `BuildContext` async — já preexistentes, ignorar).

---

## Task 4: Expandir o `StreamBuilder` e integrar o card no `build()`

**Files:**
- Modify: `lib/features/profile/pages/profile_page.dart`

- [ ] **Substituir o bloco `StreamBuilder` existente** (linhas 99–133 do arquivo atual) pelo novo, que computa os totais e renderiza a síntese

```dart
StreamBuilder<List<TransactionModel>>(
  stream: transactionRepository.getCombinedTransactions(),
  builder: (context, snapshot) {
    final txs = snapshot.data ?? [];
    final agora = DateTime.now();

    // Totais para os stat cards (sempre all-time)
    final user = authRepository.currentUser;
    final creationTime = user?.metadata.creationTime ?? agora;
    final daysActive = agora.difference(creationTime).inDays;
    final monthsActive = (daysActive / 30).ceil();
    final displayMonths = monthsActive > 0 ? monthsActive : 1;

    // Totais para a síntese (filtrados por período)
    final txsFiltradas = filtrarPorPeriodo(txs, _modoAno, agora);
    final receitas = txsFiltradas
        .where((tx) => tx.type == TransactionType.income)
        .fold<double>(0, (sum, tx) => sum + tx.value);
    final despesas = txsFiltradas
        .where((tx) => tx.type == TransactionType.expense)
        .fold<double>(0, (sum, tx) => sum + tx.value);
    final saldo = receitas - despesas;
    final nReceitas =
        txsFiltradas.where((tx) => tx.type == TransactionType.income).length;
    final nDespesas =
        txsFiltradas.where((tx) => tx.type == TransactionType.expense).length;
    final subtitulo = calcSubtitulo(txsFiltradas, _modoAno, agora);

    return Column(
      children: [
        // Label de seção — reutiliza _buildSectionTitle já existente no arquivo
        _buildSectionTitle(calcLabelSecao(_modoAno, agora), secondaryTextColor),
        // Card de síntese
        _buildFinancialSynthesis(
          saldo: saldo,
          receitas: receitas,
          despesas: despesas,
          nReceitas: nReceitas,
          nDespesas: nDespesas,
          subtitulo: subtitulo,
          primaryTextColor: primaryTextColor,
          secondaryTextColor: secondaryTextColor,
        ),
        const SizedBox(height: 12),
        // Stat cards existentes
        Row(
          children: [
            _buildStatCard(
              icon: Icons.receipt_long,
              value: '${txs.length}',
              label: 'Transações',
              cardColor: cardColor,
              accentColor: accentGreen,
              primaryTextColor: primaryTextColor,
              secondaryTextColor: secondaryTextColor,
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              icon: Icons.calendar_month,
              value: '$displayMonths',
              label: displayMonths == 1 ? 'Mês ativo' : 'Meses ativos',
              cardColor: cardColor,
              accentColor: Colors.blueAccent,
              primaryTextColor: primaryTextColor,
              secondaryTextColor: secondaryTextColor,
            ),
          ],
        ),
      ],
    );
  },
),
```

> **Atenção:** o bloco acima usa `secondaryTextColor`, `primaryTextColor`, `cardColor` e `accentGreen` que já são declarados no início do método `build()` atual. Confirme que essas variáveis estão visíveis no escopo antes do `StreamBuilder`.

- [ ] **Verificar que compila**

```bash
flutter analyze lib/features/profile/pages/profile_page.dart
```

Esperado: sem erros novos.

- [ ] **Rodar todos os testes do projeto**

```bash
flutter test
```

Esperado: `All tests passed`.

- [ ] **Commitar**

```bash
git add lib/features/profile/pages/profile_page.dart
git commit -m "feat: RF020 — síntese financeira anual/mensal no perfil com toggle e visibilidade"
```

---

## Task 5: Verificação manual e atualização do CLAUDE.md

**Files:**
- Modify: `CLAUDE.md`

- [ ] **Subir o app e navegar até o perfil**

```bash
flutter run
```

Verificar na tela de Perfil:
1. O card de síntese aparece entre o header e os stat cards
2. Label da seção mostra `"RESUMO 2026"`
3. O segmented control tem os botões "Mês" e "Ano" — "Ano" ativo por padrão (verde)
4. Os valores de saldo, receitas e despesas são calculados corretamente
5. Tocar em "Mês" muda os valores e o label para `"RESUMO MAI 2026"`
6. Tocar novamente em "Ano" restaura os valores anuais
7. Tocar no ícone de olho oculta todos os valores (`R$ •••••••` / `R$ •••`)
8. Tocar no olho novamente restaura os valores
9. Saldo negativo (se aplicável) aparece em vermelho
10. Os stat cards mostram os ícones `receipt_long` e `calendar_month`

- [ ] **Atualizar `CLAUDE.md`** — alterar o status do RF020

Localizar a linha:

```
| RF020 | Síntese de dados no perfil | **Pendente** |
```

Substituir por:

```
| RF020 | Síntese de dados no perfil | Implementado (`ProfilePage`: card hero com saldo acumulado, receitas e despesas filtrados por mês ou ano atual; segmented control "Mês/Ano"; botão de visibilidade) |
```

- [ ] **Commitar**

```bash
git add CLAUDE.md
git commit -m "docs: marca RF020 como implementado no CLAUDE.md"
```
