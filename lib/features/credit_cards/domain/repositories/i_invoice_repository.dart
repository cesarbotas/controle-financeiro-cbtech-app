import '../entities/invoice.dart';

abstract class IInvoiceRepository {
  Future<List<Invoice>> getInvoicesForCard(String creditCardId);
  Future<List<Invoice>> getOpenInvoices(String userId);
  Future<void> payInvoice(String invoiceId, String accountId, int amount, DateTime paymentDate, int accountNewBalance);
}
