import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_categories.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input_field.dart';
import '../models/limite_model.dart';
import '../repositories/limites_repository.dart';

class LimitesScreen extends StatefulWidget {
  final ValueChanged<bool>? onViewModeChanged;

  const LimitesScreen({super.key, this.onViewModeChanged});

  @override
  State<LimitesScreen> createState() => LimitesScreenState();
}

class LimitesScreenState extends State<LimitesScreen> {
  final LimitesRepository _repository = LimitesRepository();
  final _formKey = GlobalKey<FormState>();
  final _valorController = TextEditingController();
  String? _categoriaSelecionada;

  String? _highlightedLimiteId;
  Timer? _highlightTimer;
  final _listScrollController = ScrollController();
  List<LimiteComGasto> _cachedLimites = [];

  // Estado para controle de visualização
  bool _isChartView = false;

  // Estado para controle de mês (igual ao Extratos)
  DateTime _selectedMonth = DateTime.now();
  DateTime? _accountCreationDate;
  final DateTime _today = DateTime.now();

  // Stream cacheado — recriado apenas na mudança de mês, não em cada rebuild
  late Stream<List<LimiteComGasto>> _limitesStream;

  @override
  void initState() {
    super.initState();
    _accountCreationDate = FirebaseAuth.instance.currentUser?.metadata.creationTime;
    _limitesStream = _repository.getLimitesComGasto(targetMonth: _selectedMonth);
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _listScrollController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  // Helpers para o seletor de mês
  String _monthLabel(DateTime date) {
    const names = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
    return '${names[date.month - 1]} ${date.year}';
  }

  bool get _canGoBack {
    if (_accountCreationDate == null) return false;
    final startLocal = _accountCreationDate!.toLocal();
    final current = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final start = DateTime(startLocal.year, startLocal.month, 1);
    return current.isAfter(start);
  }

  bool get _canGoForward {
    final current = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final limit = DateTime(_today.year, _today.month, 1);
    return current.isBefore(limit);
  }

  void _changeMonth(int offset) {
    if (offset < 0 && !_canGoBack) return;
    if (offset > 0 && !_canGoForward) return;
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + offset);
      _limitesStream = _repository.getLimitesComGasto(targetMonth: _selectedMonth);
    });
  }

  void abrirModalForm({LimiteModel? limite}) {
    if (limite != null) {
      final raw = limite.limitemax;
      _valorController.text = raw % 1 == 0 ? raw.toInt().toString() : raw.toString();
      _categoriaSelecionada = limite.tipo;
    } else {
      _valorController.clear();
      _categoriaSelecionada = AppCategories.expenseCategories.keys.first;
    }

    bool modalIsLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            left: 16,
            right: 16,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: SafeArea(
                top: false,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        limite == null ? 'Definir Novo Limite' : 'Editar Limite',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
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
                      const SizedBox(height: 16),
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
                      const SizedBox(height: 24),
                      AppButton(
                        label: 'Salvar Limite',
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            setModalState(() => modalIsLoading = true);
                            try {
                              final novoLimite = LimiteModel(
                                id: limite?.id ?? '',
                                limitemax: double.parse(_valorController.text.replaceFirst(',', '.')),
                                tipo: _categoriaSelecionada!,
                                periodo: '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}',
                              );
                              await _repository.saveLimite(novoLimite);
                              if (context.mounted) Navigator.pop(context);
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Erro ao salvar: $e')),
                                );
                              }
                            } finally {
                              setModalState(() => modalIsLoading = false);
                            }
                          }
                        },
                        isLoading: modalIsLoading,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Destaca um limite específico e rola a lista até ele.
  /// Útil para navegação via notificações.
  void destacarLimite(String limiteId) {
    if (!mounted) return;
    setState(() {
      _isChartView = false;
      _highlightedLimiteId = limiteId;
    });
    widget.onViewModeChanged?.call(false);

    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _highlightedLimiteId = null);
    });

    // Rola até o item destacado após o rebuild
    final index = _cachedLimites.indexWhere((l) => l.limite.id == limiteId);
    if (index >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_listScrollController.hasClients) return;
        const estimatedItemHeight = 165.0;
        final targetOffset = index * estimatedItemHeight;
        _listScrollController.animateTo(
          targetOffset.clamp(0.0, _listScrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _confirmarExclusao(LimiteModel limite) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Limite'),
        content: Text('Deseja realmente excluir o limite para ${limite.tipo}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await _repository.deleteLimite(limite.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Excluir', style: TextStyle(color: AppColors.negative)),
          ),
        ],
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
          // Seletor de Mês
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _canGoBack ? () => _changeMonth(-1) : null,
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
                  onPressed: _canGoForward ? () => _changeMonth(1) : null,
                ),
              ],
            ),
          ),

          // Switch Customizado para alternar visões
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _CustomViewToggle(
              isChartView: _isChartView,
              onChanged: (val) {
                setState(() => _isChartView = val);
                widget.onViewModeChanged?.call(val);
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<List<LimiteComGasto>>(
              stream: _limitesStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erro: ${snapshot.error}'));
                }
                final limites = snapshot.data ?? [];
                _cachedLimites = limites;

                if (limites.isEmpty) {
                  return _EmptyState(
                    onClone: () => _repository.clonarLimitesMesAnterior(_selectedMonth),
                    showCloneButton: _canGoBack,
                  );
                }

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _isChartView
                      ? _LimitsDonutChart(limites: limites)
                      : _LimitsListView(
                          limites: limites,
                          onEdit: abrirModalForm,
                          onDelete: _confirmarExclusao,
                          highlightedId: _highlightedLimiteId,
                          scrollController: _listScrollController,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget para alternar entre as visões Lista e Gráfico com animação de deslize
class _CustomViewToggle extends StatelessWidget {
  final bool isChartView;
  final ValueChanged<bool> onChanged;

  const _CustomViewToggle({
    required this.isChartView,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / 2;
          return Stack(
            children: [
              // Fundo deslizante
              AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: isChartView ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: width,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              // Botões
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onChanged(false),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: Text(
                          'LISTA',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            // Colors.black intencional: contraste máximo sobre fundo AppColors.primary (verde)
                            color: !isChartView ? Colors.black : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onChanged(true),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: Text(
                          'GRÁFICO',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            // Colors.black intencional: contraste máximo sobre fundo AppColors.primary (verde)
                            color: isChartView ? Colors.black : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Visualização em lista dos limites
class _LimitsListView extends StatelessWidget {
  final List<LimiteComGasto> limites;
  final Function({LimiteModel? limite}) onEdit;
  final Function(LimiteModel limite) onDelete;
  final String? highlightedId;
  final ScrollController? scrollController;

  const _LimitsListView({
    required this.limites,
    required this.onEdit,
    required this.onDelete,
    this.highlightedId,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: limites.length,
      itemBuilder: (context, index) {
        final item = limites[index];
        final isHighlighted = item.limite.id == highlightedId;
        final percent = (item.gastoAtual / item.limite.limitemax).clamp(0.0, 1.0);
        final isOverLimit = item.gastoAtual > item.limite.limitemax;
        final barColor = Color.lerp(AppColors.primary, AppColors.negative, percent) ?? AppColors.primary;

        return _PulseHighlightWrapper(
          isHighlighted: isHighlighted,
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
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
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                AppCategories.expenseCategories[item.limite.tipo] ?? Icons.category,
                                color: barColor,
                                size: 28,
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.limite.tipo,
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${(item.gastoAtual / item.limite.limitemax * 100).toStringAsFixed(0)}% consumido',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isOverLimit ? AppColors.negative : AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => onEdit(limite: item.limite),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.negative),
                            onPressed: () => onDelete(item.limite),
                          ),
                        ],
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
          ),
        );
      },
    );
  }
}

/// Visualização em Gráfico de Donut dos limites com efeito de preenchimento proporcional
class _LimitsDonutChart extends StatefulWidget {
  final List<LimiteComGasto> limites;

  const _LimitsDonutChart({required this.limites});

  @override
  State<_LimitsDonutChart> createState() => _LimitsDonutChartState();
}

class _LimitsDonutChartState extends State<_LimitsDonutChart> {
  int touchedIndex = -1;

  final List<Color> _chartColors = [
    Colors.cyanAccent,
    Colors.purpleAccent,
    Colors.orangeAccent,
    Colors.pinkAccent,
    Colors.blueAccent,
    Colors.tealAccent,
    Colors.amberAccent,
    Colors.indigoAccent,
    Colors.redAccent,
    Colors.lightGreenAccent,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalLimites = widget.limites.fold(0.0, (sum, item) => sum + item.limite.limitemax);

    return Column(
      children: [
        const SizedBox(height: 20),
        SizedBox(
          height: 300,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          touchedIndex = -1;
                          return;
                        }
                        // Voltando para 2 seções por categoria (Gasto e Restante)
                        touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex ~/ 2;
                      });
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 0,
                  centerSpaceRadius: 75,
                  sections: _buildUnifiedSections(),
                ),
              ),
              // Texto Central
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (touchedIndex != -1 && widget.limites[touchedIndex].gastoAtual > widget.limites[touchedIndex].limite.limitemax)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        'LIMITE ULTRAPASSADO!',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.negative,
                        ),
                      ),
                    ),
                  Text(
                    touchedIndex == -1 ? 'LIMITES TOTAIS' : widget.limites[touchedIndex].limite.tipo.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    touchedIndex == -1
                        ? CurrencyFormatter.format(totalLimites)
                        : CurrencyFormatter.format(widget.limites[touchedIndex].limite.limitemax),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (touchedIndex != -1)
                    Text(
                      'Gasto: ${CurrencyFormatter.format(widget.limites[touchedIndex].gastoAtual)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.limites[touchedIndex].gastoAtual > widget.limites[touchedIndex].limite.limitemax
                            ? AppColors.negative
                            : AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: widget.limites.length,
            itemBuilder: (context, index) {
              final item = widget.limites[index];
              final color = _chartColors[index % _chartColors.length];
              final isTouched = touchedIndex == index;
              final isOverLimit = item.gastoAtual > item.limite.limitemax;
              final consumptionPercent = (item.gastoAtual / item.limite.limitemax * 100);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    touchedIndex = isTouched ? -1 : index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isTouched ? color.withValues(alpha: 0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: isTouched ? Border.all(color: color.withValues(alpha: 0.5)) : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isOverLimit ? AppColors.negative : color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.limite.tipo,
                              style: TextStyle(
                                fontWeight: isTouched ? FontWeight.bold : FontWeight.normal,
                                color: isTouched ? (isOverLimit ? AppColors.negative : color) : theme.colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              '${consumptionPercent.toStringAsFixed(0)}% consumido',
                              style: TextStyle(
                                fontSize: 11,
                                color: isOverLimit ? AppColors.negative : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                fontWeight: isOverLimit ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(item.gastoAtual),
                        style: TextStyle(
                          fontWeight: isTouched ? FontWeight.bold : FontWeight.normal,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<PieChartSectionData> _buildUnifiedSections() {
    final List<PieChartSectionData> sections = [];
    
    for (int i = 0; i < widget.limites.length; i++) {
      final item = widget.limites[i];
      final color = _chartColors[i % _chartColors.length];
      final isTouched = i == touchedIndex;
      final radius = isTouched ? 45.0 : 35.0;

      // Cálculo de preenchimento
      final spentValue = item.gastoAtual.clamp(0.0, item.limite.limitemax);
      final remainingValue = (item.limite.limitemax - spentValue).clamp(0.0, item.limite.limitemax);
      
      // No gráfico, usamos as cores originais (não muda para vermelho)
      // para evitar problemas de mesclagem visual e garantir interação correta

      // 1. Seção de Gasto (Sólida)
      sections.add(
        PieChartSectionData(
          color: color,
          value: spentValue,
          title: isTouched ? '${(item.gastoAtual / item.limite.limitemax * 100).toStringAsFixed(0)}%' : '',
          radius: radius,
          titleStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      );

      // 2. Seção Restante (Transparente/Fundo)
      // Usamos um borderSide apenas se não for a última seção, para dar um leve respiro
      sections.add(
        PieChartSectionData(
          color: color.withValues(alpha: 0.12),
          value: remainingValue,
          title: '',
          radius: radius,
          borderSide: i < widget.limites.length - 1 
              ? const BorderSide(color: Colors.transparent, width: 2) 
              : BorderSide.none,
        ),
      );
    }
    
    return sections;
  }
}

/// Estado vazio da tela
class _EmptyState extends StatelessWidget {
  final VoidCallback onClone;
  final bool showCloneButton;

  const _EmptyState({required this.onClone, required this.showCloneButton});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Nenhum limite definido para este mês.'),
          if (showCloneButton) ...[
            const SizedBox(height: 16),
            AppButton(
              label: 'Copiar do mês anterior',
              width: 250,
              onPressed: onClone,
            ),
          ],
        ],
      ),
    );
  }
}

class _PulseHighlightWrapper extends StatefulWidget {
  final Widget child;
  final bool isHighlighted;

  const _PulseHighlightWrapper({
    required this.child,
    required this.isHighlighted,
  });

  @override
  State<_PulseHighlightWrapper> createState() => _PulseHighlightWrapperState();
}

class _PulseHighlightWrapperState extends State<_PulseHighlightWrapper> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    // Intervalo menor e offset zero para manter a sombra "perto do quadro"
    _pulseAnimation = Tween<double>(begin: 4.0, end: 12.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    if (widget.isHighlighted) {
      _pulseController.repeat(reverse: true);
      _fadeController.forward();
    }
  }

  @override
  void didUpdateWidget(_PulseHighlightWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isHighlighted && !oldWidget.isHighlighted) {
      _pulseController.repeat(reverse: true);
      _fadeController.forward();
    } else if (!widget.isHighlighted && oldWidget.isHighlighted) {
      // Sumir suavemente antes de parar o ticker do pulso
      _fadeController.reverse().then((_) {
        if (mounted && !widget.isHighlighted) {
          _pulseController.stop();
          _pulseController.reset();
        }
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseAnimation, _fadeAnimation]),
      builder: (context, child) {
        final double opacity = _fadeAnimation.value;
        
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: opacity > 0 ? [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.6 * opacity),
                blurRadius: _pulseAnimation.value,
                spreadRadius: 1,
                offset: Offset.zero, // Sombra centralizada, sem deslocamento para baixo
              ),
            ] : null,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
