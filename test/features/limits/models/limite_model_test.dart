import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/features/limits/models/limite_model.dart';

void main() {
  group('LimiteModel', () {
    test('deve criar um LimiteModel do mapa corretamente', () {
      final map = {
        'limitemax': 500.0,
        'tipo': 'Alimentação',
        'periodo': '2026-05',
      };
      final limite = LimiteModel.fromMap(map, '123');

      expect(limite.id, '123');
      expect(limite.limitemax, 500.0);
      expect(limite.tipo, 'Alimentação');
      expect(limite.periodo, '2026-05');
    });

    test('deve converter LimiteModel para mapa corretamente', () {
      final limite = LimiteModel(
        id: '123',
        limitemax: 500.0,
        tipo: 'Alimentação',
        periodo: '2026-05',
      );
      final map = limite.toMap();

      expect(map['limitemax'], 500.0);
      expect(map['tipo'], 'Alimentação');
      expect(map['periodo'], '2026-05');
      expect(map.containsKey('id'), false);
    });
  });
}
