import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';
import '../../../core/interfaces/i_transaction_repository.dart';

class TransactionRepository implements ITransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? '';

  CollectionReference get _transacoesRef =>
      _firestore.collection('users').doc(_userId).collection('transacoes');

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    if (_userId.isEmpty) throw Exception('Usuário não autenticado');
    await _transacoesRef.add(transaction.toMap());
  }

  @override
  Stream<List<TransactionModel>> getCombinedTransactions() {
    if (_userId.isEmpty) return Stream.value([]);
    return _transacoesRef
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromMap(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  @override
  Future<void> updateTransaction(String id, TransactionModel transaction) async {
    if (_userId.isEmpty) throw Exception('Usuário não autenticado');
    await _transacoesRef.doc(id).update(transaction.toMap());
  }

  @override
  Future<void> deleteTransaction(String id) async {
    if (_userId.isEmpty) throw Exception('Usuário não autenticado');
    await _transacoesRef.doc(id).delete();
  }
}
