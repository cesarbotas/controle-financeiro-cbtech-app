import 'package:drift/drift.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import '../../domain/entities/credit_card.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/repositories/i_credit_card_repository.dart';

class CreditCardRepositoryImpl implements ICreditCardRepository {
  final AppDatabase _db;

  CreditCardRepositoryImpl(this._db);

  @override
  Future<List<CreditCard>> getCreditCards(String userId) async {
    final query = _db.select(_db.creditCards)
      ..where((t) => t.userId.equals(userId));
    final rows = await query.get();

    final List<CreditCard> cards = [];
    for (final row in rows) {
      // Calculate available limit: limit - sum of pending installments
      final cardInvoices = await (_db.select(_db.invoices)
            ..where((t) => t.creditCardId.equals(row.id)))
          .get();

      int totalCommitted = 0;
      for (final inv in cardInvoices) {
        if (inv.status != 'paid') {
          final installments = await (_db.select(_db.purchaseInstallments)
                ..where((t) => t.invoiceId.equals(inv.id) & t.status.equals('pending')))
              .get();
          totalCommitted += installments.fold(0, (sum, i) => sum + i.amount);
        }
      }

      final available = (row.limitAmount - totalCommitted).clamp(0, row.limitAmount);

      cards.add(CreditCard(
        id: row.id,
        userId: row.userId,
        name: row.name,
        institution: row.institution,
        brand: row.brand,
        lastFourDigits: row.lastFourDigits,
        limitAmount: row.limitAmount,
        closingDay: row.closingDay,
        dueDay: row.dueDay,
        paymentAccountId: row.paymentAccountId,
        colorHex: row.colorHex,
        status: row.status == 'archived' ? CardStatus.archived : CardStatus.active,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        availableLimit: available,
      ));
    }
    return cards;
  }

  @override
  Future<void> createCreditCard(CreditCard card) async {
    await _db.into(_db.creditCards).insert(
          CreditCardsCompanion.insert(
            id: card.id,
            userId: card.userId,
            name: card.name,
            institution: Value(card.institution),
            brand: Value(card.brand),
            lastFourDigits: Value(card.lastFourDigits),
            limitAmount: card.limitAmount,
            closingDay: card.closingDay,
            dueDay: card.dueDay,
            paymentAccountId: card.paymentAccountId,
            colorHex: Value(card.colorHex),
            status: Value(card.status.name),
            createdAt: card.createdAt,
            updatedAt: card.updatedAt,
          ),
        );
  }

  @override
  Future<void> updateCreditCard(CreditCard card) async {
    await (_db.update(_db.creditCards)..where((t) => t.id.equals(card.id)))
        .write(
      CreditCardsCompanion(
        name: Value(card.name),
        institution: Value(card.institution),
        brand: Value(card.brand),
        lastFourDigits: Value(card.lastFourDigits),
        limitAmount: Value(card.limitAmount),
        closingDay: Value(card.closingDay),
        dueDay: Value(card.dueDay),
        paymentAccountId: Value(card.paymentAccountId),
        colorHex: Value(card.colorHex),
        status: Value(card.status.name),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> archiveCreditCard(String id) async {
    await (_db.update(_db.creditCards)..where((t) => t.id.equals(id))).write(
      CreditCardsCompanion(
        status: const Value('archived'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> createPurchase(CreditCardPurchase purchase, List<PurchaseInstallment> installments) async {
    await _db.transaction(() async {
      await _db.into(_db.creditCardPurchases).insert(
            CreditCardPurchasesCompanion.insert(
              id: purchase.id,
              userId: purchase.userId,
              creditCardId: purchase.creditCardId,
              categoryId: purchase.categoryId,
              description: purchase.description,
              totalAmount: purchase.totalAmount,
              purchaseDate: purchase.purchaseDate,
              installmentsCount: purchase.installmentsCount,
              notes: Value(purchase.notes),
              createdAt: purchase.createdAt,
            ),
          );

      for (final inst in installments) {
        await _db.into(_db.purchaseInstallments).insert(
              PurchaseInstallmentsCompanion.insert(
                id: inst.id,
                purchaseId: inst.purchaseId,
                invoiceId: inst.invoiceId,
                installmentNumber: inst.installmentNumber,
                amount: inst.amount,
                status: Value(inst.status),
                createdAt: inst.createdAt,
              ),
            );

        // Update invoice total amount
        final invoiceRow = await (_db.select(_db.invoices)..where((t) => t.id.equals(inst.invoiceId))).getSingleOrNull();
        if (invoiceRow != null) {
          final newTotal = invoiceRow.totalAmount + inst.amount;
          await (_db.update(_db.invoices)..where((t) => t.id.equals(inst.invoiceId)))
              .write(InvoicesCompanion(
            totalAmount: Value(newTotal),
            updatedAt: Value(DateTime.now()),
          ));
        }
      }
    });
  }

  @override
  Future<void> updatePurchase(CreditCardPurchase purchase) async {
    await (_db.update(_db.creditCardPurchases)
          ..where((t) => t.id.equals(purchase.id)))
        .write(CreditCardPurchasesCompanion(
      description: Value(purchase.description),
      categoryId: Value(purchase.categoryId),
      notes: Value(purchase.notes),
      purchaseDate: Value(purchase.purchaseDate),
    ));
  }

  @override
  Future<List<CreditCardPurchase>> getPurchasesForCard(String creditCardId) async {
    final query = _db.select(_db.creditCardPurchases)
      ..where((t) => t.creditCardId.equals(creditCardId))
      ..orderBy([(t) => OrderingTerm.desc(t.purchaseDate)]);
    final rows = await query.get();
    return rows
        .map((row) => CreditCardPurchase(
              id: row.id,
              userId: row.userId,
              creditCardId: row.creditCardId,
              categoryId: row.categoryId,
              description: row.description,
              totalAmount: row.totalAmount,
              purchaseDate: row.purchaseDate,
              installmentsCount: row.installmentsCount,
              notes: row.notes,
              createdAt: row.createdAt,
            ))
        .toList();
  }

  @override
  Future<List<PurchaseInstallment>> getInstallmentsForPurchase(String purchaseId) async {
    final query = _db.select(_db.purchaseInstallments)
      ..where((t) => t.purchaseId.equals(purchaseId))
      ..orderBy([(t) => OrderingTerm.asc(t.installmentNumber)]);
    final rows = await query.get();
    return rows
        .map((row) => PurchaseInstallment(
              id: row.id,
              purchaseId: row.purchaseId,
              invoiceId: row.invoiceId,
              installmentNumber: row.installmentNumber,
              amount: row.amount,
              status: row.status,
              createdAt: row.createdAt,
            ))
        .toList();
  }

  /// Exclui o cartão e todos os dados vinculados (compras, parcelas,
  /// faturas e pagamentos de fatura).
  @override
  Future<void> deleteCreditCard(String creditCardId) async {
    await _db.transaction(() async {
      final invoices = await (_db.select(_db.invoices)
            ..where((t) => t.creditCardId.equals(creditCardId)))
          .get();
      final invoiceIds = invoices.map((i) => i.id).toList();

      if (invoiceIds.isNotEmpty) {
        await (_db.delete(_db.invoicePayments)
              ..where((t) => t.invoiceId.isIn(invoiceIds)))
            .go();
        await (_db.delete(_db.purchaseInstallments)
              ..where((t) => t.invoiceId.isIn(invoiceIds)))
            .go();
        await (_db.delete(_db.invoices)
              ..where((t) => t.creditCardId.equals(creditCardId)))
            .go();
      }

      await (_db.delete(_db.creditCardPurchases)
            ..where((t) => t.creditCardId.equals(creditCardId)))
          .go();
      await (_db.delete(_db.creditCards)
            ..where((t) => t.id.equals(creditCardId)))
          .go();
    });
  }

  /// Exclui uma compra, suas parcelas e atualiza os totais das faturas.
  /// Faturas que ficam zeradas são removidas.
  @override
  Future<void> deletePurchase(String purchaseId) async {
    await _db.transaction(() async {
      final installments = await (_db.select(_db.purchaseInstallments)
            ..where((t) => t.purchaseId.equals(purchaseId)))
          .get();

      // Atualiza o total de cada fatura afetada
      for (final inst in installments) {
        final invoiceRow = await (_db.select(_db.invoices)
              ..where((t) => t.id.equals(inst.invoiceId)))
            .getSingleOrNull();
        if (invoiceRow != null) {
          final newTotal = invoiceRow.totalAmount - inst.amount;
          final newPaid = invoiceRow.paidAmount -
              (inst.status == 'paid' ? inst.amount : 0);
          if (newTotal <= 0) {
            await (_db.delete(_db.invoicePayments)
                  ..where((t) => t.invoiceId.equals(invoiceRow.id)))
                .go();
            await (_db.delete(_db.invoices)
                  ..where((t) => t.id.equals(invoiceRow.id)))
                .go();
          } else {
            await (_db.update(_db.invoices)
                  ..where((t) => t.id.equals(invoiceRow.id)))
                .write(InvoicesCompanion(
              totalAmount: Value(newTotal),
              paidAmount: Value(newPaid < 0 ? 0 : newPaid),
              status: Value(newPaid >= newTotal ? 'paid' : (newPaid > 0 ? 'partially_paid' : 'open')),
              updatedAt: Value(DateTime.now()),
            ));
          }
        }
      }

      await (_db.delete(_db.purchaseInstallments)
            ..where((t) => t.purchaseId.equals(purchaseId)))
          .go();
      await (_db.delete(_db.creditCardPurchases)
            ..where((t) => t.id.equals(purchaseId)))
          .go();
    });
  }
}
