import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/features/limits/controllers/limit_notification_controller.dart';
import 'package:poupai/features/limits/models/limite_model.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _limite = LimiteModel(
  id: 'l1',
  limitemax: 100,
  tipo: 'Alimentação',
  periodo: '2026-11',
);

var _seq = 0;

TransactionModel _tx(
  double value, {
  String category = 'Alimentação',
  DateTime? date,
  TransactionType type = TransactionType.expense,
}) {
  _seq++;
  return TransactionModel(
    id: 'tx-$_seq',
    title: 'Lançamento $_seq',
    value: value,
    date: date ?? DateTime(2026, 11, 15),
    category: category,
    type: type,
  );
}

/// `_persistState` não é aguardado pelo controller; deixa a fila de
/// microtasks esvaziar antes de recriar o controller.
Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('gera alerta de 50% ao atingir metade do limite', () async {
    final controller = LimitNotificationController();

    await controller.checkLimitsCapacity([_limite], [_tx(50)]);

    expect(controller.notifications, hasLength(1));
    final notification = controller.notifications.first;
    expect(notification.id, 'l1_2026-11_50');
    expect(notification.limiteId, 'l1');
    expect(notification.message, contains('50%'));
    expect(notification.message, contains('Alimentação'));
  });

  test('gera 50, 80 e 100 quando o gasto passa do limite', () async {
    final controller = LimitNotificationController();

    await controller.checkLimitsCapacity([_limite], [_tx(70), _tx(50)]);

    expect(
      controller.notifications.map((n) => n.id).toSet(),
      {'l1_2026-11_50', 'l1_2026-11_80', 'l1_2026-11_100'},
    );
    expect(controller.unreadCount, 3);
  });

  test('não gera alerta abaixo de 50%', () async {
    final controller = LimitNotificationController();

    await controller.checkLimitsCapacity([_limite], [_tx(49.99)]);

    expect(controller.notifications, isEmpty);
  });

  test('não duplica o mesmo nível em chamadas repetidas', () async {
    final controller = LimitNotificationController();
    final transacoes = [_tx(50)];

    await controller.checkLimitsCapacity([_limite], transacoes);
    await controller.checkLimitsCapacity([_limite], transacoes);

    expect(controller.notifications, hasLength(1));
  });

  test('ignora transações de outra categoria, de outro mês e receitas',
      () async {
    final controller = LimitNotificationController();

    await controller.checkLimitsCapacity([
      _limite
    ], [
      _tx(100, category: 'Transporte'),
      _tx(100, date: DateTime(2026, 10, 15)),
      _tx(100, type: TransactionType.income),
    ]);

    expect(controller.notifications, isEmpty);
  });

  test('ignora limite com limitemax zero ou periodo inválido', () async {
    final controller = LimitNotificationController();

    await controller.checkLimitsCapacity([
      LimiteModel(id: 'zero', limitemax: 0, tipo: 'Alimentação', periodo: '2026-11'),
      LimiteModel(id: 'ruim', limitemax: 100, tipo: 'Alimentação', periodo: 'novembro'),
    ], [
      _tx(500),
    ]);

    expect(controller.notifications, isEmpty);
  });

  test('markAsRead reduz o contador', () async {
    final controller = LimitNotificationController();
    await controller.checkLimitsCapacity([_limite], [_tx(50)]);

    controller.markAsRead('l1_2026-11_50');

    expect(controller.unreadCount, 0);
    expect(controller.notifications.first.isRead, isTrue);
    expect(() => controller.markAsRead('inexistente'), returnsNormally);
  });

  test('clearNotifications apaga o histórico sem redisparar alertas', () async {
    final controller = LimitNotificationController();
    final transacoes = [_tx(50)];
    await controller.checkLimitsCapacity([_limite], transacoes);

    await controller.clearNotifications();
    expect(controller.notifications, isEmpty);

    await controller.checkLimitsCapacity([_limite], transacoes);
    expect(controller.notifications, isEmpty);
  });

  test('restaura o estado ao recriar o controller', () async {
    final transacoes = [_tx(120)];
    final primeiro = LimitNotificationController();
    await primeiro.checkLimitsCapacity([_limite], transacoes);
    primeiro.markAsRead('l1_2026-11_50');
    await _flush();

    final novo = LimitNotificationController();
    await novo.checkLimitsCapacity([], []);

    expect(novo.notifications, hasLength(3));
    expect(novo.unreadCount, 2);

    await novo.checkLimitsCapacity([_limite], transacoes);
    expect(novo.notifications, hasLength(3));
  });
}
