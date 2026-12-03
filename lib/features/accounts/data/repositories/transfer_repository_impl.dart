import 'package:drift/drift.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import '../../domain/entities/transfer.dart';
import '../../domain/repositories/i_transfer_repository.dart';

class TransferRepositoryImpl implements ITransferRepository {
  final AppDatabase _db;

  TransferRepositoryImpl(this._db);

  @override
  Future<List<Transfer>> getTransfers(String userId) async {
    final query = _db.select(_db.transfers)
      ..where((t) => t.userId.equals(userId))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    final rows = await query.get();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<void> createTransfer(Transfer transfer, {required int fromNewBalance, required int toNewBalance}) async {
    await _db.transaction(() async {
      // 1. Insert transfer
      await _db.into(_db.transfers).insert(
            TransfersCompanion.insert(
              id: transfer.id,
              userId: transfer.userId,
              fromAccountId: transfer.fromAccountId,
              toAccountId: transfer.toAccountId,
              amount: transfer.amount,
              date: transfer.date,
              description: Value(transfer.description),
              createdAt: transfer.createdAt,
            ),
          );

      // 2. Update origin account balance
      await (_db.update(_db.accounts)..where((t) => t.id.equals(transfer.fromAccountId)))
          .write(AccountsCompanion(
        currentBalance: Value(fromNewBalance),
        updatedAt: Value(DateTime.now()),
      ));

      // 3. Update destination account balance
      await (_db.update(_db.accounts)..where((t) => t.id.equals(transfer.toAccountId)))
          .write(AccountsCompanion(
        currentBalance: Value(toNewBalance),
        updatedAt: Value(DateTime.now()),
      ));
    });
  }

  Transfer _mapRowToEntity(TransferData row) {
    return Transfer(
      id: row.id,
      userId: row.userId,
      fromAccountId: row.fromAccountId,
      toAccountId: row.toAccountId,
      amount: row.amount,
      date: row.date,
      description: row.description,
      createdAt: row.createdAt,
    );
  }
}
