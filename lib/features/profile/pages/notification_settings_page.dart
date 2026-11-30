import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../limits/controllers/limit_notification_controller.dart';
import '../widgets/profile_subpage_scaffold.dart';

/// Botão "Notificações" do Perfil: status da permissão do sistema, atalho
/// para as configurações do Android e limpeza do histórico do sino.
class NotificationSettingsPage extends StatefulWidget {
  /// Mesma instância usada pela dashboard (sino), para a limpeza refletir
  /// na hora. Opcional: sem ela, o card do histórico não aparece.
  final LimitNotificationController? notificationController;

  /// Injetável para testes. Padrão: consulta o Firebase Messaging.
  final Future<bool> Function()? isPermissionGranted;

  const NotificationSettingsPage({
    super.key,
    this.notificationController,
    this.isPermissionGranted,
  });

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage>
    with WidgetsBindingObserver {
  bool? _granted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Ao voltar das configurações do Android, atualiza o status.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    bool granted;
    try {
      granted = await (widget.isPermissionGranted ?? _firebasePermission)();
    } catch (_) {
      granted = false;
    }
    if (mounted) setState(() => _granted = granted);
  }

  static Future<bool> _firebasePermission() async {
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  Future<void> _clearHistory() async {
    final controller = widget.notificationController;
    if (controller == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Apagar histórico'),
        content: const Text(
          'Os avisos do sino serão apagados deste aparelho. Os alertas já '
          'enviados não se repetem.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await controller.clearNotifications();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Histórico de notificações apagado.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final granted = _granted;
    final controller = widget.notificationController;

    final statusColor = granted == null
        ? colorScheme.onSurfaceVariant
        : (granted ? AppColors.positive : AppColors.negative);

    return ProfileSubpageScaffold(
      title: 'Notificações',
      children: [
        ProfileSectionCard(
          title: 'PERMISSÃO DO APARELHO',
          children: [
            ListTile(
              leading: Icon(
                granted == false
                    ? Icons.notifications_off_outlined
                    : Icons.notifications_active_outlined,
                color: statusColor,
              ),
              title: Text(
                granted == null
                    ? 'Verificando...'
                    : (granted
                          ? 'Notificações ativadas'
                          : 'Notificações bloqueadas'),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              subtitle: Text(
                granted == false
                    ? 'Você não vai receber os alertas de limite.'
                    : 'Você recebe os alertas de limite mesmo com o app fechado.',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.settings_outlined,
                color: colorScheme.primary,
              ),
              title: const Text('Abrir configurações'),
              subtitle: const Text('Permitir ou bloquear no Android'),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => AppSettings.openAppSettings(
                type: AppSettingsType.notification,
              ),
            ),
          ],
        ),
        const ProfileSectionCard(
          title: 'QUANDO AVISAMOS',
          children: [
            ProfileParagraph(
              'Quando o gasto de uma categoria se aproxima ou passa do limite '
              'do mês (aba Limites), você recebe uma notificação e um aviso no '
              'sino da tela inicial. Vale também para lançamentos feitos pelo '
              'WhatsApp.',
            ),
          ],
        ),
        if (controller != null)
          ProfileSectionCard(
            title: 'HISTÓRICO DO SINO',
            children: [
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final count = controller.notifications.length;
                  return ListTile(
                    leading: const Icon(
                      Icons.delete_sweep_outlined,
                      color: AppColors.negative,
                    ),
                    title: const Text('Apagar histórico'),
                    subtitle: Text(
                      count == 0
                          ? 'Nenhum aviso no histórico'
                          : '$count ${count == 1 ? 'aviso' : 'avisos'} no histórico',
                    ),
                    enabled: count > 0,
                    onTap: _clearHistory,
                  );
                },
              ),
            ],
          ),
      ],
    );
  }
}
