import '../entities/transaction_entity.dart';

abstract class ITransactionRepository {
  Future<List<TransactionEntity>> getTransactions(String userId);
  Future<void> createTransaction(TransactionEntity transaction, {int? accountNewBalance});
  Future<void> updateTransaction(TransactionEntity transaction, {int? accountNewBalance});
  Future<void> deleteTransaction(String id, {required String accountId, required int reversalAmount, required bool wasPaid});
  Future<void> markAsPaidOrReceived(String id, {required DateTime paymentDate, required int accountNewBalance});
}
