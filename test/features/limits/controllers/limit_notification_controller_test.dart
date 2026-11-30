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

  test('gera alerta com o % exato ao passar de 50%', () async {
    final controller = LimitNotificationController();

    await controller.checkLimitsCapacity([_limite], [_tx(63)]);

    expect(controller.notifications, hasLength(1));
    final notification = controller.notifications.first;
    expect(notification.limiteId, 'l1');
    expect(notification.title, 'Limite de Alimentação: 63% usado');
    expect(notification.message, contains('Restam'));
    expect(notification.message, contains('(37%)'));
  });

  test('cada nova despesa acima de 50% gera um novo alerta', () async {
    final controller = LimitNotificationController();
    final transacoes = [_tx(55)];

    await controller.checkLimitsCapacity([_limite], transacoes);
    transacoes.add(_tx(10));
    await controller.checkLimitsCapacity([_limite], transacoes);
    transacoes.add(_tx(50));
    await controller.checkLimitsCapacity([_limite], transacoes);

    expect(controller.notifications.map((n) => n.title).toList(), [
      'Limite de Alimentação ultrapassado',
      'Limite de Alimentação: 65% usado',
      'Limite de Alimentação: 55% usado',
    ]);
    expect(controller.unreadCount, 3);
    expect(controller.notifications.map((n) => n.id).toSet(), hasLength(3));
  });

  test('não gera alerta abaixo de 50%', () async {
    final controller = LimitNotificationController();

    await controller.checkLimitsCapacity([_limite], [_tx(49.99)]);

    expect(controller.notifications, isEmpty);
  });

  test('não repete o alerta se o gasto não mudou', () async {
    final controller = LimitNotificationController();
    final transacoes = [_tx(50)];

    await controller.checkLimitsCapacity([_limite], transacoes);
    await controller.checkLimitsCapacity([_limite], transacoes);

    expect(controller.notifications, hasLength(1));
  });

  test('depois de excluir uma despesa, volta a alertar quando o gasto sobe',
      () async {
    final controller = LimitNotificationController();
    final mercado = _tx(40);
    final farmacia = _tx(20);

    await controller.checkLimitsCapacity([_limite], [mercado, farmacia]); // 60%
    await controller.checkLimitsCapacity([_limite], [mercado]); // 40%, sem alerta
    expect(controller.notifications, hasLength(1));

    await controller.checkLimitsCapacity([_limite], [mercado, _tx(15)]); // 55%
    expect(controller.notifications, hasLength(2));
    expect(controller.notifications.first.title,
        'Limite de Alimentação: 55% usado');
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

    controller.markAsRead(controller.notifications.first.id);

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
    final transacoes = [_tx(60)];
    final primeiro = LimitNotificationController();
    await primeiro.checkLimitsCapacity([_limite], transacoes);
    transacoes.add(_tx(30));
    await primeiro.checkLimitsCapacity([_limite], transacoes);
    primeiro.markAsRead(primeiro.notifications.last.id);
    await _flush();

    final novo = LimitNotificationController();
    await novo.checkLimitsCapacity([], []);

    expect(novo.notifications, hasLength(2));
    expect(novo.unreadCount, 1);

    // O último gasto alertado também foi restaurado: não repete.
    await novo.checkLimitsCapacity([_limite], transacoes);
    expect(novo.notifications, hasLength(2));
  });

  test('descarta o estado antigo dos níveis 50/80/100', () async {
    SharedPreferences.setMockInitialValues({
      'limit_logical_alerts': ['l1_2026-11_50'],
    });
    final controller = LimitNotificationController();

    await controller.checkLimitsCapacity([_limite], [_tx(63)]);

    expect(controller.notifications, hasLength(1));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('limit_logical_alerts'), isFalse);
  });
}
