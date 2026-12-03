import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import 'package:controle_financeiro/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/categories/data/repositories/category_repository_impl.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  late AppDatabase database;
  late AccountRepositoryImpl accountRepository;
  late CategoryRepositoryImpl categoryRepository;
  late TransactionRepositoryImpl transactionRepository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    accountRepository = AccountRepositoryImpl(database);
    categoryRepository = CategoryRepositoryImpl(database);
    transactionRepository = TransactionRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('Transactions and Account balance update test', () async {
    const userId = 'user-uuid-1';
    final now = DateTime.now();

    // 1. Create account with initial balance R$ 1.000,00 (100000 centavos)
    final account = Account(
      id: 'acc-1',
      userId: userId,
      name: 'Conta Corrente',
      type: AccountType.checking,
      initialBalance: 100000,
      currentBalance: 100000,
      createdAt: now,
      updatedAt: now,
    );
    await accountRepository.createAccount(account);

    // 2. Get default categories
    await categoryRepository.seedDefaultCategoriesIfNeeded(userId);
    final categories = await categoryRepository.getCategories(userId);
    expect(categories, isNotEmpty);
    final expenseCat = categories.firstWhere((c) => c.type == TransactionType.expense);

    // 3. Create paid expense of R$ 150,00 (15000 centavos)
    const expenseAmount = 15000;
    final tx = TransactionEntity(
      id: 'tx-1',
      userId: userId,
      accountId: 'acc-1',
      categoryId: expenseCat.id,
      type: TransactionType.expense,
      amount: expenseAmount,
      description: 'Supermercado',
      competenceDate: now,
      status: TransactionStatus.paid,
      createdAt: now,
      updatedAt: now,
    );

    final newBalance = account.currentBalance - expenseAmount;
    await transactionRepository.createTransaction(tx, accountNewBalance: newBalance);

    // 4. Verify account balance updated
    final updatedAccount = await accountRepository.getAccountById('acc-1');
    expect(updatedAccount!.currentBalance, 85000); // R$ 850,00

    // 5. Verify transaction stored
    final txs = await transactionRepository.getTransactions(userId);
    expect(txs.length, 1);
    expect(txs[0].amount, expenseAmount);
    expect(txs[0].status, TransactionStatus.paid);
  });
}
