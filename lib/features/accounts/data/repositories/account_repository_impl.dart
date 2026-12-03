import 'package:drift/drift.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/i_account_repository.dart';

class AccountRepositoryImpl implements IAccountRepository {
  final AppDatabase _db;

  AccountRepositoryImpl(this._db);

  @override
  Future<List<Account>> getAccounts(String userId) async {
    final query = _db.select(_db.accounts)
      ..where((t) => t.userId.equals(userId));
    final rows = await query.get();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<Account?> getAccountById(String id) async {
    final query = _db.select(_db.accounts)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapRowToEntity(row);
  }

  @override
  Future<void> createAccount(Account account) async {
    await _db.into(_db.accounts).insert(
          AccountsCompanion.insert(
            id: account.id,
            userId: account.userId,
            name: account.name,
            type: account.type.name,
            institution: Value(account.institution),
            initialBalance: Value(account.initialBalance),
            currentBalance: Value(account.currentBalance),
            status: Value(account.status.name),
            colorHex: Value(account.colorHex),
            notes: Value(account.notes),
            createdAt: account.createdAt,
            updatedAt: account.updatedAt,
          ),
        );
  }

  @override
  Future<void> updateAccount(Account account) async {
    await (_db.update(_db.accounts)..where((t) => t.id.equals(account.id)))
        .write(
      AccountsCompanion(
        name: Value(account.name),
        type: Value(account.type.name),
        institution: Value(account.institution),
        currentBalance: Value(account.currentBalance),
        status: Value(account.status.name),
        colorHex: Value(account.colorHex),
        notes: Value(account.notes),
        updatedAt: Value(account.updatedAt),
      ),
    );
  }

  @override
  Future<void> archiveAccount(String id) async {
    await (_db.update(_db.accounts)..where((t) => t.id.equals(id))).write(
      AccountsCompanion(
        status: const Value('archived'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> deleteAccount(String id) async {
    await (_db.delete(_db.accounts)..where((t) => t.id.equals(id))).go();
  }

  Account _mapRowToEntity(AccountData row) {
    return Account(
      id: row.id,
      userId: row.userId,
      name: row.name,
      type: Account.stringToType(row.type),
      institution: row.institution,
      initialBalance: row.initialBalance,
      currentBalance: row.currentBalance,
      status: row.status == 'archived' ? AccountStatus.archived : AccountStatus.active,
      colorHex: row.colorHex,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
