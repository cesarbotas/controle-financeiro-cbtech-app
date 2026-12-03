import 'package:drift/drift.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import '../../../categories/domain/entities/category.dart';

class TransactionRepositoryImpl implements ITransactionRepository {
  final AppDatabase _db;

  TransactionRepositoryImpl(this._db);

  @override
  Future<List<TransactionEntity>> getTransactions(String userId) async {
    final query = _db.select(_db.transactions)
      ..where((t) => t.userId.equals(userId))
      ..orderBy([(t) => OrderingTerm.desc(t.competenceDate)]);
    final rows = await query.get();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<void> createTransaction(TransactionEntity transaction, {int? accountNewBalance}) async {
    await _db.transaction(() async {
      await _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              id: transaction.id,
              userId: transaction.userId,
              accountId: transaction.accountId,
              categoryId: transaction.categoryId,
              subcategoryId: Value(transaction.subcategoryId),
              type: transaction.type.name,
              amount: transaction.amount,
              description: transaction.description,
              competenceDate: transaction.competenceDate,
              dueDate: Value(transaction.dueDate),
              paymentDate: Value(transaction.paymentDate),
              status: transaction.status.name,
              expenseType: Value(transaction.expenseType?.name),
              installmentNumber: Value(transaction.installmentNumber),
              totalInstallments: Value(transaction.totalInstallments),
              notes: Value(transaction.notes),
              createdAt: transaction.createdAt,
              updatedAt: transaction.updatedAt,
            ),
          );

      if (accountNewBalance != null) {
        await (_db.update(_db.accounts)..where((t) => t.id.equals(transaction.accountId)))
            .write(AccountsCompanion(
          currentBalance: Value(accountNewBalance),
          updatedAt: Value(DateTime.now()),
        ));
      }
    });
  }

  @override
  Future<void> updateTransaction(TransactionEntity transaction, {int? accountNewBalance}) async {
    await _db.transaction(() async {
      await (_db.update(_db.transactions)..where((t) => t.id.equals(transaction.id)))
          .write(
        TransactionsCompanion(
          accountId: Value(transaction.accountId),
          categoryId: Value(transaction.categoryId),
          subcategoryId: Value(transaction.subcategoryId),
          type: Value(transaction.type.name),
          amount: Value(transaction.amount),
          description: Value(transaction.description),
          competenceDate: Value(transaction.competenceDate),
          dueDate: Value(transaction.dueDate),
          paymentDate: Value(transaction.paymentDate),
          status: Value(transaction.status.name),
          expenseType: Value(transaction.expenseType?.name),
          installmentNumber: Value(transaction.installmentNumber),
          totalInstallments: Value(transaction.totalInstallments),
          notes: Value(transaction.notes),
          updatedAt: Value(DateTime.now()),
        ),
      );

      if (accountNewBalance != null) {
        await (_db.update(_db.accounts)..where((t) => t.id.equals(transaction.accountId)))
            .write(AccountsCompanion(
          currentBalance: Value(accountNewBalance),
          updatedAt: Value(DateTime.now()),
        ));
      }
    });
  }

  @override
  Future<void> deleteTransaction(String id, {required String accountId, required int reversalAmount, required bool wasPaid}) async {
    await _db.transaction(() async {
      await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();

      if (wasPaid) {
        // Reverse balance change
        final accountRow = await (_db.select(_db.accounts)..where((t) => t.id.equals(accountId))).getSingle();
        final newBalance = accountRow.currentBalance + reversalAmount;
        await (_db.update(_db.accounts)..where((t) => t.id.equals(accountId)))
            .write(AccountsCompanion(
          currentBalance: Value(newBalance),
          updatedAt: Value(DateTime.now()),
        ));
      }
    });
  }

  @override
  Future<void> markAsPaidOrReceived(String id, {required DateTime paymentDate, required int accountNewBalance}) async {
    // Implementation for marking as paid/received
    final row = await (_db.select(_db.transactions)..where((t) => t.id.equals(id))).getSingle();
    await _db.transaction(() async {
      await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          status: const Value('paid'),
          paymentDate: Value(paymentDate),
          updatedAt: Value(DateTime.now()),
        ),
      );

      await (_db.update(_db.accounts)..where((t) => t.id.equals(row.accountId)))
          .write(AccountsCompanion(
        currentBalance: Value(accountNewBalance),
        updatedAt: Value(DateTime.now()),
      ));
    });
  }

  TransactionEntity _mapRowToEntity(TransactionData row) {
    return TransactionEntity(
      id: row.id,
      userId: row.userId,
      accountId: row.accountId,
      categoryId: row.categoryId,
      subcategoryId: row.subcategoryId,
      type: row.type == 'income' ? TransactionType.income : TransactionType.expense,
      amount: row.amount,
      description: row.description,
      competenceDate: row.competenceDate,
      dueDate: row.dueDate,
      paymentDate: row.paymentDate,
      status: row.status == 'paid' ? TransactionStatus.paid : TransactionStatus.pending,
      expenseType: row.expenseType == 'fixed'
          ? ExpenseType.fixed
          : (row.expenseType == 'variable' ? ExpenseType.variable : null),
      installmentNumber: row.installmentNumber,
      totalInstallments: row.totalInstallments,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
