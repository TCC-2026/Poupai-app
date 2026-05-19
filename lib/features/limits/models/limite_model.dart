class LimiteModel {
  final String id;
  final double limitemax;
  final String tipo; // Categoria da despesa
  final String periodo; // Formato "YYYY-MM"

  LimiteModel({
    required this.id,
    required this.limitemax,
    required this.tipo,
    required this.periodo,
  });

  Map<String, dynamic> toMap() {
    return {
      'limitemax': limitemax,
      'tipo': tipo,
      'periodo': periodo,
    };
  }

  factory LimiteModel.fromMap(Map<String, dynamic> map, String id) {
    return LimiteModel(
      id: id,
      limitemax: (map['limitemax'] as num).toDouble(),
      tipo: map['tipo'] as String? ?? '',
      periodo: map['periodo'] as String? ?? '',
    );
  }
}
