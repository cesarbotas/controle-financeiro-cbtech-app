import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import 'package:controle_financeiro/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:controle_financeiro/features/accounts/data/repositories/transfer_repository_impl.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/transfer.dart';

void main() {
  late AppDatabase database;
  late AccountRepositoryImpl accountRepository;
  late TransferRepositoryImpl transferRepository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    accountRepository = AccountRepositoryImpl(database);
    transferRepository = TransferRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('Accounts CRUD and Transfer test', () async {
    const userId = 'user-uuid-1';
    final now = DateTime.now();

    // 1. Create accounts
    final acc1 = Account(
      id: 'acc-1',
      userId: userId,
      name: 'Conta Corrente',
      type: AccountType.checking,
      initialBalance: 100000, // R$ 1.000,00
      currentBalance: 100000,
      createdAt: now,
      updatedAt: now,
    );

    final acc2 = Account(
      id: 'acc-2',
      userId: userId,
      name: 'Poupança',
      type: AccountType.savings,
      initialBalance: 50000, // R$ 500,00
      currentBalance: 50000,
      createdAt: now,
      updatedAt: now,
    );

    await accountRepository.createAccount(acc1);
    await accountRepository.createAccount(acc2);

    final accounts = await accountRepository.getAccounts(userId);
    expect(accounts.length, 2);

    // 2. Perform transfer of R$ 200,00 (20000 centavos) from acc1 to acc2
    const transferAmount = 20000;
    final transfer = Transfer(
      id: 'trans-1',
      userId: userId,
      fromAccountId: 'acc-1',
      toAccountId: 'acc-2',
      amount: transferAmount,
      date: now,
      description: 'Transferência teste',
      createdAt: now,
    );

    final updatedAcc1Balance = acc1.currentBalance - transferAmount;
    final updatedAcc2Balance = acc2.currentBalance + transferAmount;

    await transferRepository.createTransfer(
      transfer,
      fromNewBalance: updatedAcc1Balance,
      toNewBalance: updatedAcc2Balance,
    );

    // 3. Verify updated balances
    final fetchedAcc1 = await accountRepository.getAccountById('acc-1');
    final fetchedAcc2 = await accountRepository.getAccountById('acc-2');

    expect(fetchedAcc1!.currentBalance, 80000); // R$ 800,00
    expect(fetchedAcc2!.currentBalance, 70000); // R$ 700,00

    // 4. Verify transfer history
    final transfers = await transferRepository.getTransfers(userId);
    expect(transfers.length, 1);
    expect(transfers[0].amount, transferAmount);
    expect(transfers[0].fromAccountId, 'acc-1');
    expect(transfers[0].toAccountId, 'acc-2');
  });
}
