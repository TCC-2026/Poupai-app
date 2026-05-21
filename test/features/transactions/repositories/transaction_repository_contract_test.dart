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
  test('ITransactionRepository expõe updateTransaction e deleteTransaction', () {
    final repo = _FakeRepo();
    expect(repo, isA<ITransactionRepository>());
  });
}
