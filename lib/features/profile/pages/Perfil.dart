import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../auth/pages/login_page.dart';

/// Perfil.dart
/// 
/// Este widget representa o conteúdo da aba de Perfil do app Poupaí.
/// Ele é utilizado como um dos itens da lista de páginas do DashboardPage.

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  bool _isDarkMode = true;
  final authRepository = AuthRepository();

  @override
  Widget build(BuildContext context) {
    // Cores baseadas na imagem e sincronizadas com o estilo do app
    const Color cardColor = Color(0xFF161B22); // Fundo dos cards
    const Color accentGreen = Color(0xFF00FF85); // Verde neon
    const Color secondaryTextColor = Color(0xFF8B949E); // Texto cinza secundário

    return Container(
      width: double.infinity,
      height: double.infinity,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 50), // Espaçamento para o topo da tela

            // Título superior
            Text(
              'Perfil',
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 24),

            // Card do Perfil
            _buildProfileHeader(accentGreen, cardColor, secondaryTextColor),

            const SizedBox(height: 24),

            // Estatísticas (Row de 3 cards)
            Row(
              children: [
                _buildStatCard(
                  icon: Icons.money,
                  value: '148',
                  label: 'Transações',
                  cardColor: cardColor,
                  accentColor: accentGreen,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  icon: Icons.calendar_month,
                  value: '7',
                  label: 'Meses ativo',
                  cardColor: cardColor,
                  accentColor: Colors.blueAccent,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  icon: Icons.track_changes,
                  value: 'R\$ 8,5K',
                  label: 'Economizado',
                  cardColor: cardColor,
                  accentColor: Colors.pinkAccent,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Seção Saúde Financeira
            _buildFinancialHealthCard(cardColor, accentGreen, secondaryTextColor),

            const SizedBox(height: 32),

            // Seção CONTA
            _buildSectionTitle('CONTA'),
            _buildMenuTile(
              icon: Icons.credit_card,
              title: 'Dados Bancários',
              subtitle: 'Gerencie suas contas',
              iconColor: Colors.tealAccent,
              cardColor: cardColor,
            ),
            _buildMenuTile(
              icon: Icons.notifications_none,
              title: 'Notificações',
              subtitle: 'Alertas e lembretes',
              iconColor: Colors.indigoAccent,
              cardColor: cardColor,
            ),
            _buildMenuTile(
              icon: Icons.shield_outlined,
              title: 'Segurança',
              subtitle: 'Senha e autenticação',
              iconColor: Colors.blueAccent,
              cardColor: cardColor,
            ),
            _buildMenuTile(
              icon: Icons.fingerprint,
              title: 'Biometria',
              subtitle: 'Login por digital',
              iconColor: Colors.amberAccent,
              cardColor: cardColor,
            ),

            const SizedBox(height: 24),

            // Seção PREFERÊNCIAS
            _buildSectionTitle('PREFERÊNCIAS'),
            _buildSwitchTile(
              icon: Icons.dark_mode_outlined,
              title: 'Tema Escuro',
              subtitle: 'Modo atual: Escuro',
              value: _isDarkMode,
              onChanged: (val) => setState(() => _isDarkMode = val),
              cardColor: cardColor,
            ),
            _buildMenuTile(
              icon: Icons.star_border,
              title: 'Poupaí Pro',
              subtitle: 'Recursos premium',
              iconColor: Colors.orangeAccent,
              cardColor: cardColor,
            ),

            const SizedBox(height: 24),

            // Seção SUPORTE
            _buildSectionTitle('SUPORTE'),
            _buildMenuTile(
              icon: Icons.help_outline,
              title: 'Ajuda & FAQ',
              subtitle: 'Central de suporte',
              iconColor: Colors.greenAccent,
              cardColor: cardColor,
            ),
            _buildMenuTile(
              icon: Icons.logout,
              title: 'Sair da Conta',
              subtitle: 'Encerrar sessão no app',
              titleColor: Colors.redAccent,
              iconColor: Colors.redAccent,
              cardColor: cardColor,
              showTrailing: false,
              onTap: () async {
                // Diálogo de Confirmação
                final confirmar = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF161B22),
                    title: const Text('Sair da Conta', style: TextStyle(color: Colors.white)),
                    content: const Text('Você tem certeza que deseja encerrar sua sessão?', 
                      style: TextStyle(color: Colors.white70)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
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
                    // Executa o logout
                    await authRepository.signOut();
                    
                    if (mounted) {
                      // Redirecionamento direto para a rota de login definida no main.dart
                      // O (route) => false remove todas as outras telas da memória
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

            // Footer
            Center(
              child: Text(
                'Poupaí v1.0.0 · Feito com 💚 no Brasil',
                style: GoogleFonts.inter(
                  color: secondaryTextColor,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 100), // Espaço extra para não ficar atrás da navbar
          ],
        ),
      ),
    );
  }

  // --- WIDGETS DE COMPOSIÇÃO ---

  Widget _buildProfileHeader(Color accentColor, Color cardColor, Color secondaryTextColor) {
    final user = authRepository.currentUser;
    final String email = user?.email ?? 'usuario@email.com';
    final String name = user?.displayName ?? email.split('@')[0];
    
    // Gera as iniciais (ex: Thiago Silva -> TS, ou thiago@email.com -> TH)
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
                    color: Colors.white,
                  ),
                ),
                Text(
                  email,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.military_tech_outlined, size: 14, color: accentColor),
                      const SizedBox(width: 4),
                      Text(
                        'Poupador Bronze 🥉',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ),
                      ),
                    ],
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
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xFF8B949E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialHealthCard(Color cardColor, Color accentColor, Color secondaryTextColor) {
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
                      color: Colors.white,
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
              backgroundColor: Colors.white10,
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF8B949E),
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
    Color titleColor = Colors.white,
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
            color: titleColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            color: const Color(0xFF8B949E),
            fontSize: 12,
          ),
        ),
        trailing: showTrailing 
          ? const Icon(Icons.chevron_right, color: Color(0xFF8B949E)) 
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
            color: Colors.white10,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        title: Text(
          title,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            color: const Color(0xFF8B949E),
            fontSize: 12,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeTrackColor: const Color(0xFF00FF85),
      ),
    );
  }
}
