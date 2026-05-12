import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/limite_model.dart';

class LimiteComGasto {
  final LimiteModel limite;
  final double gastoAtual;

  LimiteComGasto({required this.limite, required this.gastoAtual});
}

class LimitesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? '';

  CollectionReference get _limitesRef =>
      _firestore.collection('users').doc(_userId).collection('limites');

  CollectionReference get _transacoesRef =>
      _firestore.collection('users').doc(_userId).collection('transacoes');

  // Helper para formatar o período
  String _formatPeriodo(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  Future<void> saveLimite(LimiteModel limite) async {
    if (_userId.isEmpty) throw Exception('Usuário não autenticado');
    
    // Busca por tipo e período (YYYY-MM)
    final query = await _limitesRef
        .where('tipo', isEqualTo: limite.tipo)
        .where('periodo', isEqualTo: limite.periodo)
        .get();
    
    if (query.docs.isNotEmpty) {
      await _limitesRef.doc(query.docs.first.id).update(limite.toMap());
    } else {
      await _limitesRef.add(limite.toMap());
    }
  }

  Stream<List<LimiteComGasto>> getLimitesComGasto({DateTime? targetMonth}) {
    if (_userId.isEmpty) return Stream.value([]);

    final date = targetMonth ?? DateTime.now();
    final periodoAlvo = _formatPeriodo(date);
    
    final firstDayOfMonth = DateTime(date.year, date.month, 1);
    final lastDayOfMonth = DateTime(date.year, date.month + 1, 0, 23, 59, 59);
    
    final firstDayStr = firstDayOfMonth.toIso8601String();
    final lastDayStr = lastDayOfMonth.toIso8601String();

    // Stream de limites para o período específico
    final limitesStream = _limitesRef
        .where('periodo', isEqualTo: periodoAlvo)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LimiteModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());

    // Stream de transações (snapshots para reatividade)
    final transacoesStream = _transacoesRef.snapshots();

    // Combina ambos os streams de forma segura e reativa
    return _combineLatest(limitesStream, transacoesStream).map((data) {
      final List<LimiteModel> limites = data['limites'];
      final QuerySnapshot transacoesSnapshot = data['transacoes'];
      
      final Map<String, double> gastosPorCategoria = {};
      for (var doc in transacoesSnapshot.docs) {
        final dataDoc = doc.data() as Map<String, dynamic>;
        
        final type = dataDoc['type'] as String? ?? '';
        final dateStr = dataDoc['date'] as String? ?? '';
        final categoria = dataDoc['category'] as String? ?? '';
        final valor = (dataDoc['value'] as num? ?? 0.0).toDouble();

        // Filtro em memória pelo intervalo do mês
        if (type == 'expense' && 
            dateStr.compareTo(firstDayStr) >= 0 && 
            dateStr.compareTo(lastDayStr) <= 0) {
          gastosPorCategoria[categoria] = (gastosPorCategoria[categoria] ?? 0.0) + valor;
        }
      }

      return limites.map((limite) {
        return LimiteComGasto(
          limite: limite,
          gastoAtual: gastosPorCategoria[limite.tipo] ?? 0.0,
        );
      }).toList();
    });
  }

  Future<void> clonarLimitesMesAnterior(DateTime target) async {
    final prevDate = DateTime(target.year, target.month - 1);
    final periodoAnterior = _formatPeriodo(prevDate);
    final periodoAtual = _formatPeriodo(target);
    
    final prevSnapshot = await _limitesRef
        .where('periodo', isEqualTo: periodoAnterior)
        .get();
        
    final currentSnapshot = await _limitesRef
        .where('periodo', isEqualTo: periodoAtual)
        .get();
        
    final existingCategories = currentSnapshot.docs
        .map((d) => (d.data() as Map<String, dynamic>)['tipo'])
        .toSet();

    for (var doc in prevSnapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (!existingCategories.contains(data['tipo'])) {
        final novoLimite = LimiteModel(
          id: '',
          limitemax: (data['limitemax'] as num).toDouble(),
          tipo: data['tipo'],
          periodo: periodoAtual,
        );
        await saveLimite(novoLimite);
      }
    }
  }

  Stream<Map<String, dynamic>> _combineLatest(
    Stream<List<LimiteModel>> stream1,
    Stream<QuerySnapshot> stream2,
  ) {
    final controller = StreamController<Map<String, dynamic>>();
    List<LimiteModel>? lastLimites;
    QuerySnapshot? lastTransacoes;
    StreamSubscription? sub1;
    StreamSubscription? sub2;

    void update() {
      if (lastLimites != null && lastTransacoes != null && !controller.isClosed) {
        controller.add({
          'limites': lastLimites,
          'transacoes': lastTransacoes,
        });
      }
    }

    sub1 = stream1.listen(
      (val) { lastLimites = val; update(); },
      onError: controller.addError,
      onDone: () { if (sub2 == null) controller.close(); },
    );

    sub2 = stream2.listen(
      (val) { lastTransacoes = val; update(); },
      onError: controller.addError,
      onDone: () { if (sub1 == null) controller.close(); },
    );

    controller.onCancel = () {
      sub1?.cancel();
      sub2?.cancel();
    };

    return controller.stream;
  }

  Future<double> getGastoMensalPorCategoria(String categoria) async {
    if (_userId.isEmpty) return 0.0;
    
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    
    final snapshot = await _transacoesRef
        .where('type', isEqualTo: 'expense')
        .where('category', isEqualTo: categoria)
        .where('date', isGreaterThanOrEqualTo: firstDayOfMonth.toIso8601String())
        .get();
        
    double total = 0;
    for (var doc in snapshot.docs) {
      total += (doc.data() as Map<String, dynamic>)['value'] ?? 0.0;
    }
    return total;
  }

  Future<void> deleteLimite(String id) async {
    await _limitesRef.doc(id).delete();
  }
}
