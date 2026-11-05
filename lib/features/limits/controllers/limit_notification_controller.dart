import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/limite_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/limit_notification.dart';

class LimitNotificationController extends ChangeNotifier {
  static const _notificationsKey = 'limit_notifications';
  static const _logicalAlertsKey = 'limit_logical_alerts';

  final List<LimitNotification> _notifications = [];
  final Set<String> _logicalAlerts = <String>{};
  late final Future<void> _initialization = _loadState();
  bool _isInitialized = false;

  List<LimitNotification> get notifications => List.unmodifiable(_notifications);
  List<LimitNotification> get unreadNotifications =>
      _notifications.where((item) => !item.isRead).toList();
  int get unreadCount => unreadNotifications.length;

  Future<void> checkLimitsCapacity(
    List<LimiteModel> limites,
    List<TransactionModel> transacoes,
  ) async {
    await _initialization;
    var changed = false;
    for (final limite in limites) {
      if (limite.limitemax <= 0) continue;
      final parts = limite.periodo.split('-');
      if (parts.length != 2) continue;
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      if (year == null || month == null) continue;

      final totalGasto = transacoes
          .where((transaction) =>
              transaction.type == TransactionType.expense &&
              transaction.category == limite.tipo &&
              transaction.date.year == year &&
              transaction.date.month == month)
          .fold<double>(0, (sum, transaction) => sum + transaction.value);
      final percentualUso = totalGasto / limite.limitemax;
      for (final level in const [50, 80, 100]) {
        if (percentualUso >= level / 100 &&
            _generateAlertIfNotExists(limite, level)) {
          changed = true;
        }
      }
    }
    if (changed) notifyListeners();
  }

  bool _generateAlertIfNotExists(LimiteModel limite, int level) {
    final alertId = '${limite.id}_${limite.periodo}_$level';
    if (_logicalAlerts.contains(alertId)) return false;
    _logicalAlerts.add(alertId);
    _notifications.insert(
      0,
      LimitNotification(
        id: alertId,
        limiteId: limite.id,
        title: 'Atenção ao Limite!',
        message: 'Você já atingiu $level% do seu limite de ${limite.tipo}.',
        createdAt: DateTime.now(),
      ),
    );
    _persistState();
    return true;
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index].isRead = true;
    _persistState();
    notifyListeners();
  }

  /// Apaga apenas o histórico visual. Não remove os alertas lógicos.
  Future<void> clearNotifications() async {
    await _initialization;
    _notifications.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notificationsKey);
    notifyListeners();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedNotifications = prefs.getStringList(_notificationsKey) ?? const [];
    for (final encoded in encodedNotifications) {
      try {
        _notifications.add(
          LimitNotification.fromMap(
            Map<String, dynamic>.from(jsonDecode(encoded) as Map),
          ),
        );
      } catch (_) {}
    }
    _logicalAlerts.addAll(prefs.getStringList(_logicalAlertsKey) ?? const []);
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _persistState() async {
    if (!_isInitialized) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _notificationsKey,
      _notifications.map((item) => jsonEncode(item.toMap())).toList(),
    );
    await prefs.setStringList(_logicalAlertsKey, _logicalAlerts.toList());
  }
}
