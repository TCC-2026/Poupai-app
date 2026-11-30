import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../core/services/theme_controller.dart';
import '../../../core/services/home_widget_service.dart';
import '../../../core/navigation/app_routes.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/repositories/transaction_repository.dart';
import '../utils/profile_synthesis_utils.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/utils/currency_formatter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../limits/controllers/limit_notification_controller.dart';
import '../../transactions/services/transaction_export_service.dart';
import 'about_privacy_page.dart';
import 'help_page.dart';
import 'notification_settings_page.dart';
import 'security_page.dart';

class ProfilePage extends StatefulWidget {
  /// Instância do sino da dashboard, usada por "Notificações" para apagar
  /// o histórico. Opcional.
  final LimitNotificationController? notificationController;

  const ProfilePage({super.key, this.notificationController});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final authRepository = AuthRepository();
  final transactionRepository = TransactionRepository();

  bool _isVisible = true;
  bool _modoAno = true;
  bool _isExporting = false;

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _openWhatsapp() async {
    bool opened = false;
    try {
      opened = await launchUrl(
        AppConfig.whatsappAgentUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o WhatsApp.')),
      );
    }
  }

  /// "Exportar meus dados": todo o histórico, no formato escolhido.
  Future<void> _exportMyData() async {
    if (_isExporting) return;
    final format = await showModalBottomSheet<ExportFormat>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                'Exportar meus dados',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(ctx).colorScheme.onSurface,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Todo o seu histórico de lançamentos.',
                style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.table_chart_outlined,
                  color: AppColors.primary),
              title: const Text('Excel (.xlsx)'),
              onTap: () => Navigator.pop(ctx, ExportFormat.xlsx),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined,
                  color: AppColors.primary),
              title: const Text('CSV'),
              onTap: () => Navigator.pop(ctx, ExportFormat.csv),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (format == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isExporting = true);
    try {
      final transactions =
          await transactionRepository.getCombinedTransactions().first;
      if (transactions.isEmpty) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Nenhum lançamento para exportar.')),
        );
        return;
      }
      await TransactionExportService().share(
        transactions,
        format: format,
        baseName: 'poupai_meus_dados',
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Não foi possível exportar seus dados.')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showEditNameSheet() {
    final user = authRepository.currentUser;
    final nameController = TextEditingController(
      text: user?.displayName ?? '',
    );
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;
    String? errorText;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            left: 16,
            right: 16,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(sheetContext).colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.all(24),
            child: SafeArea(
              top: false,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Editar perfil',
                      style: Theme.of(sheetContext)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    AppInputField(
                      controller: nameController,
                      hintText: 'Como quer ser chamado',
                      label: 'NOME',
                      prefixIcon: Icons.person_outline,
                      validator: (val) {
                        final v = val?.trim() ?? '';
                        if (v.isEmpty) return 'Informe seu nome';
                        if (v.length > 50) return 'Máximo de 50 caracteres';
                        return null;
                      },
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 8),
                      Text(errorText!,
                          style: const TextStyle(
                              color: AppColors.negative, fontSize: 12)),
                    ],
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Salvar',
                      isLoading: isSaving,
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() {
                                isSaving = true;
                                errorText = null;
                              });
                              try {
                                await authRepository
                                    .updateDisplayName(nameController.text);
                                if (!sheetContext.mounted) return;
                                Navigator.pop(sheetContext);
                                if (mounted) setState(() {});
                              } catch (e) {
                                setModalState(() {
                                  isSaving = false;
                                  errorText = e.toString();
                                });
                              }
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final theme = Theme.of(context);
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        title: Text('Sair da Conta', style: TextStyle(color: theme.colorScheme.onSurface)),
        content: Text(
          'Você tem certeza que deseja encerrar sua sessão?',
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Sair', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await authRepository.signOut();
    } catch (_) {
      // navega mesmo se signOut falhar
    } finally {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(AppRoutes.initial, (route) => false);
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final theme = Theme.of(context);
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        title: Text('Excluir Conta', style: TextStyle(color: theme.colorScheme.onSurface)),
        content: Text(
          'Esta ação é irreversível. Todas as suas transações, limites e dados de saldo '
          'serão apagados permanentemente. Deseja continuar?',
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Continuar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final user = authRepository.currentUser;
    final isGoogleAccount = user != null &&
        user.providerData.isNotEmpty &&
        user.providerData.first.providerId == 'google.com';

    if (isGoogleAccount) {
      await _reauthenticateAndDelete(authRepository.reauthenticateWithGoogle);
    } else {
      _showPasswordReauthSheet();
    }
  }

  Future<void> _reauthenticateAndDelete(Future<void> Function() reauthenticate) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await reauthenticate();
      await authRepository.deleteAccount();
      await HomeWidgetService.clearWidget();
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(AppRoutes.initial, (route) => false);
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao excluir conta: $e')),
        );
      }
    }
  }

  void _showPasswordReauthSheet() {
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;
    String? errorText;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            left: 16,
            right: 16,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(sheetContext).colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.all(24),
            child: SafeArea(
              top: false,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Confirme sua senha',
                      style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Por segurança, digite sua senha para excluir a conta definitivamente.',
                      style: TextStyle(color: Theme.of(sheetContext).colorScheme.onSurfaceVariant, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    AppInputField(
                      controller: passwordController,
                      hintText: 'Sua senha',
                      label: 'SENHA',
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      validator: (val) => (val == null || val.isEmpty) ? 'Informe sua senha' : null,
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 8),
                      Text(errorText!, style: const TextStyle(color: AppColors.negative, fontSize: 12)),
                    ],
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Excluir definitivamente',
                      backgroundColor: Colors.redAccent,
                      textColor: Colors.white,
                      isLoading: isLoading,
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        setModalState(() {
                          isLoading = true;
                          errorText = null;
                        });
                        try {
                          await authRepository.reauthenticateWithPassword(passwordController.text);
                          await authRepository.deleteAccount();
                          await HomeWidgetService.clearWidget();
                          if (mounted) {
                            Navigator.of(context, rootNavigator: true)
                                .pushNamedAndRemoveUntil(AppRoutes.initial, (route) => false);
                          }
                        } catch (e) {
                          setModalState(() {
                            isLoading = false;
                            errorText = e.toString();
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentedControl() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegBtn('Mês', !_modoAno, colorScheme),
          _buildSegBtn('Ano', _modoAno, colorScheme),
        ],
      ),
    );
  }

  Widget _buildSegBtn(String label, bool ativo, ColorScheme colorScheme) {
    return GestureDetector(
      onTap: () => setState(() => _modoAno = label == 'Ano'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: ativo ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: ativo ? AppColors.primary : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildPill({
    required String label,
    required double valor,
    required Color cor,
    required int lancamentos,
    required Color secondaryTextColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: secondaryTextColor.withValues(alpha: 0.7),
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            _isVisible ? CurrencyFormatter.format(valor) : 'R\$ •••',
            style: GoogleFonts.inter(
              color: cor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            pluralLancamento(lancamentos),
            style: GoogleFonts.inter(
              color: secondaryTextColor.withValues(alpha: 0.5),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialSynthesis({
    required double saldo,
    required double receitas,
    required double despesas,
    required int nReceitas,
    required int nDespesas,
    required String subtitulo,
    required Color primaryTextColor,
    required Color secondaryTextColor,
  }) {
    final saldoColor = saldo >= 0 ? AppColors.positive : AppColors.negative;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.primary.withValues(alpha: 0.04),
          ],
        ),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSegmentedControl(),
              GestureDetector(
                onTap: () => setState(() => _isVisible = !_isVisible),
                child: Icon(
                  _isVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: secondaryTextColor,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Saldo acumulado',
            style: GoogleFonts.inter(color: secondaryTextColor, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            _isVisible ? CurrencyFormatter.format(saldo) : 'R\$ •••••••',
            style: GoogleFonts.inter(
              color: saldoColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitulo,
            style: GoogleFonts.inter(
              color: secondaryTextColor.withValues(alpha: 0.6),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 18),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildPill(
                  label: 'Receitas',
                  valor: receitas,
                  cor: AppColors.positive,
                  lancamentos: nReceitas,
                  secondaryTextColor: secondaryTextColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildPill(
                  label: 'Despesas',
                  valor: despesas,
                  cor: AppColors.negative,
                  lancamentos: nDespesas,
                  secondaryTextColor: secondaryTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final Color cardColor = colorScheme.surface;
    final Color accentGreen = colorScheme.primary;
    final Color secondaryTextColor = colorScheme.onSurfaceVariant;
    final Color primaryTextColor = colorScheme.onSurface;

    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final isDarkMode = themeController.isDarkMode;

        return SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 50),

                Text(
                  'Perfil',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),

                const SizedBox(height: 24),

                _buildProfileHeader(accentGreen, cardColor, secondaryTextColor, primaryTextColor),

                const SizedBox(height: 24),

                StreamBuilder<List<TransactionModel>>(
                  stream: transactionRepository.getCombinedTransactions(),
                  builder: (context, snapshot) {
                    final txs = snapshot.data ?? [];
                    final agora = DateTime.now();

                    // Stat card totals (all-time)
                    final user = authRepository.currentUser;
                    final creationTime = user?.metadata.creationTime ?? agora;
                    final daysActive = agora.difference(creationTime).inDays;
                    final monthsActive = (daysActive / 30).ceil();
                    final displayMonths = monthsActive > 0 ? monthsActive : 1;

                    // Synthesis totals (filtered by selected period)
                    final txsFiltradas = filtrarPorPeriodo(txs, _modoAno, agora);
                    final receitas = txsFiltradas
                        .where((tx) => tx.type == TransactionType.income)
                        .fold<double>(0, (sum, tx) => sum + tx.value);
                    final despesas = txsFiltradas
                        .where((tx) => tx.type == TransactionType.expense)
                        .fold<double>(0, (sum, tx) => sum + tx.value);
                    final saldo = receitas - despesas;
                    final nReceitas =
                        txsFiltradas.where((tx) => tx.type == TransactionType.income).length;
                    final nDespesas =
                        txsFiltradas.where((tx) => tx.type == TransactionType.expense).length;
                    final subtitulo = calcSubtitulo(txsFiltradas, _modoAno, agora);

                    return Column(
                      children: [
                        _buildSectionTitle(calcLabelSecao(_modoAno, agora), secondaryTextColor),
                        _buildFinancialSynthesis(
                          saldo: saldo,
                          receitas: receitas,
                          despesas: despesas,
                          nReceitas: nReceitas,
                          nDespesas: nDespesas,
                          subtitulo: subtitulo,
                          primaryTextColor: primaryTextColor,
                          secondaryTextColor: secondaryTextColor,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildStatCard(
                              icon: Icons.receipt_long,
                              value: '${txs.length}',
                              label: 'Transações',
                              cardColor: cardColor,
                              accentColor: accentGreen,
                              primaryTextColor: primaryTextColor,
                              secondaryTextColor: secondaryTextColor,
                            ),
                            const SizedBox(width: 12),
                            _buildStatCard(
                              icon: Icons.calendar_month,
                              value: '$displayMonths',
                              label: displayMonths == 1 ? 'Mês ativo' : 'Meses ativos',
                              cardColor: cardColor,
                              accentColor: Colors.blueAccent,
                              primaryTextColor: primaryTextColor,
                              secondaryTextColor: secondaryTextColor,
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),

                _buildSectionTitle('CONTA', secondaryTextColor),
                _buildMenuTile(
                  icon: Icons.person_outline,
                  title: 'Editar perfil',
                  subtitle: 'Alterar seu nome',
                  iconColor: Colors.tealAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: _showEditNameSheet,
                ),
                _buildMenuTile(
                  icon: Icons.notifications_none,
                  title: 'Notificações',
                  subtitle: 'Permissão e histórico de alertas',
                  iconColor: Colors.indigoAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: () => _open(NotificationSettingsPage(
                    notificationController: widget.notificationController,
                  )),
                ),
                _buildMenuTile(
                  icon: Icons.shield_outlined,
                  title: 'Segurança',
                  subtitle: 'Senha e forma de login',
                  iconColor: Colors.blueAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: () => _open(const SecurityPage()),
                ),
                _buildMenuTile(
                  icon: Icons.file_download_outlined,
                  title: 'Exportar meus dados',
                  subtitle: _isExporting
                      ? 'Gerando arquivo...'
                      : 'Todo o histórico em Excel ou CSV',
                  iconColor: Colors.orangeAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: _isExporting ? null : _exportMyData,
                ),

                const SizedBox(height: 24),

                _buildSectionTitle('PREFERÊNCIAS', secondaryTextColor),
                _buildSwitchTile(
                  icon: isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  title: isDarkMode ? 'Tema Escuro' : 'Tema Claro',
                  subtitle: 'Modo atual: ${isDarkMode ? "Escuro" : "Claro"}',
                  value: isDarkMode,
                  onChanged: (val) => themeController.toggleTheme(),
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  accentColor: accentGreen,
                ),

                const SizedBox(height: 24),

                _buildSectionTitle('SUPORTE', secondaryTextColor),
                _buildMenuTile(
                  icon: Icons.chat_outlined,
                  title: 'Falar com o Poupaí',
                  subtitle: 'Registre gastos e tire dúvidas pelo WhatsApp',
                  iconColor: AppColors.whatsapp,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: _openWhatsapp,
                ),
                _buildMenuTile(
                  icon: Icons.help_outline,
                  title: 'Ajuda & FAQ',
                  subtitle: 'Perguntas frequentes',
                  iconColor: Colors.greenAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: () => _open(const HelpPage()),
                ),
                _buildMenuTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacidade e Sobre',
                  subtitle: 'Seus dados (LGPD) e informações do app',
                  iconColor: Colors.purpleAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: () => _open(const AboutPrivacyPage()),
                ),
                _buildMenuTile(
                  icon: Icons.logout,
                  title: 'Sair da Conta',
                  subtitle: 'Encerrar sessão no app',
                  titleColor: Colors.redAccent,
                  iconColor: Colors.redAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  showTrailing: false,
                  onTap: _logout,
                ),
                _buildMenuTile(
                  icon: Icons.delete_forever_outlined,
                  title: 'Excluir Conta',
                  subtitle: 'Apaga seus dados permanentemente',
                  titleColor: Colors.redAccent,
                  iconColor: Colors.redAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  showTrailing: false,
                  onTap: _confirmDeleteAccount,
                ),

                const SizedBox(height: 40),

                Center(
                  child: Text(
                    'Poupaí v${AppConfig.appVersion} · Feito com 💚 no Brasil',
                    style: GoogleFonts.inter(
                      color: secondaryTextColor,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(
    Color accentColor,
    Color cardColor,
    Color secondaryTextColor,
    Color primaryTextColor,
  ) {
    final user = authRepository.currentUser;
    final String email = user?.email ?? 'usuario@email.com';
    final String name = user?.displayName ?? email.split('@')[0];

    // Tocar no cartão abre "Editar perfil".
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _showEditNameSheet,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              UserAvatar(
                user: user,
                radius: 40,
                backgroundColor: accentColor,
                textColor: Colors.black,
                fontSize: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryTextColor,
                      ),
                    ),
                    Text(
                      email,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, color: secondaryTextColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color cardColor,
    required Color accentColor,
    required Color primaryTextColor,
    required Color secondaryTextColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryTextColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color secondaryTextColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: secondaryTextColor,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Color cardColor,
    required Color primaryTextColor,
    required Color secondaryTextColor,
    Color? titleColor,
    bool showTrailing = true,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: GoogleFonts.inter(
            color: titleColor ?? primaryTextColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            color: secondaryTextColor,
            fontSize: 12,
          ),
        ),
        trailing: showTrailing
            ? Icon(Icons.chevron_right, color: secondaryTextColor)
            : null,
        onTap: onTap,
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required Color cardColor,
    required Color primaryTextColor,
    required Color secondaryTextColor,
    required Color accentColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: SwitchListTile(
        secondary: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryTextColor.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryTextColor, size: 22),
        ),
        title: Text(
          title,
          style: GoogleFonts.inter(
            color: primaryTextColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            color: secondaryTextColor,
            fontSize: 12,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeTrackColor: accentColor,
      ),
    );
  }
}
