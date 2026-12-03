import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import 'package:controle_financeiro/features/authentication/data/repositories/user_repository_impl.dart';
import 'package:controle_financeiro/features/authentication/domain/entities/user_profile.dart';
import 'package:controle_financeiro/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:controle_financeiro/features/accounts/data/repositories/transfer_repository_impl.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/transfer.dart';
import 'package:controle_financeiro/features/categories/data/repositories/category_repository_impl.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction_entity.dart';
import 'package:controle_financeiro/features/credit_cards/data/repositories/credit_card_repository_impl.dart';
import 'package:controle_financeiro/features/credit_cards/data/repositories/invoice_repository_impl.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/credit_card.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/invoice.dart';
import 'package:controle_financeiro/features/backup/data/services/backup_service.dart';

void main() {
  test('End-to-End Integration Test (Fases 1 a 6 sem mocks)', () async {
    // 1. Setup real in-memory database
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final userRepository = UserRepositoryImpl(db);
    final accountRepository = AccountRepositoryImpl(db);
    final transferRepository = TransferRepositoryImpl(db);
    final categoryRepository = CategoryRepositoryImpl(db);
    final transactionRepository = TransactionRepositoryImpl(db);
    final cardRepository = CreditCardRepositoryImpl(db);
    final invoiceRepository = InvoiceRepositoryImpl(db);
    final backupService = BackupService(db);

    const userId = 'user-e2e-uuid';
    final now = DateTime.now();

    // --- FASE 1: Perfil Local ---
    final profile = UserProfile(
      id: userId,
      name: 'César Botas',
      pinHash: 'dummy_hash',
      createdAt: now,
      updatedAt: now,
    );
    await userRepository.saveProfile(profile);
    final savedProfile = await userRepository.getProfile();
    expect(savedProfile != null, isTrue);
    expect(savedProfile!.name, 'César Botas');

    // --- FASE 2: Contas & Transferências ---
    final acc1 = Account(
      id: 'acc-checking',
      userId: userId,
      name: 'Conta Corrente',
      type: AccountType.checking,
      initialBalance: 500000, // R$ 5.000,00
      currentBalance: 500000,
      createdAt: now,
      updatedAt: now,
    );
    final acc2 = Account(
      id: 'acc-savings',
      userId: userId,
      name: 'Poupança',
      type: AccountType.savings,
      initialBalance: 100000, // R$ 1.000,00
      currentBalance: 100000,
      createdAt: now,
      updatedAt: now,
    );
    await accountRepository.createAccount(acc1);
    await accountRepository.createAccount(acc2);

    // Transfer R$ 500,00 (50000 centavos) from checking to savings
    const transferAmount = 50000;
    final transfer = Transfer(
      id: 'tr-1',
      userId: userId,
      fromAccountId: 'acc-checking',
      toAccountId: 'acc-savings',
      amount: transferAmount,
      date: now,
      createdAt: now,
    );
    await transferRepository.createTransfer(
      transfer,
      fromNewBalance: 450000,
      toNewBalance: 150000,
    );

    final checkedAcc1 = await accountRepository.getAccountById('acc-checking');
    final checkedAcc2 = await accountRepository.getAccountById('acc-savings');
    expect(checkedAcc1!.currentBalance, 450000);
    expect(checkedAcc2!.currentBalance, 150000);

    // --- FASE 3: Categorias, Receitas & Despesas ---
    await categoryRepository.seedDefaultCategoriesIfNeeded(userId);
    final categories = await categoryRepository.getCategories(userId);
    final salaryCat = categories.firstWhere((c) => c.name == 'Salário');
    final foodCat = categories.firstWhere((c) => c.name == 'Alimentação');

    // Income (Salário R$ 3.000,00)
    const salaryAmount = 300000;
    final incomeTx = TransactionEntity(
      id: 'tx-salary',
      userId: userId,
      accountId: 'acc-checking',
      categoryId: salaryCat.id,
      type: TransactionType.income,
      amount: salaryAmount,
      description: 'Salário Mensal',
      competenceDate: now,
      status: TransactionStatus.paid,
      createdAt: now,
      updatedAt: now,
    );
    await transactionRepository.createTransaction(incomeTx, accountNewBalance: 750000);

    // Expense (Alimentação R$ 200,00)
    const foodAmount = 20000;
    final expenseTx = TransactionEntity(
      id: 'tx-food',
      userId: userId,
      accountId: 'acc-checking',
      categoryId: foodCat.id,
      type: TransactionType.expense,
      amount: foodAmount,
      description: 'Supermercado',
      competenceDate: now,
      status: TransactionStatus.paid,
      createdAt: now,
      updatedAt: now,
    );
    await transactionRepository.createTransaction(expenseTx, accountNewBalance: 730000);

    final finalAcc1 = await accountRepository.getAccountById('acc-checking');
    expect(finalAcc1!.currentBalance, 730000);

    // --- FASE 4: Cartão de Crédito & Faturas ---
    final card = CreditCard(
      id: 'card-nu',
      userId: userId,
      name: 'Nubank',
      limitAmount: 200000, // R$ 2.000,00
      closingDay: 25,
      dueDay: 5,
      paymentAccountId: 'acc-checking',
      createdAt: now,
      updatedAt: now,
    );
    await cardRepository.createCreditCard(card);

    final invoiceId = 'inv-e2e';
    await db.into(db.invoices).insert(
          InvoicesCompanion(
            id: Value(invoiceId),
            creditCardId: const Value('card-nu'),
            month: Value(now.month),
            year: Value(now.year),
            closingDate: Value(DateTime(now.year, now.month, 25)),
            dueDate: Value(DateTime(now.year, now.month, 5)),
            totalAmount: const Value(0),
            paidAmount: const Value(0),
            status: const Value('open'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    const purchaseAmount = 40000; // R$ 400,00
    final purchase = CreditCardPurchase(
      id: 'p-e2e',
      userId: userId,
      creditCardId: 'card-nu',
      categoryId: foodCat.id,
      description: 'Eletrônico',
      totalAmount: purchaseAmount,
      purchaseDate: now,
      installmentsCount: 1,
      createdAt: now,
    );
    final installment = PurchaseInstallment(
      id: 'inst-e2e',
      purchaseId: 'p-e2e',
      invoiceId: invoiceId,
      installmentNumber: 1,
      amount: purchaseAmount,
      status: 'pending',
      createdAt: now,
    );
    await cardRepository.createPurchase(purchase, [installment]);

    // Pay invoice
    await invoiceRepository.payInvoice(invoiceId, 'acc-checking', purchaseAmount, now, 690000);
    final paidAcc = await accountRepository.getAccountById('acc-checking');
    expect(paidAcc!.currentBalance, 690000);

    // --- FASE 6: Backup & Restauração ---
    const backupPassword = 'my_secure_backup_password';
    final backupJson = await backupService.exportToJsonString(password: backupPassword);
    expect(backupJson.isNotEmpty, isTrue);

    // Restore into a fresh database instance
    final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
    final freshBackupService = BackupService(freshDb);
    final restoreSuccess = await freshBackupService.restoreFromJsonString(backupJson, password: backupPassword);
    expect(restoreSuccess, isTrue);

    // Verify restored profile
    final restoredUserRepo = UserRepositoryImpl(freshDb);
    final restoredProfile = await restoredUserRepo.getProfile();
    expect(restoredProfile != null, isTrue);
    expect(restoredProfile!.name, 'César Botas');

    await db.close();
    await freshDb.close();
  });
}
