import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../models/transaction_model.dart';
import '../../../core/interfaces/i_transaction_repository.dart';

class TransactionRepository implements ITransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? '';

  CollectionReference get _receitasRef =>
      _firestore.collection('users').doc(_userId).collection('receitas');

  CollectionReference get _despesasRef =>
      _firestore.collection('users').doc(_userId).collection('despesas');

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    if (_userId.isEmpty) throw Exception('Usuário não autenticado');
    
    final ref = transaction.type == TransactionType.income ? _receitasRef : _despesasRef;
    await ref.add(transaction.toMap());
  }

  @override
  Stream<List<TransactionModel>> getCombinedTransactions() {
    if (_userId.isEmpty) return Stream.value([]);

    final controller = StreamController<List<TransactionModel>>();
    List<TransactionModel> incomes = [];
    List<TransactionModel> expenses = [];

    void emitMerged() {
      final merged = [...incomes, ...expenses];
      merged.sort((a, b) => b.date.compareTo(a.date));
      if (!controller.isClosed) {
        controller.add(merged);
      }
    }

    final incomeSub = _receitasRef.snapshots().listen((snapshot) {
      incomes = snapshot.docs.map((doc) => TransactionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
      emitMerged();
    });

    final expenseSub = _despesasRef.snapshots().listen((snapshot) {
      expenses = snapshot.docs.map((doc) => TransactionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
      emitMerged();
    });

    controller.onCancel = () {
      incomeSub.cancel();
      expenseSub.cancel();
      controller.close();
    };

    return controller.stream;
  }
}
