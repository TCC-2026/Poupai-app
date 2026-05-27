import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../../features/transactions/models/transaction_model.dart';
import '../utils/currency_formatter.dart';
import '../constants/app_categories.dart';

class TransactionTile extends StatefulWidget {
  final TransactionModel transaction;
  final bool isCompact;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final bool peek;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.isCompact = false,
    this.onEdit,
    this.onDelete,
    this.onTap,
    this.peek = false,
  });

  @override
  State<TransactionTile> createState() => _TransactionTileState();
}

class _TransactionTileState extends State<TransactionTile>
    with SingleTickerProviderStateMixin {
  static const double _maxOffset = 120.0;
  static const double _snapThreshold = 70.0;

  late final AnimationController _animController;
  Animation<double>? _currentAnim;
  double _offsetX = 0.0;

  bool get _swipeEnabled => widget.onEdit != null || widget.onDelete != null || widget.onTap != null;
  bool get _editEnabled => widget.onEdit != null;
  bool get _deleteEnabled => widget.onDelete != null;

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

    if (widget.peek && _swipeEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runPeek());
    }
  }

  @override
  void didUpdateWidget(TransactionTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.peek && !oldWidget.peek && _swipeEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runPeek());
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  TickerFuture _animateTo(
    double target, {
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeOut,
  }) {
    _animController.stop();
    _animController.duration = duration;
    _currentAnim = Tween<double>(begin: _offsetX, end: target).animate(
      CurvedAnimation(parent: _animController, curve: curve),
    );
    return _animController.forward(from: 0);
  }

  Future<void> _runPeek() async {
    if (!mounted) return;
    await _animateTo(-16.0,
        duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
    if (!mounted) return;
    await _animateTo(16.0,
        duration: const Duration(milliseconds: 260), curve: Curves.easeInOut);
    if (!mounted) return;
    await _animateTo(0.0,
        duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_swipeEnabled) return;
    final minBound = _editEnabled ? -_maxOffset : 0.0;
    final maxBound = _deleteEnabled ? _maxOffset : 0.0;
    setState(() {
      _offsetX = (_offsetX + details.delta.dx).clamp(minBound, maxBound);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_swipeEnabled) return;

    if (_offsetX < -_snapThreshold && _editEnabled) {
      _close();
      widget.onEdit!();
    } else if (_offsetX > _snapThreshold && _deleteEnabled) {
      _close();
      widget.onDelete!();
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
      onTap: _offsetX.abs() > 0.5 ? _close : widget.onTap,
      child: Stack(
        children: [
          Positioned.fill(
            child: _buildActionBackground(),
          ),
          Transform.translate(
            offset: Offset(_offsetX, 0),
            child: _buildTileContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBackground() {
    if (_offsetX < 0 && _editEnabled) {
      return Container(
        color: AppColors.actionEdit,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit_outlined, color: Colors.white, size: 22),
            SizedBox(height: 4),
            Text(
              'Editar',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    if (_offsetX > 0 && _deleteEnabled) {
      return Container(
        color: AppColors.negative,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline, color: Colors.white, size: 22),
            SizedBox(height: 4),
            Text(
              'Excluir',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildTileContent(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isIncome = widget.transaction.type == TransactionType.income;
    final color = isIncome ? AppColors.positive : AppColors.negative;
    final dividerColor = isDark ? Colors.white10 : Colors.black12;

    if (widget.isCompact) {
      return ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      AppCategories.allCategories[widget.transaction.category] ??
                          Icons.category,
                      color: color,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.transaction.title.isNotEmpty
                          ? widget.transaction.title
                          : widget.transaction.category,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Text(
                    "${isIncome ? '+' : '-'} ${CurrencyFormatter.format(widget.transaction.value)}",
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
            Divider(height: 1, thickness: 0.5, color: dividerColor),
          ],
        ),
      );
    }

    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppCategories.allCategories[widget.transaction.category] ??
                        Icons.category,
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.transaction.title.isNotEmpty
                            ? widget.transaction.title
                            : widget.transaction.category,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.transaction.category,
                        style: TextStyle(
                          color: isDark ? Colors.white38 : Colors.black38,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "${isIncome ? '+' : '-'} ${CurrencyFormatter.format(widget.transaction.value)}",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          Divider(height: 1, thickness: 0.5, color: dividerColor),
        ],
      ),
    );
  }
}
