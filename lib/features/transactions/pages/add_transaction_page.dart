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
