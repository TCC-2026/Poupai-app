import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/core/interfaces/i_transaction_repository.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';

class _FakeRepo implements ITransactionRepository {
  @override
  Future<void> addTransaction(TransactionModel transaction) async {}

  @override
  Stream<List<TransactionModel>> getCombinedTransactions() => Stream.value([]);

  @override
  Future<void> updateTransaction(String id, TransactionModel transaction) async {}

  @override
  Future<void> deleteTransaction(String id) async {}
}

void main() {
  final tx = TransactionModel(
    id: 'test-id',
    titulo: 'Teste',
    value: 1.0,
    date: DateTime(2026, 5, 21),
    category: 'Outros',
    type: TransactionType.expense,
  );

  test('updateTransaction é chamável via ITransactionRepository', () async {
    final ITransactionRepository repo = _FakeRepo();
    await expectLater(repo.updateTransaction('test-id', tx), completes);
  });

  test('deleteTransaction é chamável via ITransactionRepository', () async {
    final ITransactionRepository repo = _FakeRepo();
    await expectLater(repo.deleteTransaction('test-id'), completes);
  });
}
