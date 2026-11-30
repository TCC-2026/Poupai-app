import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/features/limits/utils/limit_alert_rules.dart';

// NumberFormat usa espaço não separável entre "R$" e o número.
String _brl(String text) => text.replaceAll(' ', ' ');

void main() {
  group('decideLimitAlert', () {
    test('abaixo de 50% não alerta', () {
      final d = decideLimitAlert(spent: 49.99, limit: 100, lastSpent: 0);
      expect(d.alert, isFalse);
      expect(d.lastSpent, 0);
    });

    test('a partir de 50% alerta e guarda o gasto', () {
      final d = decideLimitAlert(spent: 50, limit: 100, lastSpent: 0);
      expect(d.alert, isTrue);
      expect(d.lastSpent, 50);
    });

    test('cada aumento depois de 50% gera novo alerta', () {
      expect(
        decideLimitAlert(spent: 63, limit: 100, lastSpent: 50).alert,
        isTrue,
      );
      expect(
        decideLimitAlert(spent: 120, limit: 100, lastSpent: 63).alert,
        isTrue,
      );
    });

    test('mesmo gasto não repete o alerta', () {
      final d = decideLimitAlert(spent: 63, limit: 100, lastSpent: 63);
      expect(d.alert, isFalse);
      expect(d.lastSpent, 63);
    });

    test('gasto que cai rebaixa a referência e volta a alertar ao subir', () {
      final caiu = decideLimitAlert(spent: 40, limit: 100, lastSpent: 63);
      expect(caiu.alert, isFalse);
      expect(caiu.lastSpent, 40);
      expect(
        decideLimitAlert(spent: 55, limit: 100, lastSpent: 40).alert,
        isTrue,
      );
    });

    test('compara em centavos', () {
      expect(
        decideLimitAlert(spent: 0.1 + 0.2, limit: 0.6, lastSpent: 0.3).alert,
        isFalse,
      );
      expect(
        decideLimitAlert(spent: 0.1 + 0.2, limit: 0.6, lastSpent: 0).alert,
        isTrue,
      );
    });
  });

  group('buildLimitAlertText', () {
    test('abaixo de 100%: % usado, valor e % que faltam', () {
      final t = buildLimitAlertText(
        category: 'Alimentação',
        spent: 252,
        limit: 400,
      );
      expect(t.title, 'Limite de Alimentação: 63% usado');
      expect(
        _brl(t.body),
        'Você já usou 63% do limite de Alimentação. Restam R\$ 148,00 (37%).',
      );
    });

    test('arredonda o % usado para baixo, sem erro de ponto flutuante', () {
      expect(
        buildLimitAlertText(category: 'Lazer', spent: 0.58, limit: 1).title,
        'Limite de Lazer: 58% usado',
      );
      expect(
        buildLimitAlertText(category: 'Lazer', spent: 99.99, limit: 100).title,
        'Limite de Lazer: 99% usado',
      );
    });

    test('exatamente no limite', () {
      final t = buildLimitAlertText(
        category: 'Alimentação',
        spent: 400,
        limit: 400,
      );
      expect(t.title, 'Limite de Alimentação atingido');
      expect(t.body, 'Você usou 100% do limite de Alimentação.');
    });

    test('acima do limite', () {
      final t = buildLimitAlertText(
        category: 'Alimentação',
        spent: 448,
        limit: 400,
      );
      expect(t.title, 'Limite de Alimentação ultrapassado');
      expect(
        _brl(t.body),
        'Você passou R\$ 48,00 do limite de Alimentação (usou 112%).',
      );
    });
  });
}
