import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:controle_financeiro/core/database/app_database.dart';

class BackupService {
  final AppDatabase _db;

  BackupService(this._db);

  Future<String> exportToJsonString({required String password}) async {
    final userProfiles = await _db.select(_db.userProfiles).get();
    final accounts = await _db.select(_db.accounts).get();
    final transfers = await _db.select(_db.transfers).get();
    final categories = await _db.select(_db.categories).get();
    final subcategories = await _db.select(_db.subcategories).get();
    final transactions = await _db.select(_db.transactions).get();
    final creditCards = await _db.select(_db.creditCards).get();
    final invoices = await _db.select(_db.invoices).get();
    final purchases = await _db.select(_db.creditCardPurchases).get();
    final installments = await _db.select(_db.purchaseInstallments).get();
    final payments = await _db.select(_db.invoicePayments).get();

    final data = {
      'metadata': {
        'version': 1,
        'generatedAt': DateTime.now().toIso8601String(),
        'passwordHash': sha256.convert(utf8.encode(password)).toString(),
      },
      'userProfiles': userProfiles.map((e) => e.toJson()).toList(),
      'accounts': accounts.map((e) => e.toJson()).toList(),
      'transfers': transfers.map((e) => e.toJson()).toList(),
      'categories': categories.map((e) => e.toJson()).toList(),
      'subcategories': subcategories.map((e) => e.toJson()).toList(),
      'transactions': transactions.map((e) => e.toJson()).toList(),
      'creditCards': creditCards.map((e) => e.toJson()).toList(),
      'invoices': invoices.map((e) => e.toJson()).toList(),
      'purchases': purchases.map((e) => e.toJson()).toList(),
      'installments': installments.map((e) => e.toJson()).toList(),
      'payments': payments.map((e) => e.toJson()).toList(),
    };

    return jsonEncode(data);
  }

  Future<bool> restoreFromJsonString(String jsonString, {required String password}) async {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonString);
      final metadata = data['metadata'];
      if (metadata == null) return false;

      final expectedHash = metadata['passwordHash'];
      final providedHash = sha256.convert(utf8.encode(password)).toString();
      if (expectedHash != providedHash) {
        throw Exception('Senha incorreta');
      }

      await _db.transaction(() async {
        // Clear existing data tables in correct order
        await _db.delete(_db.invoicePayments).go();
        await _db.delete(_db.purchaseInstallments).go();
        await _db.delete(_db.creditCardPurchases).go();
        await _db.delete(_db.invoices).go();
        await _db.delete(_db.creditCards).go();
        await _db.delete(_db.transactions).go();
        await _db.delete(_db.subcategories).go();
        await _db.delete(_db.categories).go();
        await _db.delete(_db.transfers).go();
        await _db.delete(_db.accounts).go();
        await _db.delete(_db.userProfiles).go();

        // Restore user profiles
        for (final item in (data['userProfiles'] as List)) {
          await _db.into(_db.userProfiles).insert(UserProfileData.fromJson(item));
        }
        // Restore accounts
        for (final item in (data['accounts'] as List)) {
          await _db.into(_db.accounts).insert(AccountData.fromJson(item));
        }
        // Restore transfers
        for (final item in (data['transfers'] as List)) {
          await _db.into(_db.transfers).insert(TransferData.fromJson(item));
        }
        // Restore categories
        for (final item in (data['categories'] as List)) {
          await _db.into(_db.categories).insert(CategoryData.fromJson(item));
        }
        // Restore subcategories
        for (final item in (data['subcategories'] as List)) {
          await _db.into(_db.subcategories).insert(SubcategoryData.fromJson(item));
        }
        // Restore transactions
        for (final item in (data['transactions'] as List)) {
          await _db.into(_db.transactions).insert(TransactionData.fromJson(item));
        }
        // Restore credit cards
        for (final item in (data['creditCards'] as List)) {
          await _db.into(_db.creditCards).insert(CreditCardData.fromJson(item));
        }
        // Restore invoices
        for (final item in (data['invoices'] as List)) {
          await _db.into(_db.invoices).insert(InvoiceData.fromJson(item));
        }
        // Restore purchases
        for (final item in (data['purchases'] as List)) {
          await _db.into(_db.creditCardPurchases).insert(CreditCardPurchaseData.fromJson(item));
        }
        // Restore installments
        for (final item in (data['installments'] as List)) {
          await _db.into(_db.purchaseInstallments).insert(PurchaseInstallmentData.fromJson(item));
        }
        // Restore payments
        for (final item in (data['payments'] as List)) {
          await _db.into(_db.invoicePayments).insert(InvoicePaymentData.fromJson(item));
        }
      });

      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String> exportAccountsCsv() async {
    final accounts = await _db.select(_db.accounts).get();
    final buffer = StringBuffer();
    buffer.writeln('ID,Nome,Tipo,Instituição,Saldo Inicial,Saldo Atual,Status');
    for (final a in accounts) {
      buffer.writeln('${a.id},${a.name},${a.type},${a.institution ?? ''},${a.initialBalance},${a.currentBalance},${a.status}');
    }
    return buffer.toString();
  }
}
