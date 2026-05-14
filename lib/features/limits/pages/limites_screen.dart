import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_categories.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input_field.dart';
import '../models/limite_model.dart';
import '../repositories/limites_repository.dart';

class LimitesScreen extends StatefulWidget {
  const LimitesScreen({super.key});

  @override
  State<LimitesScreen> createState() => _LimitesScreenState();
}

class _LimitesScreenState extends State<LimitesScreen> {
  final LimitesRepository _repository = LimitesRepository();
  final _formKey = GlobalKey<FormState>();
  final _valorController = TextEditingController();
  String? _categoriaSelecionada;
  bool _isLoading = false;

  // Estado para controle de mês (igual ao Extratos)
  DateTime _selectedMonth = DateTime.now();
  DateTime? _accountCreationDate;
  final DateTime _today = DateTime.now();

  @override
  void initState() {
    super.initState();
    _accountCreationDate = FirebaseAuth.instance.currentUser?.metadata.creationTime;
  }

  @override
  void dispose() {
    _valorController.dispose();
    super.dispose();
  }

  // Helpers para o seletor de mês
  String _monthLabel(DateTime date) {
    const names = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
    return '${names[date.month - 1]} ${date.year}';
  }

  bool _canGoBack() {
    if (_accountCreationDate == null) return true;

    final current = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final start = DateTime(_accountCreationDate!.year, _accountCreationDate!.month, 1);

    return current.isAfter(start);
  }

  bool _canGoForward() {
    final current = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final limit = DateTime(_today.year, _today.month, 1);

    return current.isBefore(limit);
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + offset);
    });
  }

  void _abrirModalForm({LimiteModel? limite}) {
    if (limite != null) {
      _valorController.text = limite.limitemax.toString();
      _categoriaSelecionada = limite.tipo;
    } else {
      _valorController.clear();
      _categoriaSelecionada = AppCategories.expenseCategories.keys.first;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20,
            left: 20,
            right: 20,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  limite == null ? 'Definir Novo Limite' : 'Editar Limite',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _categoriaSelecionada,
                  decoration: InputDecoration(
                    labelText: 'CATEGORIA',
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark 
                        ? AppColors.cardInput 
                        : AppColors.surfaceLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: AppCategories.expenseCategories.keys
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Row(
                              children: [
                                Icon(AppCategories.expenseCategories[cat]),
                                const SizedBox(width: 10),
                                Text(cat),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (val) => setModalState(() => _categoriaSelecionada = val),
                ),
                const SizedBox(height: 15),
                AppInputField(
                  controller: _valorController,
                  hintText: '0.00',
                  label: 'VALOR LIMITE MÁXIMO',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.account_balance_wallet_outlined,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Informe o valor';
                    if (double.tryParse(val.replaceFirst(',', '.')) == null) return 'Valor inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 25),
                AppButton(
                  label: 'Salvar Limite',
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      setModalState(() => _isLoading = true);
                      try {
                        final novoLimite = LimiteModel(
                          id: limite?.id ?? '',
                          limitemax: double.parse(_valorController.text.replaceFirst(',', '.')),
                          tipo: _categoriaSelecionada!,
                          periodo: '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}',
                        );
                        await _repository.saveLimite(novoLimite);
                        if (mounted) {
                          if (context.mounted) Navigator.pop(context);
                        }
                      } catch (e) {
                        if (mounted) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Erro ao salvar: $e')),
                            );
                          }
                        }
                      } finally {
                        setModalState(() => _isLoading = false);
                      }
                    }
                  },
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Limites',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: Column(
        children: [
          // Seletor de Mês (estilo Extratos)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeMonth(-1),
                ),
                Text(
                  _monthLabel(_selectedMonth).toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<LimiteComGasto>>(
              stream: _repository.getLimitesComGasto(targetMonth: _selectedMonth),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erro: ${snapshot.error}'));
                }
                final limites = snapshot.data ?? [];

                if (limites.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Nenhum limite definido para este mês.'),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Copiar do mês anterior',
                          width: 250,
                          onPressed: () async {
                            await _repository.clonarLimitesMesAnterior(_selectedMonth);
                          },
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: limites.length,
                  itemBuilder: (context, index) {
                    final item = limites[index];
                    final percent = (item.gastoAtual / item.limite.limitemax).clamp(0.0, 1.0);
                    final isOverLimit = item.gastoAtual > item.limite.limitemax;

                    final barColor = Color.lerp(AppColors.primary, AppColors.negative, percent) ?? AppColors.primary;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      AppCategories.expenseCategories[item.limite.tipo] ?? Icons.category,
                                      color: barColor,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      item.limite.tipo,
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 20),
                                  onPressed: () => _abrirModalForm(limite: item.limite),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Gasto: ${CurrencyFormatter.format(item.gastoAtual)}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                Text(
                                  'Limite: ${CurrencyFormatter.format(item.limite.limitemax)}',
                                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondaryLight),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            LinearProgressIndicator(
                              value: percent,
                              backgroundColor: theme.brightness == Brightness.dark ? Colors.white10 : Colors.black12,
                              color: barColor,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            if (isOverLimit) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Você ultrapassou o limite em ${CurrencyFormatter.format(item.gastoAtual - item.limite.limitemax)}',
                                style: const TextStyle(color: AppColors.negative, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _abrirModalForm(),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}
