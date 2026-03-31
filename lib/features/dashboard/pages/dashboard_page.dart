import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/repositories/transaction_repository.dart';
import '../../transactions/pages/transactions_page.dart';
import '../../transactions/pages/add_transaction_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;

  final authRepository = AuthRepository();
  final transactionRepository = TransactionRepository();

  @override
  Widget build(BuildContext context) {
    final user = authRepository.currentUser;

    final pages = [
      _homePage(user),
      const TransactionsPage(),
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
      body: pages[_currentIndex],
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddTransactionPage()),
                );
              },
              child: const Icon(Icons.add, color: Colors.black),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white10, width: 0.5)),
        ),
        child: BottomNavigationBar(
          backgroundColor: AppColors.bg,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.white38,
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: "Início"),
            BottomNavigationBarItem(
              icon: Icon(Icons.sync_alt),
              label: "Extratos",
            ),
            BottomNavigationBarItem(icon: Icon(Icons.track_changes), label: "Metas"),
            BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_outlined), activeIcon: Icon(Icons.auto_awesome), label: "IA"),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Perfil"),
          ],
        ),
      ),
    );
  }

  // ================= HOME =================
  Widget _homePage(user) {
    return StreamBuilder<List<TransactionModel>>(
      stream: transactionRepository.getCombinedTransactions(),
      builder: (context, snapshot) {
        final transactions = snapshot.data ?? [];
        
        double balance = 0;
        for (var tx in transactions) {
          if (tx.type == TransactionType.income) {
            balance += tx.value;
          } else {
            balance -= tx.value;
          }
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              _header(user, balance),
              const SizedBox(height: 20),
              _body(transactions.take(5).toList())
            ],
          ),
        );
      },
    );
  }

  // ================= HEADER =================
  Widget _header(user, double balance) {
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Saldo Total", style: TextStyle(color: Colors.white54)),
                const SizedBox(height: 10),
                Text(
                  "R\$ ${balance.toStringAsFixed(2)}",
                  style: const TextStyle(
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
  Widget _body(List<TransactionModel> latestTransactions) {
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

          const SizedBox(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Últimas Transações",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => setState(() => _currentIndex = 1),
                child: const Text("Ver tudo", style: TextStyle(color: AppColors.primary)),
              ),
            ],
          ),

          const SizedBox(height: 10),

          if (latestTransactions.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text("Nenhuma transação recente", style: TextStyle(color: Colors.white38)),
              ),
            ),

          ...latestTransactions.map((tx) => _transactionTile(
                icon: tx.type == TransactionType.income ? Icons.trending_up : Icons.trending_down,
                iconColor: tx.type == TransactionType.income ? AppColors.positive : AppColors.negative,
                title: tx.category,
                subtitle: "${tx.date.day}/${tx.date.month}",
                value: "${tx.type == TransactionType.income ? '+' : '-'}R\$ ${tx.value.toStringAsFixed(0)}",
                valueColor: tx.type == TransactionType.income ? AppColors.positive : AppColors.negative,
              )),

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
