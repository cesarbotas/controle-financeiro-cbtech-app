import 'package:drift/drift.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/repositories/i_invoice_repository.dart';
import 'package:uuid/uuid.dart';

class InvoiceRepositoryImpl implements IInvoiceRepository {
  final AppDatabase _db;

  InvoiceRepositoryImpl(this._db);

  @override
  Future<List<Invoice>> getInvoicesForCard(String creditCardId) async {
    final query = _db.select(_db.invoices)
      ..where((t) => t.creditCardId.equals(creditCardId))
      ..orderBy([(t) => OrderingTerm.desc(t.year), (t) => OrderingTerm.desc(t.month)]);
    final rows = await query.get();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<List<Invoice>> getOpenInvoices(String userId) async {
    final query = _db.select(_db.invoices).join([
      innerJoin(
        _db.creditCards,
        _db.creditCards.id.equalsExp(_db.invoices.creditCardId),
      ),
    ])
      ..where(_db.creditCards.userId.equals(userId) &
          _db.invoices.status.isNotIn(['paid']))
      ..orderBy([
        OrderingTerm.desc(_db.invoices.year),
        OrderingTerm.desc(_db.invoices.month),
      ]);
    final rows = await query
        .map((row) => row.readTable(_db.invoices))
        .get();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<void> payInvoice(String invoiceId, String accountId, int amount, DateTime paymentDate, int accountNewBalance) async {
    await _db.transaction(() async {
      // 1. Record invoice payment
      await _db.into(_db.invoicePayments).insert(
            InvoicePaymentsCompanion.insert(
              id: const Uuid().v4(),
              invoiceId: invoiceId,
              accountId: accountId,
              amount: amount,
              paymentDate: paymentDate,
              createdAt: DateTime.now(),
            ),
          );

      // 2. Update invoice paid amount and status
      final invRow = await (_db.select(_db.invoices)..where((t) => t.id.equals(invoiceId))).getSingle();
      final newPaidAmount = invRow.paidAmount + amount;
      final newStatus = newPaidAmount >= invRow.totalAmount ? 'paid' : 'partially_paid';

      await (_db.update(_db.invoices)..where((t) => t.id.equals(invoiceId)))
          .write(InvoicesCompanion(
        paidAmount: Value(newPaidAmount),
        status: Value(newStatus),
        updatedAt: Value(DateTime.now()),
      ));

      // 3. Mark installments as paid
      await (_db.update(_db.purchaseInstallments)..where((t) => t.invoiceId.equals(invoiceId)))
          .write(const PurchaseInstallmentsCompanion(status: Value('paid')));

      // 4. Update account balance (NO new expense transaction created!)
      await (_db.update(_db.accounts)..where((t) => t.id.equals(accountId)))
          .write(AccountsCompanion(
        currentBalance: Value(accountNewBalance),
        updatedAt: Value(DateTime.now()),
      ));
    });
  }

  Invoice _mapRowToEntity(InvoiceData row) {
    InvoiceStatus status;
    switch (row.status) {
      case 'closed':
        status = InvoiceStatus.closed;
        break;
      case 'partially_paid':
        status = InvoiceStatus.partiallyPaid;
        break;
      case 'paid':
        status = InvoiceStatus.paid;
        break;
      default:
        status = InvoiceStatus.open;
    }

    return Invoice(
      id: row.id,
      creditCardId: row.creditCardId,
      month: row.month,
      year: row.year,
      closingDate: row.closingDate,
      dueDate: row.dueDate,
      totalAmount: row.totalAmount,
      paidAmount: row.paidAmount,
      status: status,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
