import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/repositories/transaction_repository.dart';
import '../../transactions/pages/transactions_page.dart';
import '../../transactions/pages/add_transaction_page.dart';
import '../../profile/pages/perfil_page.dart';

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
      const TransactionsPage(),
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
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: "Início"),
          BottomNavigationBarItem(icon: Icon(Icons.sync_alt), label: "Extratos"),
          BottomNavigationBarItem(icon: Icon(Icons.track_changes), label: "Metas"),
          BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_outlined), activeIcon: Icon(Icons.auto_awesome), label: "IA"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final dynamic user;
  _HomeContent({required this.user});

  final transactionRepository = TransactionRepository();
  final authRepository = AuthRepository();

  @override
  Widget build(BuildContext context) {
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
              _header(context, balance),
              const SizedBox(height: 20),
              _body(context, transactions.take(5).toList())
            ],
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, double balance) {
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
              IconButton(
                icon: Icon(Icons.logout, color: theme.brightness == Brightness.dark ? Colors.white : Colors.black),
                onPressed: () async {
                  await authRepository.signOut();
                  Navigator.pushReplacementNamed(context, '/login');
                },
              ),
            ],
          ),
          const SizedBox(height: 30),
          AppCard(
            color: theme.brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
            border: Border.all(color: theme.brightness == Brightness.dark ? Colors.white12 : Colors.black12),
            borderRadius: 20,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Saldo Total", style: TextStyle(color: theme.brightness == Brightness.dark ? Colors.white54 : Colors.black54)),
                const SizedBox(height: 10),
                Text(
                  "R\$ ${balance.toStringAsFixed(2)}",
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

  Widget _body(BuildContext context, List<TransactionModel> latestTransactions) {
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
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Últimas Transações",
                style: TextStyle(color: onSurface, fontWeight: FontWeight.bold),
              ),
              // Note: This button won't work easily to change index in DashboardPage from here 
              // unless we pass a callback or use a controller. 
              // For now, I'll just leave it as a placeholder or remove it if it's too complex.
              // But let's try to keep it simple.
            ],
          ),
          const SizedBox(height: 10),
          if (latestTransactions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text("Nenhuma transação recente", style: TextStyle(color: onSurfaceVariant)),
              ),
            ),
          ...latestTransactions.map((tx) => _transactionTile(
                context,
                icon: tx.type == TransactionType.income ? Icons.trending_up : Icons.trending_down,
                iconColor: tx.type == TransactionType.income ? AppColors.positive : AppColors.negative,
                title: tx.category,
                subtitle: "${tx.date.day}/${tx.date.month}",
                value: "${tx.type == TransactionType.income ? '+' : '-'}R\$ ${tx.value.toStringAsFixed(2)}",
                valueColor: tx.type == TransactionType.income ? AppColors.positive : AppColors.negative,
              )),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _insightCard(BuildContext context, String text) {
    final theme = Theme.of(context);
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      color: theme.colorScheme.surface,
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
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
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      color: theme.colorScheme.surface,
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
