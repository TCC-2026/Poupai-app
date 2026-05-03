# Filtros de Busca, Campo Título e Migração para Coleção Única — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Migrar o Firestore para uma coleção única `transacoes`, adicionar campo `titulo` obrigatório, implementar busca por título, filtros multi-seleção e seletor de mês dinâmico na tela de extratos, e validar valores inline no formulário.

**Architecture:** TransactionModel recebe `titulo`, o repositório passa a operar sobre uma única CollectionReference `transacoes` com stream simplificado. TransactionsPage mantém estado de busca, mês selecionado e set de filtros ativos, aplicando-os em cascata sobre os dados do stream.

**Tech Stack:** Flutter, Cloud Firestore, firebase_admin (Node.js — script de migração one-shot)

---

## Mapa de Arquivos

| Arquivo | Ação |
|---|---|
| `lib/features/transactions/models/transaction_model.dart` | Modificar — adicionar `titulo` |
| `lib/features/transactions/repositories/transaction_repository.dart` | Modificar — coleção única, stream simplificado |
| `lib/core/widgets/transaction_tile.dart` | Modificar — exibir `titulo` |
| `lib/features/transactions/pages/add_transaction_page.dart` | Modificar — campo título + validação inline de valor |
| `lib/features/transactions/pages/transactions_page.dart` | Modificar — mês dinâmico, busca, multi-filtro |

> Nenhum arquivo novo é necessário. A interface `ITransactionRepository` não muda de assinatura.

---

## Task 1: Adicionar campo `titulo` ao TransactionModel

**Files:**
- Modify: `lib/features/transactions/models/transaction_model.dart`

- [ ] **Step 1: Substituir o conteúdo do arquivo**

```dart
enum TransactionType { income, expense }

class TransactionModel {
  final String id;
  final String titulo;
  final double value;
  final DateTime date;
  final String category;
  final String description;
  final TransactionType type;

  TransactionModel({
    required this.id,
    required this.titulo,
    required this.value,
    required this.date,
    required this.category,
    required this.type,
    this.description = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'value': value,
      'date': date.toIso8601String(),
      'category': category,
      'description': description,
      'type': type.name,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      titulo: map['titulo'] as String? ?? '',
      value: (map['value'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      category: map['category'] as String,
      description: map['description'] ?? '',
      type: map['type'] == 'income' ? TransactionType.income : TransactionType.expense,
    );
  }
}
```

- [ ] **Step 2: Verificar que o projeto compila**

```bash
flutter analyze lib/features/transactions/models/transaction_model.dart
```

Esperado: sem erros. Outros arquivos vão quebrar (ainda não passam `titulo`) — normal, serão corrigidos nos próximos tasks.

- [ ] **Step 3: Commit**

```bash
git add lib/features/transactions/models/transaction_model.dart
git commit -m "feat: adiciona campo titulo obrigatório ao TransactionModel"
```

---

## Task 2: Simplificar TransactionRepository para coleção única

**Files:**
- Modify: `lib/features/transactions/repositories/transaction_repository.dart`

- [ ] **Step 1: Substituir o conteúdo do arquivo**

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';
import '../../../core/interfaces/i_transaction_repository.dart';

class TransactionRepository implements ITransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? '';

  CollectionReference get _transacoesRef =>
      _firestore.collection('users').doc(_userId).collection('transacoes');

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    if (_userId.isEmpty) throw Exception('Usuário não autenticado');
    await _transacoesRef.add(transaction.toMap());
  }

  @override
  Stream<List<TransactionModel>> getCombinedTransactions() {
    if (_userId.isEmpty) return Stream.value([]);
    return _transacoesRef
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromMap(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }
}
```

- [ ] **Step 2: Verificar**

```bash
flutter analyze lib/features/transactions/repositories/transaction_repository.dart
```

Esperado: sem erros neste arquivo.

- [ ] **Step 3: Commit**

```bash
git add lib/features/transactions/repositories/transaction_repository.dart
git commit -m "feat: migra repositório para coleção única transacoes"
```

---

## Task 3: Atualizar TransactionTile para exibir `titulo`

**Files:**
- Modify: `lib/core/widgets/transaction_tile.dart`

O tile normal exibe atualmente `transaction.description` (com fallback para `transaction.category`). Deve passar a exibir `transaction.titulo`. O modo compacto (usado no dashboard) exibe apenas categoria — deve também passar a usar `titulo`.

- [ ] **Step 1: Atualizar o arquivo**

```dart
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'app_card.dart';
import '../../features/transactions/models/transaction_model.dart';
import '../utils/currency_formatter.dart';
import '../constants/app_categories.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final bool isCompact;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? AppColors.positive : AppColors.negative;

    if (isCompact) {
      return AppCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        color: theme.colorScheme.surface,
        child: Row(
          children: [
            Icon(
              AppCategories.allCategories[transaction.category] ?? Icons.category,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                transaction.titulo.isNotEmpty ? transaction.titulo : transaction.category,
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            ),
            Text(
              "${isIncome ? '+' : '-'} ${CurrencyFormatter.format(transaction.value)}",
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
              AppCategories.allCategories[transaction.category] ?? Icons.category,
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
                  transaction.titulo.isNotEmpty ? transaction.titulo : transaction.category,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    transaction.category,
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
            "${isIncome ? '+' : '-'} ${CurrencyFormatter.format(transaction.value)}",
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Verificar**

```bash
flutter analyze lib/core/widgets/transaction_tile.dart
```

Esperado: sem erros.

- [ ] **Step 3: Commit**

```bash
git add lib/core/widgets/transaction_tile.dart
git commit -m "feat: exibe titulo no TransactionTile"
```

---

## Task 4: Atualizar AddTransactionPage — campo título e validação inline de valor

**Files:**
- Modify: `lib/features/transactions/pages/add_transaction_page.dart`

Mudanças:
1. Adicionar `_titleController`
2. Mover validação `value <= 0` para `validator:` do TextFormField de valor
3. Remover o SnackBar de valor inválido
4. Adicionar campo TÍTULO entre o campo de valor e o campo de data
5. Passar `titulo` ao construir `TransactionModel` em `_save()`

- [ ] **Step 1: Substituir o conteúdo do arquivo**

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
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = TransactionRepository();

  TransactionType _type = TransactionType.expense;
  final _valueController = TextEditingController(text: '0,00');
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = AppCategories.expenseCategories.keys.first;

  @override
  void dispose() {
    _valueController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      final cleanValue = _valueController.text
          .replaceAll('.', '')
          .replaceAll(',', '.');
      final value = double.parse(cleanValue);

      final transaction = TransactionModel(
        id: '',
        titulo: _titleController.text.trim(),
        value: value,
        date: _selectedDate,
        category: _selectedCategory,
        description: _descriptionController.text,
        type: _type,
      );

      await _repository.addTransaction(transaction);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e')),
        );
      }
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
          'Nova Transação',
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
              Container(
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
                controller: TextEditingController(
                    text:
                        "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}"),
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
                  if (picked != null) setState(() => _selectedDate = picked);
                },
              ),

              const SizedBox(height: 30),

              /// CATEGORIA
              _fieldLabel(context, 'CATEGORIA'),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1,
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
                              size: 28),
                          const SizedBox(height: 8),
                          Text(
                            categoryName,
                            style: TextStyle(
                              color: isSelected
                                  ? themeColor
                                  : (isDark ? Colors.white54 : Colors.black54),
                              fontSize: 10,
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
                label: 'Salvar Transação',
                icon: Icons.check,
                onPressed: _save,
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

- [ ] **Step 2: Verificar que AppInputField aceita `validator`**

```bash
grep -n "validator" lib/core/widgets/app_input_field.dart
```

Se o parâmetro `validator` não existir no widget, adicioná-lo:

```dart
// Dentro do construtor de AppInputField, adicionar o parâmetro:
final String? Function(String?)? validator;

// E no TextFormField dentro do widget:
validator: validator,
```

- [ ] **Step 3: Analisar**

```bash
flutter analyze lib/features/transactions/pages/add_transaction_page.dart
```

Esperado: sem erros.

- [ ] **Step 4: Commit**

```bash
git add lib/features/transactions/pages/add_transaction_page.dart lib/core/widgets/app_input_field.dart
git commit -m "feat: adiciona campo titulo e valida valor inline no formulário de transações"
```

---

## Task 5: Finalizar TransactionsPage — mês dinâmico, busca por título, multi-filtro

**Files:**
- Modify: `lib/features/transactions/pages/transactions_page.dart`

- [ ] **Step 1: Substituir o conteúdo do arquivo**

```dart
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/constants/app_categories.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _repository = TransactionRepository();

  // Busca
  bool _isSearching = false;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  // Mês selecionado — "YYYY-MM"
  String? _selectedMonth;

  // Filtros ativos — vazio = Todos
  Set<String> _activeFilters = {};

  final List<String> _filterOptions = [
    'Todos',
    'Receitas',
    'Despesas',
    ...AppCategories.expenseCategories.keys,
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Extrai lista de "YYYY-MM" distintos, ordenados do mais recente ao mais antigo.
  List<String> _extractMonths(List<TransactionModel> transactions) {
    final months = transactions
        .map((t) =>
            '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}')
        .toSet()
        .toList();
    months.sort((a, b) => b.compareTo(a));
    return months;
  }

  /// Converte "YYYY-MM" para label exibida, ex: "Mai 2026".
  String _monthLabel(String ym) {
    const names = [
      'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
      'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
    ];
    final parts = ym.split('-');
    final month = int.parse(parts[1]);
    final year = parts[0];
    return '${names[month - 1]} $year';
  }

  List<TransactionModel> _applyFilters(
      List<TransactionModel> all, String effectiveMonth) {
    // 1. Filtro de mês
    var filtered = all
        .where((t) =>
            '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}' ==
            effectiveMonth)
        .toList();

    // 2. Filtro de busca por título
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((t) => t.titulo.toLowerCase().contains(_searchQuery))
          .toList();
    }

    // 3. Filtro de tipo/categoria
    if (_activeFilters.isNotEmpty) {
      final hasReceitas = _activeFilters.contains('Receitas');
      final hasDespesas = _activeFilters.contains('Despesas');
      final categoryFilters =
          _activeFilters.difference({'Receitas', 'Despesas'});

      filtered = filtered.where((t) {
        if (hasReceitas && t.type != TransactionType.income) return false;
        if (hasDespesas && t.type != TransactionType.expense) return false;
        if (categoryFilters.isNotEmpty &&
            !categoryFilters.contains(t.category)) return false;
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
        _activeFilters.remove('Receitas');
        _activeFilters.remove('Despesas');
        if (!already) _activeFilters.add(filter);
      } else {
        if (_activeFilters.contains(filter)) {
          _activeFilters.remove(filter);
        } else {
          _activeFilters.add(filter);
        }
      }
    });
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

          // Mês efetivo: selecionado pelo usuário ou o mais recente disponível
          final effectiveMonth = (_selectedMonth != null &&
                  months.contains(_selectedMonth))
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
              /// SELETOR DE MÊS
              _monthSelector(context, months, effectiveMonth, isDark),

              /// FILTROS
              _filterPills(context, isDark),

              Expanded(
                child: CustomScrollView(
                  slivers: [
                    /// CARDS DE RESUMO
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

                    /// LISTA AGRUPADA POR DATA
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
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) =>
                  TransactionTile(transaction: txs[index]),
              childCount: txs.length,
            ),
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

- [ ] **Step 2: Analisar**

```bash
flutter analyze lib/features/transactions/pages/transactions_page.dart
```

Esperado: sem erros.

- [ ] **Step 3: Testar no app**

Rodar o app (`flutter run`) e verificar:
- Seletor de mês mostra apenas os meses com transações
- Trocar de mês atualiza a lista e os cards de Entradas/Saídas
- Tocar na lupa exibe campo de busca; digitar filtra por título
- Tocar em × restaura o estado sem busca
- Selecionar "Receitas" exibe só receitas; selecionar "Despesas" substitui o filtro de tipo
- Selecionar duas categorias (ex: Alimentação + Transporte) exibe transações de ambas
- "Todos" limpa todos os filtros

- [ ] **Step 4: Commit**

```bash
git add lib/features/transactions/pages/transactions_page.dart
git commit -m "feat: seletor de mês dinâmico, busca por título e filtros multi-seleção na tela de extratos"
```

---

## Task 6: Executar script de migração de dados

> Este task é executado uma única vez em ambiente de desenvolvimento. O script **não é commitado**.

**Pré-requisitos:**
- Node.js instalado
- Conta de serviço do Firebase (JSON) com permissão de leitura/escrita no Firestore

- [ ] **Step 1: Criar `migrate.js` na raiz do projeto (temporário)**

```javascript
const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json'); // ajuste o caminho

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

async function migrate() {
  const usersSnap = await db.collection('users').get();

  for (const userDoc of usersSnap.docs) {
    const uid = userDoc.id;
    console.log(`Migrando usuário: ${uid}`);

    const [receitasSnap, despesasSnap] = await Promise.all([
      db.collection('users').doc(uid).collection('receitas').get(),
      db.collection('users').doc(uid).collection('despesas').get(),
    ]);

    const batch = db.batch();
    const transacoesRef = db.collection('users').doc(uid).collection('transacoes');

    for (const doc of receitasSnap.docs) {
      const data = doc.data();
      const newRef = transacoesRef.doc();
      batch.set(newRef, {
        ...data,
        type: 'income',
        titulo: data.description || data.category || 'Sem título',
      });
    }

    for (const doc of despesasSnap.docs) {
      const data = doc.data();
      const newRef = transacoesRef.doc();
      batch.set(newRef, {
        ...data,
        type: 'expense',
        titulo: data.description || data.category || 'Sem título',
      });
    }

    await batch.commit();
    console.log(
      `  ${receitasSnap.size} receitas + ${despesasSnap.size} despesas → transacoes`
    );
  }

  console.log('Migração concluída.');
  process.exit(0);
}

migrate().catch((err) => {
  console.error(err);
  process.exit(1);
});
```

- [ ] **Step 2: Instalar dependência e executar**

```bash
npm install firebase-admin
node migrate.js
```

Esperado: log de confirmação por usuário sem erros.

- [ ] **Step 3: Verificar no Firebase Console**

Acessar Firebase Console → Firestore → `users/{uid}/transacoes` e confirmar que os documentos estão presentes com o campo `titulo`.

- [ ] **Step 4: Deletar coleções antigas (após confirmar migração)**

Adicionar ao final de `migrate.js` antes de `process.exit(0)`:

```javascript
  // Deletar documentos das coleções antigas
  const deleteBatch = db.batch();
  receitasSnap.docs.forEach(doc => deleteBatch.delete(doc.ref));
  despesasSnap.docs.forEach(doc => deleteBatch.delete(doc.ref));
  await deleteBatch.commit();
  console.log(`  Coleções antigas de ${uid} removidas.`);
```

Executar `node migrate.js` novamente (ou mover esse bloco antes do `batch.commit()` inicial para fazer em uma única passagem).

- [ ] **Step 5: Remover arquivos temporários (não commitar)**

```bash
rm migrate.js
rm serviceAccountKey.json  # nunca commitar chave de serviço
```

---

## Task 7: Atualizar CLAUDE.md

**Files:**
- Modify: `CLAUDE.md`

- [ ] **Step 1: Atualizar status dos requisitos**

Na tabela de Requisitos Funcionais, atualizar:
- RF010: `Parcial` → `Implementado`
- RF014: `Parcial` → `Implementado`

Na tabela de Regras de Negócio, atualizar:
- RN005: `**Pendente**` → `Implementado`

Na lista de Débitos Técnicos, remover o item:
- `**Seletor de mês em `transactions_page.dart`** hardcoded com lista estática`

Na seção de Estrutura de Pastas, atualizar o modelo `transaction_model.dart` para refletir o campo `titulo`.

- [ ] **Step 2: Commit**

```bash
git add CLAUDE.md
git commit -m "docs: atualiza CLAUDE.md com status de RF010, RF014, RN005 e débito técnico resolvido"
```

---

## Revisão do Plano

**Cobertura da spec:**
- ✅ Modelo `titulo` — Task 1
- ✅ Repositório coleção única — Task 2
- ✅ TransactionTile com `titulo` — Task 3
- ✅ Formulário com campo título obrigatório e validação inline — Task 4
- ✅ Mês dinâmico, busca por título, filtros multi-seleção — Task 5
- ✅ Migração de dados — Task 6
- ✅ CLAUDE.md — Task 7

**Dependências entre tasks:**
- Tasks 2–5 dependem da Task 1 (modelo atualizado)
- Tasks 3, 4, 5 são independentes entre si após a Task 1
- Task 6 pode ser executada a qualquer momento (opera direto no Firestore)
- Task 7 deve ser a última
