import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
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
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = 'Alimentação';

  final Map<String, IconData> _expenseCategories = {
    'Alimentação': Icons.fastfood,
    'Transporte': Icons.directions_car,
    'Moradia': Icons.home,
    'Saúde': Icons.medical_services,
    'Lazer': Icons.videogame_asset,
    'Educação': Icons.menu_book,
    'Assinaturas': Icons.apps,
    'Vestuário': Icons.checkroom,
    'Viagem': Icons.flight,
    'Investimentos': Icons.trending_up,
    'Outros': Icons.add,
  };

  final Map<String, IconData> _incomeCategories = {
    'Investimentos': Icons.trending_up,
    'Receita': Icons.attach_money,
    'Outros': Icons.add,
  };

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      try {
        final cleanValue = _valueController.text.replaceAll('.', '').replaceAll(',', '.');
        final value = double.parse(cleanValue);
        
        if (value <= 0) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('O valor deve ser maior que zero')),
          );
          return;
        }

        final transaction = TransactionModel(
          id: '',
          value: value,
          date: _selectedDate,
          category: _selectedCategory,
          description: _descriptionController.text,
          type: _type,
        );

        await _repository.addTransaction(transaction);
        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _type == TransactionType.income ? _incomeCategories : _expenseCategories;
    final themeColor = _type == TransactionType.income ? AppColors.positive : AppColors.negative;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.cardDark,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Nova Transação',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// TOGGLE
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _typeToggleButton(
                        label: 'Despesa',
                        icon: Icons.trending_down,
                        isSelected: _type == TransactionType.expense,
                        activeColor: AppColors.negative,
                        onTap: () => setState(() {
                          _type = TransactionType.expense;
                          _selectedCategory = 'Alimentação';
                        }),
                      ),
                    ),
                    Expanded(
                      child: _typeToggleButton(
                        label: 'Receita',
                        icon: Icons.paid,
                        isSelected: _type == TransactionType.income,
                        activeColor: AppColors.positive,
                        onTap: () => setState(() {
                          _type = TransactionType.income;
                          _selectedCategory = 'Receita';
                        }),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              /// VALOR
              const Text('VALOR', style: TextStyle(color: AppColors.textTertiary, letterSpacing: 1.2, fontSize: 12)),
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
                      style: TextStyle(
                        color: themeColor.withOpacity(0.8),
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
              const Divider(color: Colors.white10),
              const SizedBox(height: 20),

              /// DATA
              _fieldLabel('DATA'),
              const SizedBox(height: 10),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardInput,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, color: AppColors.textSecondary, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      const Spacer(),
                      const Icon(Icons.calendar_today, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              /// CATEGORIA
              _fieldLabel('CATEGORIA'),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisDelegate(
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
                        color: AppColors.cardInput,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? themeColor : Colors.white12,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, color: isSelected ? themeColor : Colors.white54, size: 28),
                          const SizedBox(height: 8),
                          Text(
                            categoryName,
                            style: TextStyle(
                              color: isSelected ? themeColor : Colors.white54,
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
              _fieldLabel('DESCRIÇÃO (OPCIONAL)'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.cardInput,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    icon: Icon(Icons.notes, color: AppColors.textSecondary),
                    hintText: 'Adicione uma nota sobre esta transação...',
                    hintStyle: TextStyle(color: AppColors.textTertiary, fontSize: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              /// BOTAO SALVAR
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.check, color: Colors.black),
                      SizedBox(width: 10),
                      Text(
                        'Salvar Transação',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              const Text(
                'Preencha o valor e a categoria para continuar',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: const TextStyle(color: AppColors.textTertiary, letterSpacing: 1.2, fontSize: 12),
      ),
    );
  }

  Widget _typeToggleButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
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
            Icon(icon, color: isSelected ? Colors.black : Colors.white38, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.white38,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
