import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/repositories/transaction_repository.dart';
import '../../transactions/pages/transactions_page.dart';
import '../../transactions/pages/add_transaction_page.dart';
import '../../profile/pages/profile_page.dart';
import '../../limits/pages/limites_screen.dart';
import '../../limits/controllers/limit_notification_controller.dart';
import '../../limits/repositories/limites_repository.dart';
import '../widgets/financial_header.dart';
import '../widgets/recent_transactions_section.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static bool _extratosHintShown = false;

  int _currentIndex = 0;
  final authRepository = AuthRepository();
  final notificationController = LimitNotificationController();

  final GlobalKey<LimitesScreenState> _limitesKey = GlobalKey();
  final GlobalKey<TransactionsPageState> _transactionsKey = GlobalKey();
  bool _isLimitesChartView = false;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    final user = authRepository.currentUser;

    _pages = [
      _HomeContent(
        user: user,
        notificationController: notificationController,
        onNotificationTap: _onNotificationTapped,
      ),
      TransactionsPage(key: _transactionsKey),
      LimitesScreen(
        key: _limitesKey,
        onViewModeChanged: (isChart) {
          if (mounted) {
            setState(() {
              _isLimitesChartView = isChart;
            });
          }
        },
      ),
      const Center(child: Text("IA Coach")),
      const ProfilePage(),
    ];
  }

  void _onNotificationTapped(String limiteId) {
    // Muda para a aba de limites (index 2)
    setState(() {
      _currentIndex = 2;
    });
    
    // Destaca o limite após a mudança de aba
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _limitesKey.currentState?.destacarLimite(limiteId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // O FAB deve estar visível na aba Início (0), Extratos (1) e Limites (2) na visão de Lista
    final bool showFab = _currentIndex == 0 || _currentIndex == 1 || (_currentIndex == 2 && !_isLimitesChartView);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Sair do app?'),
            content: const Text('Deseja fechar o Poupaí?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Sair'),
              ),
            ],
          ),
        ).then((confirm) {
          if (confirm == true) SystemNavigator.pop();
        });
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        floatingActionButton: AnimatedScale(
          scale: showFab ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: IgnorePointer(
            ignoring: !showFab,
            child: FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () {
                if (_currentIndex == 0 || _currentIndex == 1) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddTransactionPage()),
                  );
                } else if (_currentIndex == 2) {
                  _limitesKey.currentState?.abrirModalForm();
                }
              },
              child: const Icon(Icons.add, color: Colors.black),
            ),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: theme.colorScheme.surface,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: theme.colorScheme.onSurfaceVariant,
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          iconSize: 32,
          onTap: (index) {
            setState(() => _currentIndex = index);
            if (index == 1 && !_extratosHintShown) {
              _extratosHintShown = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _transactionsKey.currentState?.showSwipeHint();
              });
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: "Início"),
            BottomNavigationBarItem(icon: Icon(Icons.sync_alt), label: "Extratos"),
            BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), activeIcon: Icon(Icons.account_balance_wallet), label: "Limites"),
            BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_outlined), activeIcon: Icon(Icons.auto_awesome), label: "IA"),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Perfil"),
          ],
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final User? user;
  final LimitNotificationController notificationController;
  final Function(String) onNotificationTap;

  _HomeContent({
    required this.user,
    required this.notificationController,
    required this.onNotificationTap,
  });

  final _transactionRepository = TransactionRepository();
  final _limitesRepository = LimitesRepository();

  @override
  Widget build(BuildContext context) {
    // Escutamos ambos os streams para garantir reatividade total
    return StreamBuilder<List<TransactionModel>>(
      stream: _transactionRepository.getCombinedTransactions(),
      builder: (context, txSnapshot) {
        final transactions = txSnapshot.data ?? [];
        
        return StreamBuilder<List<LimiteComGasto>>(
          stream: _limitesRepository.getLimitesComGasto(),
          builder: (context, limitSnapshot) {
            final limitesComGasto = limitSnapshot.data ?? [];
            
            // checkLimitsCapacity via addPostFrameCallback para não chamar
            // notifyListeners() durante a fase de build e evitar o assert do Flutter
            if (limitesComGasto.isNotEmpty && transactions.isNotEmpty) {
              final limites = limitesComGasto.map((l) => l.limite).toList();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                notificationController.checkLimitsCapacity(limites, transactions);
              });
            }

            final balance = transactions.fold<double>(
              0,
              (sum, tx) => tx.type == TransactionType.income ? sum + tx.value : sum - tx.value,
            );

            final now = DateTime.now();
            final income = transactions
                .where((tx) => tx.type == TransactionType.income && tx.date.year == now.year && tx.date.month == now.month)
                .fold<double>(0, (sum, tx) => sum + tx.value);
            final expenses = transactions
                .where((tx) => tx.type == TransactionType.expense && tx.date.year == now.year && tx.date.month == now.month)
                .fold<double>(0, (sum, tx) => sum + tx.value);

            // Só mostra loading se ainda estiver carregando as transações iniciais
            if (txSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  FinancialHeader(
                    user: user,
                    receitas: income,
                    despesas: expenses,
                    saldoTotal: balance,
                    notificationController: notificationController,
                    onNotificationTap: onNotificationTap,
                  ),
                  const SizedBox(height: 20),
                  RecentTransactionsSection(
                    transactions: transactions.take(5).toList(),
                    allTransactions: transactions,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
