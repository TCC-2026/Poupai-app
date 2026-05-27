# Editar e Excluir Transações — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Adicionar swipe-to-edit/delete em cada `TransactionTile` na tela Extratos, com formulário unificado de criação/edição em `AddTransactionPage`.

**Architecture:** `TransactionTile` converte para `StatefulWidget` com `AnimationController` que desliza o tile sobre botões fixos (Stack). `TransactionsPage` orquestra peek animation (SharedPreferences) e fornece callbacks. `AddTransactionPage` recebe `TransactionModel?` opcional e muda comportamento com base no modo.

**Tech Stack:** Flutter `AnimationController`, `GestureDetector`, `SharedPreferences ^2.3.2`, `cloud_firestore` `.update()` / `.delete()`.

---

## File Map

| Ação | Arquivo |
|---|---|
| Modify | `pubspec.yaml` |
| Modify | `lib/core/interfaces/i_transaction_repository.dart` |
| Modify | `lib/features/transactions/repositories/transaction_repository.dart` |
| Modify | `lib/core/widgets/transaction_tile.dart` |
| Modify | `lib/features/transactions/pages/add_transaction_page.dart` |
| Modify | `lib/features/transactions/pages/transactions_page.dart` |
| Create | `test/features/transactions/repositories/transaction_repository_contract_test.dart` |
| Create | `test/core/widgets/transaction_tile_test.dart` |
| Modify | `CLAUDE.md` |

---

### Task 1: Repository — novos métodos + shared_preferences

**Files:**
- Modify: `pubspec.yaml`
- Modify: `lib/core/interfaces/i_transaction_repository.dart`
- Modify: `lib/features/transactions/repositories/transaction_repository.dart`
- Create: `test/features/transactions/repositories/transaction_repository_contract_test.dart`

- [ ] **Step 1: Escrever o teste de contrato (falha de compilação esperada)**

Crie `test/features/transactions/repositories/transaction_repository_contract_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/core/interfaces/i_transaction_repository.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';

class _FakeRepo implements ITransactionRepository {
  @override
  Future<void> addTransaction(TransactionModel transaction) async {}

  @override
  Stream<List<TransactionModel>> getCombinedTransactions() => Stream.value([]);

  @override
  Future<void> updateTransaction(String id, TransactionModel transaction) async {}

  @override
  Future<void> deleteTransaction(String id) async {}
}

void main() {
  test('ITransactionRepository expõe updateTransaction e deleteTransaction', () {
    final repo = _FakeRepo();
    expect(repo, isA<ITransactionRepository>());
  });
}
```

- [ ] **Step 2: Rodar o teste para confirmar a falha**

```
flutter test test/features/transactions/repositories/transaction_repository_contract_test.dart
```

Esperado: erro de compilação — `_FakeRepo` implementa métodos que não existem na interface.

- [ ] **Step 3: Atualizar a interface**

Em `lib/core/interfaces/i_transaction_repository.dart`:

```dart
import '../../features/transactions/models/transaction_model.dart';

abstract class ITransactionRepository {
  Future<void> addTransaction(TransactionModel transaction);
  Stream<List<TransactionModel>> getCombinedTransactions();
  Future<void> updateTransaction(String id, TransactionModel transaction);
  Future<void> deleteTransaction(String id);
}
```

- [ ] **Step 4: Implementar os métodos no repositório**

Em `lib/features/transactions/repositories/transaction_repository.dart`, adicionar após `getCombinedTransactions()`:

```dart
  @override
  Future<void> updateTransaction(String id, TransactionModel transaction) async {
    if (_userId.isEmpty) throw Exception('Usuário não autenticado');
    await _transacoesRef.doc(id).update(transaction.toMap());
  }

  @override
  Future<void> deleteTransaction(String id) async {
    if (_userId.isEmpty) throw Exception('Usuário não autenticado');
    await _transacoesRef.doc(id).delete();
  }
```

- [ ] **Step 5: Adicionar shared_preferences ao pubspec.yaml**

Em `pubspec.yaml`, dentro de `dependencies:`, após `home_widget`:

```yaml
  shared_preferences: ^2.3.2
```

- [ ] **Step 6: Baixar a dependência**

```
flutter pub get
```

Esperado: saída sem erros, `pubspec.lock` atualizado com `shared_preferences`.

- [ ] **Step 7: Rodar o teste para confirmar que passa**

```
flutter test test/features/transactions/repositories/transaction_repository_contract_test.dart
```

Esperado: `All tests passed!`

- [ ] **Step 8: Rodar todos os testes para confirmar sem regressões**

```
flutter test
```

Esperado: todos os testes passam.

- [ ] **Step 9: Commit**

```
git add pubspec.yaml pubspec.lock lib/core/interfaces/i_transaction_repository.dart lib/features/transactions/repositories/transaction_repository.dart test/features/transactions/repositories/transaction_repository_contract_test.dart
git commit -m "feat: add updateTransaction and deleteTransaction to repository"
```

---

### Task 2: TransactionTile — swipe-to-reveal com peek animation

**Files:**
- Modify: `lib/core/widgets/transaction_tile.dart`
- Create: `test/core/widgets/transaction_tile_test.dart`

- [ ] **Step 1: Escrever os testes de widget (falham antes da implementação)**

Crie `test/core/widgets/transaction_tile_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/core/widgets/transaction_tile.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';

final _tx = TransactionModel(
  id: 'tx-1',
  titulo: 'Mercado',
  value: 180.0,
  date: DateTime(2026, 5, 21),
  category: 'Alimentação',
  type: TransactionType.expense,
);

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: child),
    );

void main() {
  group('TransactionTile sem callbacks', () {
    testWidgets('renderiza sem botões de swipe visíveis', (tester) async {
      await tester.pumpWidget(_wrap(
        TransactionTile(transaction: _tx),
      ));
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });
  });

  group('TransactionTile com callbacks', () {
    testWidgets('renderiza o tile com título da transação', (tester) async {
      await tester.pumpWidget(_wrap(
        TransactionTile(
          transaction: _tx,
          onEdit: () {},
          onDelete: () {},
        ),
      ));
      expect(find.text('Mercado'), findsOneWidget);
    });

    testWidgets('swipe para a esquerda revela ícones de editar e excluir',
        (tester) async {
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () {},
            onDelete: () {},
          ),
        ),
      ));

      // Swipe completo para a esquerda (mais que 72px de threshold)
      await tester.drag(find.text('Mercado'), const Offset(-150, 0));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('toque no botão editar dispara onEdit callback', (tester) async {
      bool editCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () => editCalled = true,
            onDelete: () {},
          ),
        ),
      ));

      await tester.drag(find.text('Mercado'), const Offset(-150, 0));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pump();

      expect(editCalled, isTrue);
    });

    testWidgets('toque no botão excluir dispara onDelete callback',
        (tester) async {
      bool deleteCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () {},
            onDelete: () => deleteCalled = true,
          ),
        ),
      ));

      await tester.drag(find.text('Mercado'), const Offset(-150, 0));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(deleteCalled, isTrue);
    });
  });
}
```

- [ ] **Step 2: Rodar os testes para confirmar que falham**

```
flutter test test/core/widgets/transaction_tile_test.dart
```

Esperado: falham — `TransactionTile` não tem parâmetros `onEdit`/`onDelete` e não é `StatefulWidget`.

- [ ] **Step 3: Reescrever transaction_tile.dart**

Substitua o conteúdo completo de `lib/core/widgets/transaction_tile.dart`:

```dart
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'app_card.dart';
import '../../features/transactions/models/transaction_model.dart';
import '../utils/currency_formatter.dart';
import '../constants/app_categories.dart';

class TransactionTile extends StatefulWidget {
  final TransactionModel transaction;
  final bool isCompact;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool peek;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.isCompact = false,
    this.onEdit,
    this.onDelete,
    this.peek = false,
  });

  @override
  State<TransactionTile> createState() => _TransactionTileState();
}

class _TransactionTileState extends State<TransactionTile>
    with SingleTickerProviderStateMixin {
  static const double _buttonWidth = 72.0;
  static const double _maxOffset = -144.0;
  static const double _snapThreshold = -72.0;

  late final AnimationController _animController;
  Animation<double>? _currentAnim;
  double _offsetX = 0.0;

  bool get _swipeEnabled => widget.onEdit != null || widget.onDelete != null;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addListener(() {
        if (_currentAnim != null) {
          setState(() => _offsetX = _currentAnim!.value);
        }
      });

    if (widget.peek) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runPeek());
    }
  }

  @override
  void didUpdateWidget(TransactionTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // peek pode mudar de false → true quando SharedPreferences carrega async
    if (widget.peek && !oldWidget.peek) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runPeek());
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _animateTo(
    double target, {
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeOut,
  }) {
    _animController.stop();
    _animController.duration = duration;
    _currentAnim = Tween<double>(begin: _offsetX, end: target).animate(
      CurvedAnimation(
        parent: _animController,
        curve: curve,
      ),
    );
    _animController.forward(from: 0);
  }

  Future<void> _runPeek() async {
    if (!mounted) return;
    // desliza -50px em 400ms, aguarda 600ms e volta em 300ms
    _animateTo(-50.0,
        duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
    await Future.delayed(const Duration(milliseconds: 1000)); // 400ms anim + 600ms hold
    if (!mounted) return;
    _animateTo(0.0,
        duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_swipeEnabled) return;
    setState(() {
      _offsetX = (_offsetX + details.delta.dx).clamp(_maxOffset, 0.0);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_swipeEnabled) return;
    if (_offsetX < _snapThreshold) {
      _animateTo(_maxOffset);
    } else {
      _close();
    }
  }

  void _close() => _animateTo(0.0, curve: Curves.easeIn);

  @override
  Widget build(BuildContext context) {
    if (!_swipeEnabled) {
      return _buildTileContent(context);
    }

    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onTap: _offsetX != 0 ? _close : null,
      child: Stack(
        children: [
          // Botões fixos atrás
          Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.onEdit != null)
                  _SwipeActionButton(
                    color: const Color(0xFF448AFF),
                    icon: Icons.edit_outlined,
                    label: 'Editar',
                    onTap: () {
                      _close();
                      widget.onEdit!();
                    },
                  ),
                if (widget.onDelete != null)
                  _SwipeActionButton(
                    color: AppColors.negative,
                    icon: Icons.delete_outline,
                    label: 'Excluir',
                    onTap: () {
                      _close();
                      widget.onDelete!();
                    },
                  ),
              ],
            ),
          ),
          // Tile deslizante
          Transform.translate(
            offset: Offset(_offsetX, 0),
            child: _buildTileContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTileContent(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isIncome = widget.transaction.type == TransactionType.income;
    final color = isIncome ? AppColors.positive : AppColors.negative;

    if (widget.isCompact) {
      return AppCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        color: theme.colorScheme.surface,
        child: Row(
          children: [
            Icon(
              AppCategories.allCategories[widget.transaction.category] ??
                  Icons.category,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.transaction.titulo.isNotEmpty
                    ? widget.transaction.titulo
                    : widget.transaction.category,
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            ),
            Text(
              "${isIncome ? '+' : '-'} ${CurrencyFormatter.format(widget.transaction.value)}",
              style: TextStyle(color: color),
            ),
          ],
        ),
      );
    }

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      color: theme.colorScheme.surface,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              AppCategories.allCategories[widget.transaction.category] ??
                  Icons.category,
              color: isDark ? Colors.orangeAccent : Colors.deepOrange,
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.transaction.titulo.isNotEmpty
                      ? widget.transaction.titulo
                      : widget.transaction.category,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.transaction.category,
                    style: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            "${isIncome ? '+' : '-'} ${CurrencyFormatter.format(widget.transaction.value)}",
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _SwipeActionButton extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SwipeActionButton({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        color: color,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Rodar os testes para confirmar que passam**

```
flutter test test/core/widgets/transaction_tile_test.dart
```

Esperado: `All tests passed!`

- [ ] **Step 5: Rodar todos os testes**

```
flutter test
```

Esperado: todos passam, sem regressões.

- [ ] **Step 6: Commit**

```
git add lib/core/widgets/transaction_tile.dart test/core/widgets/transaction_tile_test.dart
git commit -m "feat: convert TransactionTile to StatefulWidget with swipe-to-reveal"
```

---

### Task 3: AddTransactionPage — modo edição + grid 4 colunas

**Files:**
- Modify: `lib/features/transactions/pages/add_transaction_page.dart`

> Nota: testes de widget para esta página requerem inicialização do Firebase (repositório instanciado internamente). Cobrimos a lógica de pré-preenchimento via análise da spec e verificação manual na Task 5.

- [ ] **Step 1: Substituir o conteúdo completo de add_transaction_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../../core/constants/app_categories.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';

class AddTransactionPage extends StatefulWidget {
  final TransactionModel? transaction;

  const AddTransactionPage({super.key, this.transaction});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = TransactionRepository();

  bool get _isEditing => widget.transaction != null;

  late TransactionType _type;
  late final TextEditingController _valueController;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late TextEditingController _dateController;
  late DateTime _selectedDate;
  late String _selectedCategory;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final tx = widget.transaction!;
      _type = tx.type;
      _valueController = TextEditingController(
        text: tx.value.toStringAsFixed(2).replaceAll('.', ','),
      );
      _titleController = TextEditingController(text: tx.titulo);
      _descriptionController = TextEditingController(text: tx.description);
      _selectedDate = tx.date;
      _dateController = TextEditingController(
        text: '${tx.date.day}/${tx.date.month}/${tx.date.year}',
      );
      _selectedCategory = tx.category;
    } else {
      _type = TransactionType.expense;
      _valueController = TextEditingController(text: '0,00');
      _titleController = TextEditingController();
      _descriptionController = TextEditingController();
      _selectedDate = DateTime.now();
      _dateController = TextEditingController(
        text: '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
      );
      _selectedCategory = AppCategories.expenseCategories.keys.first;
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final cleanValue = _valueController.text
          .replaceAll('.', '')
          .replaceAll(',', '.');
      final value = double.tryParse(cleanValue) ?? 0.0;
      if (value <= 0) return;

      final transaction = TransactionModel(
        id: _isEditing ? widget.transaction!.id : '',
        titulo: _titleController.text.trim(),
        value: value,
        date: _selectedDate,
        category: _selectedCategory,
        description: _descriptionController.text,
        type: _type,
      );

      if (_isEditing) {
        await _repository.updateTransaction(widget.transaction!.id, transaction);
      } else {
        await _repository.addTransaction(transaction);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final categories = _type == TransactionType.income
        ? AppCategories.incomeCategories
        : AppCategories.expenseCategories;
    final themeColor =
        _type == TransactionType.income ? AppColors.positive : AppColors.negative;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: const Center(child: AppBackButton()),
        title: Text(
          _isEditing ? 'Editar Transação' : 'Nova Transação',
          style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// TOGGLE TIPO
              IgnorePointer(
                ignoring: _isEditing,
                child: Opacity(
                  opacity: _isEditing ? 0.45 : 1.0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _typeToggleButton(
                            context,
                            label: 'Despesa',
                            icon: Icons.trending_down,
                            isSelected: _type == TransactionType.expense,
                            activeColor: AppColors.negative,
                            onTap: () => setState(() {
                              _type = TransactionType.expense;
                              _selectedCategory =
                                  AppCategories.expenseCategories.keys.first;
                            }),
                          ),
                        ),
                        Expanded(
                          child: _typeToggleButton(
                            context,
                            label: 'Receita',
                            icon: Icons.paid,
                            isSelected: _type == TransactionType.income,
                            activeColor: AppColors.positive,
                            onTap: () => setState(() {
                              _type = TransactionType.income;
                              _selectedCategory =
                                  AppCategories.incomeCategories.keys.first;
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              /// VALOR
              Text(
                'VALOR',
                style: TextStyle(
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textSecondaryLight,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'R\$',
                    style: TextStyle(
                      color: themeColor,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      controller: _valueController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        CurrencyInputFormatter(),
                      ],
                      style: TextStyle(
                        color: themeColor.withValues(alpha: 0.8),
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        errorStyle: TextStyle(fontSize: 12),
                      ),
                      validator: (val) {
                        final parsed = double.tryParse(
                            (val ?? '').replaceAll('.', '').replaceAll(',', '.'));
                        if (parsed == null || parsed <= 0) {
                          return 'Informe um valor maior que zero';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
              Divider(color: isDark ? Colors.white10 : Colors.black12),
              const SizedBox(height: 20),

              /// TÍTULO
              AppInputField(
                controller: _titleController,
                hintText: 'Ex: Aluguel, Mercado, Salário...',
                label: 'TÍTULO',
                prefixIcon: Icons.title,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'O título é obrigatório';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              /// DATA
              AppInputField(
                controller: _dateController,
                hintText: '',
                label: 'DATA',
                readOnly: true,
                prefixIcon: Icons.calendar_today_outlined,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      _selectedDate = picked;
                      _dateController.text =
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';
                    });
                  }
                },
              ),

              const SizedBox(height: 30),

              /// CATEGORIA — grid 4 colunas
              _fieldLabel(context, 'CATEGORIA'),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.85,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final categoryName = categories.keys.elementAt(index);
                  final icon = categories[categoryName]!;
                  final isSelected = _selectedCategory == categoryName;

                  return InkWell(
                    onTap: () => setState(() => _selectedCategory = categoryName),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardInput : AppColors.cardLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? themeColor
                              : (isDark ? Colors.white12 : Colors.black12),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon,
                              color: isSelected
                                  ? themeColor
                                  : (isDark ? Colors.white54 : Colors.black54),
                              size: 22),
                          const SizedBox(height: 4),
                          Text(
                            categoryName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isSelected
                                  ? themeColor
                                  : (isDark ? Colors.white54 : Colors.black54),
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              /// DESCRIÇÃO
              AppInputField(
                controller: _descriptionController,
                hintText: 'Adicione uma nota sobre esta transação...',
                label: 'DESCRIÇÃO (OPCIONAL)',
                prefixIcon: Icons.notes,
                maxLines: 3,
              ),

              const SizedBox(height: 40),

              /// SALVAR
              AppButton(
                label: _isSaving
                    ? 'Salvando...'
                    : (_isEditing ? 'Salvar Alterações' : 'Salvar Transação'),
                icon: Icons.check,
                onPressed: _isSaving ? null : _save,
                backgroundColor: themeColor,
                textColor: Colors.black,
              ),

              const SizedBox(height: 20),
              Text(
                'Preencha o título, valor e categoria para continuar',
                style: TextStyle(
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textSecondaryLight,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(BuildContext context, String label) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: TextStyle(
          color: isDark
              ? AppColors.textTertiaryDark
              : AppColors.textSecondaryLight,
          letterSpacing: 1.2,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _typeToggleButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: isSelected
                    ? Colors.black
                    : (isDark ? Colors.white38 : Colors.black38),
                size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Colors.black
                    : (isDark ? Colors.white38 : Colors.black38),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Formatador de Moeda (Real Brasileiro)
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.selection.baseOffset == 0) return newValue;
    double value = double.parse(newValue.text);
    final formatter = NumberFormat.currency(locale: 'pt_BR', symbol: '');
    String newText = formatter.format(value / 100);
    return newValue.copyWith(
      text: newText.trim(),
      selection: TextSelection.collapsed(offset: newText.trim().length),
    );
  }
}
```

- [ ] **Step 2: Rodar todos os testes**

```
flutter test
```

Esperado: todos passam — nenhum teste existente regride.

- [ ] **Step 3: Commit**

```
git add lib/features/transactions/pages/add_transaction_page.dart
git commit -m "feat: add edit mode to AddTransactionPage with 4-column category grid"
```

---

### Task 4: TransactionsPage — peek animation + callbacks + confirmação de exclusão

**Files:**
- Modify: `lib/features/transactions/pages/transactions_page.dart`

- [ ] **Step 1: Substituir o conteúdo completo de transactions_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/constants/app_categories.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import 'add_transaction_page.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _repository = TransactionRepository();

  bool _isSearching = false;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  String? _selectedMonth;
  final Set<String> _activeFilters = {};

  bool _swipeHintShown = true;

  static const _hintKey = 'extratos_swipe_hint_shown';

  final List<String> _filterOptions = [
    'Todos',
    'Receitas',
    'Despesas',
    ...AppCategories.incomeCategories.keys,
    ...AppCategories.expenseCategories.keys,
  ];

  @override
  void initState() {
    super.initState();
    _loadSwipeHint();
  }

  Future<void> _loadSwipeHint() async {
    final prefs = await SharedPreferences.getInstance();
    final shown = prefs.getBool(_hintKey) ?? false;
    if (!shown) {
      setState(() => _swipeHintShown = false);
      await prefs.setBool(_hintKey, true);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _extractMonths(List<TransactionModel> transactions) {
    final months = transactions
        .map((t) =>
            '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}')
        .toSet()
        .toList();
    months.sort((a, b) => b.compareTo(a));
    return months;
  }

  String _monthLabel(String ym) {
    const names = [
      'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
      'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
    ];
    final parts = ym.split('-');
    return '${names[int.parse(parts[1]) - 1]} ${parts[0]}';
  }

  List<TransactionModel> _applyFilters(
      List<TransactionModel> all, String effectiveMonth) {
    var filtered = all
        .where((t) =>
            '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}' ==
            effectiveMonth)
        .toList();

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((t) => t.titulo.toLowerCase().contains(_searchQuery))
          .toList();
    }

    if (_activeFilters.isNotEmpty) {
      final hasReceitas = _activeFilters.contains('Receitas');
      final hasDespesas = _activeFilters.contains('Despesas');
      final categoryFilters = _activeFilters.difference({'Receitas', 'Despesas'});
      filtered = filtered.where((t) {
        if (hasReceitas && t.type != TransactionType.income) return false;
        if (hasDespesas && t.type != TransactionType.expense) return false;
        if (categoryFilters.isNotEmpty && !categoryFilters.contains(t.category)) {
          return false;
        }
        return true;
      }).toList();
    }

    return filtered;
  }

  void _onFilterTap(String filter) {
    setState(() {
      if (filter == 'Todos') {
        _activeFilters.clear();
      } else if (filter == 'Receitas' || filter == 'Despesas') {
        final already = _activeFilters.contains(filter);
        _activeFilters.clear();
        if (!already) _activeFilters.add(filter);
      } else {
        _activeFilters.remove('Receitas');
        _activeFilters.remove('Despesas');
        if (_activeFilters.contains(filter)) {
          _activeFilters.remove(filter);
        } else {
          _activeFilters.add(filter);
        }
      }
    });
  }

  Future<void> _confirmDelete(
      BuildContext context, TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir transação'),
        content:
            const Text('Tem certeza? Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.negative,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _repository.deleteTransaction(tx.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Buscar por título...',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                  border: InputBorder.none,
                ),
                onChanged: (value) =>
                    setState(() => _searchQuery = value.toLowerCase()),
              )
            : Text(
                'Extratos',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
        actions: [
          if (_isSearching)
            IconButton(
              icon: Icon(Icons.close,
                  color: isDark ? Colors.white70 : Colors.black54),
              onPressed: () => setState(() {
                _isSearching = false;
                _searchQuery = '';
                _searchController.clear();
              }),
            )
          else
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.search,
                    color: isDark ? Colors.white70 : Colors.black54, size: 20),
              ),
              onPressed: () => setState(() => _isSearching = true),
            ),
          const SizedBox(width: 10),
        ],
      ),
      body: StreamBuilder<List<TransactionModel>>(
        stream: _repository.getCombinedTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }

          final allTransactions = snapshot.data ?? [];
          final months = _extractMonths(allTransactions);
          final effectiveMonth =
              (_selectedMonth != null && months.contains(_selectedMonth))
                  ? _selectedMonth!
                  : (months.isNotEmpty ? months.first : '');

          final filtered = effectiveMonth.isEmpty
              ? <TransactionModel>[]
              : _applyFilters(allTransactions, effectiveMonth);

          double totalIncome = 0;
          double totalExpense = 0;
          for (var t in filtered) {
            if (t.type == TransactionType.income) {
              totalIncome += t.value;
            } else {
              totalExpense += t.value;
            }
          }

          return Column(
            children: [
              _monthSelector(context, months, effectiveMonth, isDark),
              _filterPills(context, isDark),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: _summaryCard(context, 'Entradas',
                                  totalIncome, AppColors.positive,
                                  Icons.trending_up),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _summaryCard(context, 'Saídas',
                                  totalExpense, AppColors.negative,
                                  Icons.trending_down),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ..._buildGroupedList(context, filtered),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _monthSelector(BuildContext context, List<String> months,
      String effectiveMonth, bool isDark) {
    if (months.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: months.length,
        itemBuilder: (context, index) {
          final ym = months[index];
          final isSelected = ym == effectiveMonth;
          return GestureDetector(
            onTap: () => setState(() => _selectedMonth = ym),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? AppColors.cardDark : AppColors.surfaceLight),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _monthLabel(ym),
                style: TextStyle(
                  color: isSelected
                      ? Colors.black
                      : (isDark ? Colors.white60 : Colors.black54),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _filterPills(BuildContext context, bool isDark) {
    return Container(
      height: 60,
      margin: const EdgeInsets.only(top: 15),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filterOptions.length,
        itemBuilder: (context, index) {
          final filter = _filterOptions[index];
          final isSelected = filter == 'Todos'
              ? _activeFilters.isEmpty
              : _activeFilters.contains(filter);
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) => _onFilterTap(filter),
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              backgroundColor:
                  isDark ? AppColors.cardDark : AppColors.surfaceLight,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? Colors.white60 : Colors.black54),
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : Colors.transparent),
            ),
          );
        },
      ),
    );
  }

  Widget _summaryCard(BuildContext context, String label, double value,
      Color color, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      color: color.withValues(alpha: 0.05),
      border: Border.all(color: color.withValues(alpha: 0.1)),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 5),
              Text(label,
                  style: TextStyle(
                      color: color.withValues(alpha: 0.7), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.format(value),
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedList(
      BuildContext context, List<TransactionModel> transactions) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (transactions.isEmpty) {
      return [
        SliverFillRemaining(
          child: Center(
            child: Text(
              'Nenhuma transação',
              style: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38),
            ),
          ),
        ),
      ];
    }

    final groups = <String, List<TransactionModel>>{};
    for (var tx in transactions) {
      final dateStr =
          '${tx.date.day.toString().padLeft(2, '0')} DE ${_getMonthName(tx.date.month)}';
      groups.putIfAbsent(dateStr, () => []).add(tx);
    }

    bool isFirst = true;
    final slivers = <Widget>[];
    groups.forEach((date, txs) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(
              date,
              style: TextStyle(
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textSecondaryLight,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      );

      final List<Widget> tiles = [];
      for (var i = 0; i < txs.length; i++) {
        final tx = txs[i];
        final shouldPeek = isFirst && i == 0 && !_swipeHintShown;
        tiles.add(TransactionTile(
          key: ValueKey(tx.id),
          transaction: tx,
          peek: shouldPeek,
          onEdit: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTransactionPage(transaction: tx),
            ),
          ),
          onDelete: () => _confirmDelete(context, tx),
        ));
        if (isFirst && i == 0) isFirst = false;
      }

      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate(tiles),
          ),
        ),
      );
    });

    return slivers;
  }

  String _getMonthName(int month) {
    const months = [
      'JAN.', 'FEV.', 'MAR.', 'ABR.', 'MAI.', 'JUN.',
      'JUL.', 'AGO.', 'SET.', 'OUT.', 'NOV.', 'DEZ.'
    ];
    return months[month - 1];
  }
}
```

- [ ] **Step 2: Rodar todos os testes**

```
flutter test
```

Esperado: todos passam.

- [ ] **Step 3: Verificar análise estática**

```
flutter analyze
```

Esperado: sem erros. Avisos de `BuildContext` em gaps assíncronos pré-existentes em `profile_page.dart` são ignorados (débito técnico conhecido).

- [ ] **Step 4: Commit**

```
git add lib/features/transactions/pages/transactions_page.dart
git commit -m "feat: add swipe orchestration, peek animation, and delete confirmation to TransactionsPage"
```

---

### Task 5: Verificação manual + atualização do CLAUDE.md

**Files:**
- Modify: `CLAUDE.md`

- [ ] **Step 1: Rodar o app no emulador ou dispositivo**

```
flutter run
```

- [ ] **Step 2: Verificar fluxo de edição**

Checklist de verificação manual:

1. **Peek animation (first-time):**
   - Limpar SharedPreferences (desinstalar/reinstalar o app ou usar emulador limpo)
   - Abrir Extratos — o primeiro tile deve deslizar -50px e voltar
   - Fechar e reabrir — a animação NÃO deve repetir

2. **Swipe para revelar botões:**
   - Deslizar qualquer tile para a esquerda < 72px → tile volta à posição original
   - Deslizar tile > 72px → snapa para mostrar ambos os botões (Editar + Excluir)
   - Tocar fora dos botões com tile aberto → fecha o tile

3. **Editar transação:**
   - Tocar em "Editar" → abre AddTransactionPage com "Editar Transação" no AppBar
   - Todos os campos pré-preenchidos (valor, título, descrição, data, categoria)
   - Toggle de tipo desabilitado (esmaecido, sem resposta ao toque)
   - Botão mostra "Salvar Alterações"
   - Salvar → tile atualizado no Extratos (stream do Firestore)

4. **Excluir transação:**
   - Tocar em "Excluir" → AlertDialog "Excluir transação" com botões Cancelar e Excluir
   - Cancelar → dialog fecha, tile permanece
   - Excluir → tile desaparece via stream

5. **Dashboard não afetado:**
   - Abrir Dashboard → `RecentTransactionsSection` não mostra swipe nos tiles

6. **Grid de categorias:**
   - Em Nova Transação e Editar Transação → grid com 4 colunas

- [ ] **Step 3: Atualizar CLAUDE.md**

Atualize as seguintes seções:

**Estrutura de Pastas** — adicionar após `add_transaction_page.dart`:
```
│   │   └── transactions_page.dart        # Swipe-to-edit/delete com peek animation (SharedPreferences)
```

**Arquitetura** — adicionar:
- `AddTransactionPage` aceita `TransactionModel?` opcional. Se preenchido, entra em modo edição (campos pré-carregados, toggle de tipo bloqueado, chama `updateTransaction`).
- `TransactionTile` é `StatefulWidget` com `AnimationController` para swipe. Sem callbacks → swipe desabilitado (dashboard inalterado). `peek: true` dispara hint animation automática.
- Peek animation flag `extratos_swipe_hint_shown` salva em `SharedPreferences`. Nunca repete.

**Requisitos Funcionais** — atualizar:
- RF006/RF007: de `Implementado` para `Implementado (com edição e exclusão)`

**Regras de Negócio** — atualizar:
- RN004: de `Parcial` para `Implementado` — tipo, valor, categoria, data e título validados em `add_transaction_page.dart`

**Dependências Relevantes** — adicionar linha:
```
| `shared_preferences` | Flag de peek animation (`extratos_swipe_hint_shown`) |
```

- [ ] **Step 4: Rodar todos os testes uma última vez**

```
flutter test
```

Esperado: todos passam.

- [ ] **Step 5: Commit final**

```
git add CLAUDE.md
git commit -m "docs: update CLAUDE.md to reflect edit/delete transaction feature"
```
