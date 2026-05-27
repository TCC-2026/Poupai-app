import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../shared/widgets/user_avatar.dart';

import '../../limits/controllers/limit_notification_controller.dart';

class FinancialHeader extends StatefulWidget {
  final User? user;
  final double receitas;
  final double despesas;
  final double saldoTotal;
  final LimitNotificationController notificationController;
  final Function(String) onNotificationTap;

  const FinancialHeader({
    super.key,
    required this.user,
    required this.receitas,
    required this.despesas,
    required this.saldoTotal,
    required this.notificationController,
    required this.onNotificationTap,
  });

  @override
  State<FinancialHeader> createState() => _FinancialHeaderState();
}

class _FinancialHeaderState extends State<FinancialHeader> {
  bool _isVisible = true;

  void _showNotificationsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Notificações',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListenableBuilder(
              listenable: widget.notificationController,
              builder: (context, child) {
                final notifications = widget.notificationController.notifications;
                
                if (notifications.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Text('Nenhuma notificação por enquanto.'),
                  );
                }

                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.6,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final notif = notifications[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        tileColor: notif.isRead 
                            ? Colors.transparent 
                            : AppColors.primary.withValues(alpha: 0.05),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                        ),
                        title: Text(
                          notif.title,
                          style: TextStyle(
                            fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(notif.message),
                        onTap: () {
                          widget.notificationController.markAsRead(notif.id);
                          Navigator.pop(context); // Fecha o BottomSheet
                          widget.onNotificationTap(notif.limiteId);
                        },
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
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
    final displayName = widget.user?.displayName ?? "Usuário";
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            UserAvatar(
              user: widget.user,
              radius: 26,
              backgroundColor: AppColors.primary,
              textColor: Colors.black,
              fontSize: 18,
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
                  displayName,
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        ListenableBuilder(
          listenable: widget.notificationController,
          builder: (context, child) {
            final unreadCount = widget.notificationController.unreadCount;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () => _showNotificationsBottomSheet(context),
                  icon: Icon(
                    unreadCount > 0 ? Icons.notifications_active_outlined : Icons.notifications_outlined,
                    color: textPrimary,
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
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
