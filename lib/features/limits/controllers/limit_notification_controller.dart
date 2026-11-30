import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/limite_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/limit_notification.dart';
import '../utils/limit_alert_rules.dart';

/// Alertas de limite do sino (in-app). A partir de 50% do limite, cada
/// aumento do gasto da categoria no mês gera um aviso com o % exato usado e o
/// que falta (regras em `limit_alert_rules.dart`, iguais às do push).
class LimitNotificationController extends ChangeNotifier {
  static const _notificationsKey = 'limit_notifications';
  static const _lastSpentKey = 'limit_last_alerted_spent';

  /// Chave dos alertas fixos 50/80/100 (versão anterior). Apagada ao carregar.
  static const _legacyLogicalAlertsKey = 'limit_logical_alerts';

  final List<LimitNotification> _notifications = [];

  /// Último gasto alertado por `'${limiteId}_${periodo}'`.
  final Map<String, double> _lastSpent = {};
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
    var stateChanged = false;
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

      final key = '${limite.id}_${limite.periodo}';
      final lastSpent = _lastSpent[key] ?? 0;
      final decision = decideLimitAlert(
        spent: totalGasto,
        limit: limite.limitemax,
        lastSpent: lastSpent,
      );
      if (decision.lastSpent != lastSpent) {
        _lastSpent[key] = decision.lastSpent;
        stateChanged = true;
      }
      if (decision.alert) {
        _addAlert(limite, totalGasto);
        changed = true;
      }
    }
    if (stateChanged || changed) _persistState();
    if (changed) notifyListeners();
  }

  void _addAlert(LimiteModel limite, double spent) {
    final text = buildLimitAlertText(
      category: limite.tipo,
      spent: spent,
      limit: limite.limitemax,
    );
    final now = DateTime.now();
    _notifications.insert(
      0,
      LimitNotification(
        // Único por alerta: o mesmo limite gera vários avisos no mês.
        id: '${limite.id}_${limite.periodo}_${now.microsecondsSinceEpoch}_${_notifications.length}',
        limiteId: limite.id,
        title: text.title,
        message: text.body,
        createdAt: now,
      ),
    );
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index].isRead = true;
    _persistState();
    notifyListeners();
  }

  /// Apaga apenas o histórico visual. Não esquece o último gasto alertado,
  /// então os alertas não se repetem.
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

    final encodedLastSpent = prefs.getString(_lastSpentKey);
    if (encodedLastSpent != null) {
      try {
        final map = Map<String, dynamic>.from(jsonDecode(encodedLastSpent) as Map);
        map.forEach((key, value) {
          if (value is num) _lastSpent[key] = value.toDouble();
        });
      } catch (_) {}
    }
    await prefs.remove(_legacyLogicalAlertsKey);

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
    await prefs.setString(_lastSpentKey, jsonEncode(_lastSpent));
  }
}
