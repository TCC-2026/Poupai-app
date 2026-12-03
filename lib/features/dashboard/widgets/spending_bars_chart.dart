import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../utils/spending_period_utils.dart';

/// Barras em pílula do card de gastos, com balão de valor ao tocar/segurar.
///
/// Recebe o [textStyle] base por parâmetro (o card passa `GoogleFonts.inter()`)
/// para não depender de `google_fonts` e poder ser testado.
class SpendingBarsChart extends StatefulWidget {
  const SpendingBarsChart({
    super.key,
    required this.bars,
    required this.textStyle,
    required this.labelColor,
    required this.gridColor,
  });

  final List<SpendingBar> bars;

  /// Estilo base de todos os textos.
  final TextStyle textStyle;

  /// Cor dos rótulos do eixo e do contorno tracejado dos placeholders.
  final Color labelColor;

  /// Cor da linha guia no topo da área das barras.
  final Color gridColor;

  @override
  State<SpendingBarsChart> createState() => _SpendingBarsChartState();
}

class _SpendingBarsChartState extends State<SpendingBarsChart> {
  static const double _areaHeight = 160;
  static const double _maxBarHeight = 120;
  static const double _minBarHeight = 6;
  static const double _labelGap = 8;
  static const double _bubbleWidth = 172;
  static const double _bubbleGap = 6;

  int? _selected;

  @override
  void didUpdateWidget(covariant SpendingBarsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bars, widget.bars)) _selected = null;
  }

  double get _axisTop {
    final maxVal = widget.bars.fold<double>(
      0,
      (m, b) => b.total > m ? b.total : m,
    );
    return maxVal <= 0 ? 200.0 : maxVal * 1.3;
  }

  double _barHeight(SpendingBar bar) {
    if (bar.total <= 0) return 0;
    final fraction = (bar.total / _axisTop).clamp(0.0, 1.0);
    return (_maxBarHeight * fraction).clamp(_minBarHeight, _maxBarHeight);
  }

  int? _indexAt(double dx, double width) {
    final n = widget.bars.length;
    if (n == 0 || width <= 0) return null;
    return (dx / (width / n)).floor().clamp(0, n - 1);
  }

  void _onTap(Offset local, double width) {
    final i = _indexAt(local.dx, width);
    if (i == null || widget.bars[i].isPlaceholder) return;
    setState(() => _selected = _selected == i ? null : i);
  }

  void _onPress(Offset local, double width) {
    final i = _indexAt(local.dx, width);
    if (i == null || widget.bars[i].isPlaceholder || i == _selected) return;
    setState(() => _selected = i);
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = widget.textStyle.copyWith(
      color: widget.labelColor,
      fontSize: 11,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TapRegion(
            onTapOutside: (_) {
              if (_selected != null) setState(() => _selected = null);
            },
            child: SizedBox(
              height: _areaHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => _onTap(d.localPosition, width),
                    onLongPressStart: (d) => _onPress(d.localPosition, width),
                    onLongPressMoveUpdate: (d) =>
                        _onPress(d.localPosition, width),
                    child: Column(
                      children: [
                        Expanded(child: _buildBarsArea(width)),
                        const SizedBox(height: _labelGap),
                        Row(
                          children: widget.bars
                              .map(
                                (b) => Expanded(
                                  child: Text(
                                    b.label,
                                    textAlign: TextAlign.center,
                                    style: labelStyle,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('R\$ ${_axisTop.toInt()}', style: labelStyle),
      ],
    );
  }

  Widget _buildBarsArea(double width) {
    final selected = _selected;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(height: 1, color: widget.gridColor),
        ),
        Positioned.fill(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: widget.bars
                .map(
                  (b) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: b.isPlaceholder
                          ? _buildPlaceholder()
                          : _buildBar(b),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        if (selected != null && selected < widget.bars.length)
          _buildBubble(selected, width),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.labelColor.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildBar(SpendingBar bar) {
    final height = _barHeight(bar);
    if (height == 0) return const SizedBox.shrink();
    final outside = (bar.total - bar.inPeriod).clamp(0.0, bar.total);
    final fadedHeight = height * (outside / bar.total);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            if (fadedHeight > 0)
              Container(
                height: fadedHeight,
                color: AppColors.primary.withValues(alpha: 0.35),
              ),
            Expanded(child: Container(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(int index, double width) {
    final bar = widget.bars[index];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? AppColors.surfaceDark
        : AppColors.textPrimaryLight;
    final bubbleWidth = _bubbleWidth > width ? width : _bubbleWidth;
    final slot = width / widget.bars.length;
    final centered = slot * index + slot / 2 - bubbleWidth / 2;
    final left = centered.clamp(0.0, width - bubbleWidth);
    final base = widget.textStyle.copyWith(color: AppColors.textPrimaryDark);

    return Positioned(
      left: left,
      bottom: _barHeight(bar) + _bubbleGap,
      width: bubbleWidth,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bar.detailTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: base.copyWith(
                  fontSize: 11,
                  color: AppColors.textSecondaryDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                CurrencyFormatter.format(bar.total),
                style: base.copyWith(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              if (bar.partialNote != null) ...[
                const SizedBox(height: 2),
                Text(
                  bar.partialNote!,
                  style: base.copyWith(
                    fontSize: 11,
                    color: AppColors.textSecondaryDark,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
