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
  // ignore: unused_field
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
    await Future.delayed(
        const Duration(milliseconds: 1000)); // 400ms anim + 600ms hold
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
