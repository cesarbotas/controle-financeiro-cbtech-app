import 'package:drift/drift.dart';

import 'connection/connection.dart';

part 'app_database.g.dart';

@DataClassName('UserProfileData')
class UserProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get pinHash => text().nullable()();
  BoolColumn get biometricEnabled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get preferencesJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AccountData')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // checking, savings, cash, digital_wallet, investment, other
  TextColumn get institution => text().nullable()();
  IntColumn get initialBalance => integer().withDefault(const Constant(0))(); // centavos
  IntColumn get currentBalance => integer().withDefault(const Constant(0))(); // centavos
  TextColumn get status => text().withDefault(const Constant('active'))(); // active, archived
  TextColumn get colorHex => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransferData')
class Transfers extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get fromAccountId => text()();
  TextColumn get toAccountId => text()();
  IntColumn get amount => integer()(); // centavos
  DateTimeColumn get date => dateTime()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryData')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // income, expense
  TextColumn get iconName => text().nullable()();
  TextColumn get colorHex => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SubcategoryData')
class Subcategories extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransactionData')
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get accountId => text()();
  TextColumn get categoryId => text()();
  TextColumn get subcategoryId => text().nullable()();
  TextColumn get type => text()(); // income, expense
  IntColumn get amount => integer()(); // centavos
  TextColumn get description => text()();
  DateTimeColumn get competenceDate => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get paymentDate => dateTime().nullable()();
  TextColumn get status => text()(); // pending, paid
  TextColumn get expenseType => text().nullable()(); // fixed, variable
  IntColumn get installmentNumber => integer().nullable()();
  IntColumn get totalInstallments => integer().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CreditCardData')
class CreditCards extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get institution => text().nullable()();
  TextColumn get brand => text().nullable()();
  TextColumn get lastFourDigits => text().nullable()();
  IntColumn get limitAmount => integer()(); // centavos
  IntColumn get closingDay => integer()();
  IntColumn get dueDay => integer()();
  TextColumn get paymentAccountId => text()();
  TextColumn get colorHex => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))(); // active, archived
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InvoiceData')
class Invoices extends Table {
  TextColumn get id => text()();
  TextColumn get creditCardId => text()();
  IntColumn get month => integer()();
  IntColumn get year => integer()();
  DateTimeColumn get closingDate => dateTime()();
  DateTimeColumn get dueDate => dateTime()();
  IntColumn get totalAmount => integer().withDefault(const Constant(0))(); // centavos
  IntColumn get paidAmount => integer().withDefault(const Constant(0))(); // centavos
  TextColumn get status => text().withDefault(const Constant('open'))(); // open, closed, partially_paid, paid
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CreditCardPurchaseData')
class CreditCardPurchases extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get creditCardId => text()();
  TextColumn get categoryId => text()();
  TextColumn get description => text()();
  IntColumn get totalAmount => integer()(); // centavos
  DateTimeColumn get purchaseDate => dateTime()();
  IntColumn get installmentsCount => integer()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PurchaseInstallmentData')
class PurchaseInstallments extends Table {
  TextColumn get id => text()();
  TextColumn get purchaseId => text()();
  TextColumn get invoiceId => text()();
  IntColumn get installmentNumber => integer()();
  IntColumn get amount => integer()(); // centavos
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending, paid
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InvoicePaymentData')
class InvoicePayments extends Table {
  TextColumn get id => text()();
  TextColumn get invoiceId => text()();
  TextColumn get accountId => text()();
  IntColumn get amount => integer()(); // centavos
  DateTimeColumn get paymentDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  UserProfiles,
  Accounts,
  Transfers,
  Categories,
  Subcategories,
  Transactions,
  CreditCards,
  Invoices,
  CreditCardPurchases,
  PurchaseInstallments,
  InvoicePayments,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(accounts);
            await m.createTable(transfers);
          }
          if (from < 3) {
            await m.createTable(categories);
            await m.createTable(subcategories);
            await m.createTable(transactions);
          }
          if (from < 4) {
            await m.createTable(creditCards);
            await m.createTable(invoices);
            await m.createTable(creditCardPurchases);
            await m.createTable(purchaseInstallments);
            await m.createTable(invoicePayments);
          }
        },
      );
}
