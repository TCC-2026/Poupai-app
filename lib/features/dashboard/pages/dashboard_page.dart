import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../profile/pages/Perfil.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;
  final authRepository = AuthRepository();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    final user = authRepository.currentUser;

    _pages = [
      _HomeContent(user: user),
      const Center(child: Text("Extratos")),
      const Center(child: Text("Metas")),
      const Center(child: Text("IA Coach")),
      const PerfilPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: theme.colorScheme.surface,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: theme.colorScheme.onSurfaceVariant,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Início"),
          BottomNavigationBarItem(icon: Icon(Icons.sync_alt), label: "Extratos"),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: "Metas"),
          BottomNavigationBarItem(icon: Icon(Icons.auto_awesome), label: "IA"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final dynamic user;
  const _HomeContent({required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _header(context),
          const SizedBox(height: 20),
          _body(context),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: theme.brightness == Brightness.dark 
            ? [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)]
            : [const Color(0xFFE0EAFC), const Color(0xFFCFDEF3)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: theme.brightness == Brightness.dark ? Colors.black26 : Colors.white54,
                    child: Icon(Icons.attach_money, color: theme.brightness == Brightness.dark ? Colors.white : theme.colorScheme.primary),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Olá,", style: TextStyle(color: theme.brightness == Brightness.dark ? Colors.white70 : Colors.black54)),
                      Text(
                        user?.displayName ?? "Usuário",
                        style: TextStyle(
                          color: theme.brightness == Brightness.dark ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.brightness == Brightness.dark ? Colors.white12 : Colors.black12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Saldo Total", style: TextStyle(color: theme.brightness == Brightness.dark ? Colors.white54 : Colors.black54)),
                const SizedBox(height: 10),
                Text(
                  "R\$ 970,20",
                  style: TextStyle(
                    fontSize: 26,
                    color: theme.brightness == Brightness.dark ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    "Insights da IA",
                    style: TextStyle(color: onSurface, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Text("Ver mais", style: TextStyle(color: onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: theme.dividerColor),
          const SizedBox(height: 10),
          _insightCard(context, "Você gastou menos este mês 🎉"),
          _insightCard(context, "Cuidado com alimentação"),
          _insightCard(context, "Considere investir"),
          const SizedBox(height: 25),
          Text(
            "Últimas Transações",
            style: TextStyle(color: onSurface, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _transactionTile(
            context,
            icon: Icons.trending_up,
            iconColor: AppColors.positive,
            title: "Salário",
            subtitle: "01/06",
            value: "+R\$ 5.800",
            valueColor: AppColors.positive,
          ),
          _transactionTile(
            context,
            icon: Icons.trending_down,
            iconColor: AppColors.negative,
            title: "Netflix",
            subtitle: "03/06",
            value: "-R\$ 55",
            valueColor: AppColors.negative,
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _insightCard(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: theme.colorScheme.onSurface)),
          ),
        ],
      ),
    );
  }

  Widget _transactionTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String value,
    required Color valueColor,
  }) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title, style: TextStyle(color: theme.colorScheme.onSurface)),
          ),
          Text(value, style: TextStyle(color: valueColor)),
        ],
      ),
    );
  }
}
