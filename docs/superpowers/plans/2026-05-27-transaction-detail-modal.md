# Transaction Detail Modal — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ao tocar em um `TransactionTile` na tela de Extratos, exibir um bottom sheet com os detalhes completos da transação (header colorido por tipo, cards de data/categoria, descrição e botões Fechar/Editar).

**Architecture:** `TransactionTile` recebe novo callback `onTap` opcional; quando `_offsetX.abs() <= 0.5` e `onTap != null`, o toque chama `onTap` em vez de fechar o swipe. `TransactionsPage` implementa `_showTransactionDetail` com `showModalBottomSheet` — sem widget separado. Helpers `_infoCard`, `_descriptionCard` e `_formatDate` são métodos privados da página.

**Tech Stack:** Flutter, `showModalBottomSheet`, `AppColors`, `AppCategories`, `CurrencyFormatter`.

---

## Arquivos

| Ação | Arquivo |
|------|---------|
| Modificar | `lib/core/widgets/transaction_tile.dart` |
| Modificar | `lib/features/transactions/pages/transactions_page.dart` |
| Modificar (testes) | `test/core/widgets/transaction_tile_test.dart` |

---

## Task 1: Adicionar `onTap` ao `TransactionTile`

**Files:**
- Modify: `lib/core/widgets/transaction_tile.dart`
- Test: `test/core/widgets/transaction_tile_test.dart`

- [ ] **Step 1: Escrever os testes que vão falhar**

Adicione ao final do grupo `'TransactionTile com callbacks'` em `test/core/widgets/transaction_tile_test.dart`:

```dart
    testWidgets('onTap é chamado ao tocar no tile sem swipe aberto',
        (tester) async {
      bool tapCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () {},
            onDelete: () {},
            onTap: () => tapCalled = true,
          ),
        ),
      ));

      await tester.tap(find.text('Mercado'));
      await tester.pump();

      expect(tapCalled, isTrue);
    });

    testWidgets('onTap NÃO é chamado quando o swipe está aberto',
        (tester) async {
      bool tapCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () {},
            onDelete: () {},
            onTap: () => tapCalled = true,
          ),
        ),
      ));

      // Abre o swipe sem ultrapassar o threshold de ação
      await tester.drag(find.text('Mercado'), const Offset(-60, 0));
      await tester.pump();

      await tester.tap(find.text('Mercado'));
      await tester.pump();

      expect(tapCalled, isFalse);
    });
```

- [ ] **Step 2: Rodar os testes e confirmar que falham**

```
flutter test test/core/widgets/transaction_tile_test.dart
```

Esperado: FAIL — `onTap` não é parâmetro reconhecido de `TransactionTile`.

- [ ] **Step 3: Adicionar o parâmetro `onTap` ao `TransactionTile`**

Em `lib/core/widgets/transaction_tile.dart`, adicione o campo e o parâmetro no construtor:

```dart
// Na classe TransactionTile — adicionar junto aos outros callbacks:
final VoidCallback? onTap;

const TransactionTile({
  super.key,
  required this.transaction,
  this.isCompact = false,
  this.onEdit,
  this.onDelete,
  this.onTap,        // ← novo
  this.peek = false,
});
```

- [ ] **Step 4: Conectar `onTap` no `GestureDetector`**

Ainda em `transaction_tile.dart`, localize o `GestureDetector` dentro do método `build` e altere a linha `onTap`:

```dart
// Antes:
onTap: _offsetX.abs() > 0.5 ? _close : null,

// Depois:
onTap: _offsetX.abs() > 0.5 ? _close : widget.onTap,
```

- [ ] **Step 5: Rodar os testes e confirmar que passam**

```
flutter test test/core/widgets/transaction_tile_test.dart
```

Esperado: todos os 7 testes passando.

- [ ] **Step 6: Commit**

```bash
git add lib/core/widgets/transaction_tile.dart test/core/widgets/transaction_tile_test.dart
git commit -m "feat: add onTap callback to TransactionTile"
```

---

## Task 2: Implementar `_showTransactionDetail` em `TransactionsPage`

**Files:**
- Modify: `lib/features/transactions/pages/transactions_page.dart`

- [ ] **Step 1: Adicionar helper `_formatDate` à classe `_TransactionsPageState`**

Adicione junto aos outros helpers como `_getMonthName`:

```dart
String _formatDate(DateTime date) {
  const months = [
    'jan.', 'fev.', 'mar.', 'abr.', 'mai.', 'jun.',
    'jul.', 'ago.', 'set.', 'out.', 'nov.', 'dez.'
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}
```

- [ ] **Step 2: Adicionar helper `_infoCard`**

```dart
Widget _infoCard(String label, String value, bool isDark) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 9),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF252525) : Colors.black.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 8,
            color: Color(0xFF666666),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? const Color(0xFFDDDDDD) : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
```

- [ ] **Step 3: Adicionar helper `_descriptionCard`**

```dart
Widget _descriptionCard(String description, bool isDark) {
  final hasDesc = description.isNotEmpty;
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 9),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF252525) : Colors.black.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DESCRIÇÃO',
          style: TextStyle(
            fontSize: 8,
            color: Color(0xFF666666),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          hasDesc ? description : 'Sem descrição',
          style: TextStyle(
            fontSize: 9,
            height: 1.4,
            color: hasDesc
                ? const Color(0xFFAAAAAA)
                : (isDark ? Colors.white24 : Colors.black26),
          ),
        ),
      ],
    ),
  );
}
```

- [ ] **Step 4: Adicionar método `_showTransactionDetail`**

```dart
void _showTransactionDetail(BuildContext context, TransactionModel tx) {
  final isIncome = tx.type == TransactionType.income;
  final color = isIncome ? AppColors.positive : AppColors.negative;
  final isDark = Theme.of(context).brightness == Brightness.dark;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header colorido
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 32,
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        AppCategories.allCategories[tx.category] ?? Icons.category,
                        color: color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.title.isNotEmpty ? tx.title : tx.category,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${isIncome ? '+ ' : '- '}${CurrencyFormatter.format(tx.value)}',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _infoCard('Data', _formatDate(tx.date), isDark)),
                    const SizedBox(width: 6),
                    Expanded(child: _infoCard('Categoria', tx.category, isDark)),
                  ],
                ),
                const SizedBox(height: 6),
                _descriptionCard(tx.description, isDark),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF333333)),
                          foregroundColor: isDark ? Colors.white54 : Colors.black54,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text(
                          'Fechar',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddTransactionPage(transaction: tx),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 14),
                        label: const Text(
                          'Editar',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
```

- [ ] **Step 5: Conectar `onTap` em cada `TransactionTile` em `_buildGroupedList`**

Localize o bloco `TransactionTile(` dentro de `_buildGroupedList` e adicione o parâmetro `onTap`:

```dart
tiles.add(TransactionTile(
  key: ValueKey(tx.id),
  transaction: tx,
  peek: shouldPeek,
  onTap: () => _showTransactionDetail(context, tx),   // ← novo
  onEdit: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AddTransactionPage(transaction: tx),
    ),
  ),
  onDelete: () => _confirmDelete(context, tx),
));
```

- [ ] **Step 6: Rodar os testes do tile para garantir que nada quebrou**

```
flutter test test/core/widgets/transaction_tile_test.dart
```

Esperado: todos os 7 testes passando.

- [ ] **Step 7: Rodar o app e testar manualmente**

```
flutter run
```

Checklist manual:
- [ ] Tocar em uma transação na tela Extratos abre o bottom sheet
- [ ] Header exibe fundo vermelho para despesas, verde para receitas
- [ ] Ícone, título e valor corretos no header
- [ ] Cards de Data e Categoria exibem valores corretos
- [ ] Transação sem descrição exibe "Sem descrição" em cor apagada
- [ ] Botão "Fechar" fecha o modal sem navegar
- [ ] Botão "Editar" fecha o modal e abre `AddTransactionPage` com os campos preenchidos
- [ ] Swipe aberto + toque no tile fecha o swipe, não abre o modal

- [ ] **Step 8: Commit**

```bash
git add lib/features/transactions/pages/transactions_page.dart
git commit -m "feat: add transaction detail bottom sheet on tile tap"
```
