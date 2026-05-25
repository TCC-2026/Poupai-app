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

      // Filtra as despesas vinculadas à mesma categoria do limite
      // Nota: No TransactionModel o campo é 'category', no LimiteModel é 'tipo'
      final totalGasto = transacoes
          .where((t) => t.type == TransactionType.expense && t.category == limite.tipo)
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
    final hasAlreadyAlerted = _notifications.any((n) => n.limiteId == limite.id);
    
    if (!hasAlreadyAlerted) {
      final percentageText = (percentual * 100).toStringAsFixed(0);
      
      _notifications.insert(0, 
        LimitNotification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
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
