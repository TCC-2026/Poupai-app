import 'package:flutter/foundation.dart';
import '../models/limite_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/limit_notification.dart';

class LimitNotificationController extends ChangeNotifier {
  final List<LimitNotification> _notifications = [];

  List<LimitNotification> get notifications => List.unmodifiable(_notifications);
  
  List<LimitNotification> get unreadNotifications => 
      _notifications.where((n) => !n.isRead).toList();
      
  int get unreadCount => unreadNotifications.length;

  /// Monitora a capacidade dos limites e gera notificações se atingir 80% ou mais.
  void checkLimitsCapacity(List<LimiteModel> limites, List<TransactionModel> transacoes) {
    bool changed = false;
    for (final limite in limites) {
      if (limite.limitemax <= 0) continue;

      final parts = limite.periodo.split('-');
      if (parts.length != 2) continue;
      final periodoYear = int.tryParse(parts[0]) ?? 0;
      final periodoMonth = int.tryParse(parts[1]) ?? 0;
      if (periodoYear == 0 || periodoMonth == 0) continue;

      // Filtra despesas da mesma categoria e do mesmo período do limite
      final totalGasto = transacoes
          .where((t) =>
              t.type == TransactionType.expense &&
              t.category == limite.tipo &&
              t.date.year == periodoYear &&
              t.date.month == periodoMonth)
          .fold<double>(0.0, (sum, t) => sum + t.value);

      final percentualUso = totalGasto / limite.limitemax;

      if (percentualUso >= 0.8) {
        if (_generateAlertIfNotExists(limite, percentualUso)) {
          changed = true;
        }
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  bool _generateAlertIfNotExists(LimiteModel limite, double percentual) {
    // ID composto por limiteId + período: garante unicidade no loop síncrono
    // e evita suprimir alertas de meses diferentes para o mesmo limite
    final notifId = '${limite.id}_${limite.periodo}';
    final hasAlreadyAlerted = _notifications.any((n) => n.id == notifId);

    if (!hasAlreadyAlerted) {
      final percentageText = (percentual * 100).toStringAsFixed(0);

      _notifications.insert(0,
        LimitNotification(
          id: notifId,
          limiteId: limite.id,
          title: 'Atenção ao Limite!',
          message: 'Você já atingiu $percentageText% do seu limite de ${limite.tipo}.',
          createdAt: DateTime.now(),
        ),
      );
      return true;
    }
    return false;
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }
}
