import 'package:flutter/material.dart';
import '../../auth/repositories/auth_repository.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const Color bgColor = Color(0xFF0B0D14);

  @override
  Widget build(BuildContext context) {
    final authRepository = AuthRepository();
    final user = authRepository.currentUser;

    return Scaffold(
      backgroundColor: bgColor,

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purpleAccent,
        onPressed: () {},
        child: const Icon(Icons.add),
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF132235),
        selectedItemColor: Colors.purpleAccent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Início"),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: "Metas"),
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology),
            label: "IA Coach",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF8E2DE2),
                    Color(0xFF4A00E0),
                    Color(0xFF2A6CF0),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// USUARIO + LOGOUT
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Colors.black26,
                            child: Icon(
                              Icons.attach_money,
                              color: Colors.white,
                            ),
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
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                      color: Colors.white.withOpacity(0.1),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Saldo Total",
                          style: TextStyle(color: Colors.white70),
                        ),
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
            ),

            const SizedBox(height: 20),

            /// BODY
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// IA
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Colors.purpleAccent),
                      SizedBox(width: 8),
                      Text(
                        "Insights da IA",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  _insightCard(
                    "Você gastou 15% menos este mês. Continue assim! 🎉",
                  ),
                  _insightCard(
                    "Seus gastos com alimentação estão acima da média.",
                  ),
                  _insightCard("Considere investir sua reserva de emergência."),

                  const SizedBox(height: 25),

                  const Text(
                    "Receitas vs Despesas",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: const Color(0xFF132235),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Text(
                        "Gráfico aqui",
                        style: TextStyle(color: Colors.white54),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  const Text(
                    "Últimas Transações",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  _transactionTile(
                    icon: Icons.trending_up,
                    iconColor: Colors.green,
                    title: "Salário",
                    subtitle: "Trabalho • 01/06",
                    value: "+R\$ 5.800,00",
                    valueColor: Colors.green,
                  ),

                  _transactionTile(
                    icon: Icons.trending_down,
                    iconColor: Colors.red,
                    title: "Supermercado",
                    subtitle: "Alimentação • 02/06",
                    value: "R\$ 320,00",
                    valueColor: Colors.red,
                  ),

                  _transactionTile(
                    icon: Icons.trending_down,
                    iconColor: Colors.red,
                    title: "Netflix",
                    subtitle: "Entretenimento • 03/06",
                    value: "R\$ 55,90",
                    valueColor: Colors.red,
                  ),

                  _transactionTile(
                    icon: Icons.trending_up,
                    iconColor: Colors.green,
                    title: "Freelance",
                    subtitle: "Trabalho • 04/06",
                    value: "+R\$ 800,00",
                    valueColor: Colors.green,
                  ),

                  _transactionTile(
                    icon: Icons.trending_down,
                    iconColor: Colors.red,
                    title: "Gasolina",
                    subtitle: "Transporte • 05/06",
                    value: "R\$ 250,00",
                    valueColor: Colors.red,
                  ),

                  const SizedBox(height: 80),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _insightCard(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2B245C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.4)),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white)),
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
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
          ),

          Text(
            value,
            style: TextStyle(color: valueColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
