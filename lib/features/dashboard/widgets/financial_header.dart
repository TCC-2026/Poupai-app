import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_card.dart';

class FinancialHeader extends StatefulWidget {
  final String userName;
  final double receitas;
  final double despesas;
  final double saldoTotal;

  const FinancialHeader({
    super.key,
    required this.userName,
    required this.receitas,
    required this.despesas,
    required this.saldoTotal,
  });

  @override
  State<FinancialHeader> createState() => _FinancialHeaderState();
}

class _FinancialHeaderState extends State<FinancialHeader> {
  bool _isVisible = true;

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[parts.length - 1].substring(0, 1))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final saldoMes = widget.receitas - widget.despesas;

    // Theme-based colors
    final textPrimary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final textTertiary = isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight.withValues(alpha: 0.7);
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUserInfo(textPrimary, textSecondary),
          const SizedBox(height: 24),
          _buildMainCard(saldoMes, isDark, cardBg, textPrimary, textSecondary, textTertiary),
        ],
      ),
    );
  }

  Widget _buildUserInfo(Color textPrimary, Color textSecondary) {
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.primary,
          child: Text(
            _getInitials(widget.userName),
            style: GoogleFonts.inter(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Olá, bem-vindo",
              style: GoogleFonts.inter(
                color: textSecondary,
                fontSize: 14,
              ),
            ),
            Text(
              widget.userName,
              style: GoogleFonts.inter(
                color: textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMainCard(
    double saldoMes,
    bool isDark,
    Color cardBg,
    Color textPrimary,
    Color textSecondary,
    Color textTertiary,
  ) {
    return AppCard(
      color: cardBg,
      border: Border.all(
        color: isDark 
            ? AppColors.primary.withValues(alpha: 0.2)
            : AppColors.primary.withValues(alpha: 0.1),
      ),
      // Adicionando uma leve sombra no modo claro para destaque
      margin: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: !isDark ? BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Saldo Total",
                  style: GoogleFonts.inter(
                    color: textSecondary,
                    fontSize: 14,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _isVisible = !_isVisible),
                  child: Icon(
                    _isVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: textSecondary,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _isVisible ? CurrencyFormatter.format(widget.saldoTotal) : "R\$ •••••••",
                style: GoogleFonts.inter(
                  color: textPrimary,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: _isVisible ? 0 : 2,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Divider(
              color: isDark 
                  ? Colors.white.withValues(alpha: 0.1) 
                  : Colors.black.withValues(alpha: 0.05), 
              height: 1
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildIndicator(
                    label: "Receitas",
                    value: widget.receitas,
                    color: AppColors.positive,
                    icon: Icons.arrow_upward,
                    textTertiary: textTertiary,
                  ),
                ),
                const SizedBox(width: 8), // Pequeno espaçamento entre os indicadores
                Expanded(
                  child: _buildIndicator(
                    label: "Despesas",
                    value: widget.despesas,
                    color: AppColors.negative,
                    icon: Icons.arrow_downward,
                    textTertiary: textTertiary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildIndicator(
                    label: "Saldo Mês",
                    value: saldoMes,
                    color: saldoMes >= 0 ? AppColors.positive : AppColors.negative,
                    icon: Icons.account_balance_wallet_outlined,
                    textTertiary: textTertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator({
    required String label,
    required double value,
    required Color color,
    required IconData icon,
    required Color textTertiary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 10),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  color: textTertiary,
                  fontSize: 11,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _isVisible ? CurrencyFormatter.format(value) : "R\$ •••",
            style: GoogleFonts.inter(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
