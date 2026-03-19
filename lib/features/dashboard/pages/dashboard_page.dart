import 'package:flutter/material.dart';
import '../../auth/repositories/auth_repository.dart';

class AppColors {
  static const bg = Color(0xFF0B0D14);
  static const card = Color(0xFF132235);
  static const cardDark = Color(0xFF1E293B);

  static const primary = Color(0xFF00E676);
  static const positive = Color(0xFF00E676);
  static const negative = Color(0xFFFF4D6D);

  static const textPrimary = Colors.white;
  static const textSecondary = Colors.white54;
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;

  final authRepository = AuthRepository();

  @override
  Widget build(BuildContext context) {
    final user = authRepository.currentUser;

    final pages = [
      _homePage(user),
      const Center(
        child: Text("Extratos", style: TextStyle(color: Colors.white)),
      ),
      const Center(
        child: Text("Metas", style: TextStyle(color: Colors.white)),
      ),
      const Center(
        child: Text("IA Coach", style: TextStyle(color: Colors.white)),
      ),
      const Center(
        child: Text("Perfil", style: TextStyle(color: Colors.white)),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.bg,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.white38,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Início"),
          BottomNavigationBarItem(
            icon: Icon(Icons.sync_alt),
            label: "Extratos",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: "Metas"),
          BottomNavigationBarItem(icon: Icon(Icons.auto_awesome), label: "IA"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),

      body: pages[_currentIndex],
    );
  }

  // ================= HOME =================
  Widget _homePage(user) {
    return SingleChildScrollView(
      child: Column(
        children: [_header(user), const SizedBox(height: 20), _body()],
      ),
    );
  }

  // ================= HEADER =================
  Widget _header(user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// USER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.black26,
                    child: Icon(Icons.attach_money, color: Colors.white),
                  ),
                  const SizedBox(width: 10),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Olá,",
                        style: TextStyle(color: Colors.white70),
                      ),
                      Text(
                        user?.email ?? "Usuário",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () async {
                  await authRepository.signOut();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 30),

          /// SALDO
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Saldo Total", style: TextStyle(color: Colors.white54)),
                SizedBox(height: 10),
                Text(
                  "R\$ 970,20",
                  style: TextStyle(
                    fontSize: 26,
                    color: Colors.white,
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

  // ================= BODY =================
  Widget _body() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// IA TITLE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    "Insights da IA",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text("Ver mais", style: TextStyle(color: Colors.white38)),
            ],
          ),

          const SizedBox(height: 10),
          Container(height: 1, color: Colors.white10),

          const SizedBox(height: 10),

          _insightCard("Você gastou menos este mês 🎉"),
          _insightCard("Cuidado com alimentação"),
          _insightCard("Considere investir"),

          const SizedBox(height: 25),

          const Text(
            "Últimas Transações",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          _transactionTile(
            icon: Icons.trending_up,
            iconColor: AppColors.positive,
            title: "Salário",
            subtitle: "01/06",
            value: "+R\$ 5.800",
            valueColor: AppColors.positive,
          ),

          _transactionTile(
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

  // ================= COMPONENTS =================
  static Widget _insightCard(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: const [
          Icon(Icons.auto_awesome, color: AppColors.primary, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text("Insight aqui", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  static Widget _transactionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.white)),
          ),
          Text(value, style: TextStyle(color: valueColor)),
        ],
      ),
    );
  }
}
