import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import 'package:controle_financeiro/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/categories/data/repositories/category_repository_impl.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/credit_cards/data/repositories/credit_card_repository_impl.dart';
import 'package:controle_financeiro/features/credit_cards/data/repositories/invoice_repository_impl.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/credit_card.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/invoice.dart';

void main() {
  late AppDatabase database;
  late AccountRepositoryImpl accountRepository;
  late CategoryRepositoryImpl categoryRepository;
  late CreditCardRepositoryImpl cardRepository;
  late InvoiceRepositoryImpl invoiceRepository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    accountRepository = AccountRepositoryImpl(database);
    categoryRepository = CategoryRepositoryImpl(database);
    cardRepository = CreditCardRepositoryImpl(database);
    invoiceRepository = InvoiceRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('Credit Card limit, purchase and invoice payment test', () async {
    const userId = 'user-uuid-1';
    final now = DateTime.now();

    // 1. Create account for paying invoice with initial balance R$ 2.000,00 (200000 centavos)
    final account = Account(
      id: 'acc-1',
      userId: userId,
      name: 'Conta Corrente',
      type: AccountType.checking,
      initialBalance: 200000,
      currentBalance: 200000,
      createdAt: now,
      updatedAt: now,
    );
    await accountRepository.createAccount(account);

    // 2. Create credit card with limit R$ 1.000,00 (100000 centavos)
    final card = CreditCard(
      id: 'card-1',
      userId: userId,
      name: 'Nubank',
      limitAmount: 100000,
      closingDay: 25,
      dueDay: 5,
      paymentAccountId: 'acc-1',
      createdAt: now,
      updatedAt: now,
    );
    await cardRepository.createCreditCard(card);

    // 3. Verify initial available limit
    var cards = await cardRepository.getCreditCards(userId);
    expect(cards[0].availableLimit, 100000);

    // 4. Seed categories
    await categoryRepository.seedDefaultCategoriesIfNeeded(userId);
    final categories = await categoryRepository.getCategories(userId);
    final expenseCat = categories.firstWhere((c) => c.type == TransactionType.expense);

    // 5. Create a purchase of R$ 300,00 (30000 centavos) in 1 installment
    const purchaseAmount = 30000;
    final purchaseId = 'p-1';
    final purchase = CreditCardPurchase(
      id: purchaseId,
      userId: userId,
      creditCardId: 'card-1',
      categoryId: expenseCat.id,
      description: 'Compra Teste',
      totalAmount: purchaseAmount,
      purchaseDate: now,
      installmentsCount: 1,
      createdAt: now,
    );

    // Create an invoice for current month/year
    final invoiceId = 'inv-1';
    await database.into(database.invoices).insert(
          InvoicesCompanion(
            id: Value(invoiceId),
            creditCardId: const Value('card-1'),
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

    final installment = PurchaseInstallment(
      id: 'inst-1',
      purchaseId: purchaseId,
      invoiceId: invoiceId,
      installmentNumber: 1,
      amount: purchaseAmount,
      status: 'pending',
      createdAt: now,
    );

    await cardRepository.createPurchase(purchase, [installment]);

    // 6. Verify available limit reduced to R$ 700,00 (70000 centavos)
    cards = await cardRepository.getCreditCards(userId);
    expect(cards[0].availableLimit, 70000);

    // 7. Pay invoice from account acc-1
    final newAccountBalance = account.currentBalance - purchaseAmount;
    await invoiceRepository.payInvoice(invoiceId, 'acc-1', purchaseAmount, now, newAccountBalance);

    // 8. Verify account balance updated to R$ 1.700,00 (170000 centavos)
    final updatedAccount = await accountRepository.getAccountById('acc-1');
    expect(updatedAccount!.currentBalance, 170000);

    // 9. Verify invoice status is paid
    final invoices = await invoiceRepository.getInvoicesForCard('card-1');
    expect(invoices[0].status, InvoiceStatus.paid);
  });
}
