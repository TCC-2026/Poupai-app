import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../main.dart';
import '../../auth/repositories/auth_repository.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final authRepository = AuthRepository();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    // Cores sincronizadas com o tema do app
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

                Row(
                  children: [
                    _buildStatCard(
                      icon: Icons.money,
                      value: '148',
                      label: 'Transações',
                      cardColor: cardColor,
                      accentColor: accentGreen,
                      primaryTextColor: primaryTextColor,
                      secondaryTextColor: secondaryTextColor,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      icon: Icons.calendar_month,
                      value: '7',
                      label: 'Meses ativo',
                      cardColor: cardColor,
                      accentColor: Colors.blueAccent,
                      primaryTextColor: primaryTextColor,
                      secondaryTextColor: secondaryTextColor,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      icon: Icons.track_changes,
                      value: 'R\$ 8,5K',
                      label: 'Economizado',
                      cardColor: cardColor,
                      accentColor: Colors.pinkAccent,
                      primaryTextColor: primaryTextColor,
                      secondaryTextColor: secondaryTextColor,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                _buildFinancialHealthCard(cardColor, accentGreen, secondaryTextColor, primaryTextColor),

                const SizedBox(height: 32),

                _buildSectionTitle('CONTA', secondaryTextColor),
                _buildMenuTile(
                  icon: Icons.credit_card,
                  title: 'Dados Bancários',
                  subtitle: 'Gerencie suas contas',
                  iconColor: Colors.tealAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                ),
                _buildMenuTile(
                  icon: Icons.notifications_none,
                  title: 'Notificações',
                  subtitle: 'Alertas e lembretes',
                  iconColor: Colors.indigoAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                ),
                _buildMenuTile(
                  icon: Icons.shield_outlined,
                  title: 'Segurança',
                  subtitle: 'Senha e autenticação',
                  iconColor: Colors.blueAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                ),
                _buildMenuTile(
                  icon: Icons.fingerprint,
                  title: 'Biometria',
                  subtitle: 'Login por digital',
                  iconColor: Colors.amberAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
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
                _buildMenuTile(
                  icon: Icons.star_border,
                  title: 'Poupaí Pro',
                  subtitle: 'Recursos premium',
                  iconColor: Colors.orangeAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                ),

                const SizedBox(height: 24),

                _buildSectionTitle('SUPORTE', secondaryTextColor),
                _buildMenuTile(
                  icon: Icons.help_outline,
                  title: 'Ajuda & FAQ',
                  subtitle: 'Central de suporte',
                  iconColor: Colors.greenAccent,
                  cardColor: cardColor,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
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
                  onTap: () async {
                    final confirmar = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: cardColor,
                        title: Text('Sair da Conta', style: TextStyle(color: primaryTextColor)),
                        content: Text('Você tem certeza que deseja encerrar sua sessão?', 
                          style: TextStyle(color: secondaryTextColor)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text('Cancelar', style: TextStyle(color: secondaryTextColor)),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                            child: const Text('Sair', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );

                    if (confirmar == true) {
                      try {
                        await authRepository.signOut();
                        if (mounted) {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                            (route) => false,
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Erro ao sair: $e')),
                          );
                        }
                      }
                    }
                  },
                ),

                const SizedBox(height: 40),

                Center(
                  child: Text(
                    'Poupaí v1.0.0 · Feito com 💚 no Brasil',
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
      }
    );
  }

  Widget _buildProfileHeader(Color accentColor, Color cardColor, Color secondaryTextColor, Color primaryTextColor) {
    final user = authRepository.currentUser;
    final String email = user?.email ?? 'usuario@email.com';
    final String name = user?.displayName ?? email.split('@')[0];
    
    String initials = '';
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      final parts = user.displayName!.split(' ');
      initials = parts.length > 1 
          ? (parts[0][0] + parts[1][0]).toUpperCase() 
          : parts[0][0].toUpperCase();
    } else {
      initials = email.substring(0, 2).toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: accentColor,
            child: Text(
              initials,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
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
        ],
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

  Widget _buildFinancialHealthCard(Color cardColor, Color accentColor, Color secondaryTextColor, Color primaryTextColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.trending_up, color: accentColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Saúde Financeira',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryTextColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '72/100',
                  style: GoogleFonts.inter(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.72,
              minHeight: 10,
              backgroundColor: primaryTextColor.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: GoogleFonts.inter(fontSize: 12, color: secondaryTextColor),
              children: [
                const TextSpan(text: 'Bom! Você poupa '),
                TextSpan(
                  text: '18% ',
                  style: TextStyle(color: accentColor, fontWeight: FontWeight.bold),
                ),
                const TextSpan(text: 'da renda. Meta recomendada: 20% 🎯'),
              ],
            ),
          ),
        ],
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
