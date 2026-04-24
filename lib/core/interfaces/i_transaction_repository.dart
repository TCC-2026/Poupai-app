import '../../features/transactions/models/transaction_model.dart';

abstract class ITransactionRepository {
  Future<void> addTransaction(TransactionModel transaction);
  Stream<List<TransactionModel>> getCombinedTransactions();
}
