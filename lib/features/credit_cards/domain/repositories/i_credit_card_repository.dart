import '../entities/credit_card.dart';
import '../entities/invoice.dart';

abstract class ICreditCardRepository {
  Future<List<CreditCard>> getCreditCards(String userId);
  Future<void> createCreditCard(CreditCard card);
  Future<void> updateCreditCard(CreditCard card);
  Future<void> archiveCreditCard(String id);
  Future<void> createPurchase(CreditCardPurchase purchase, List<PurchaseInstallment> installments);
  Future<void> updatePurchase(CreditCardPurchase purchase);
  Future<List<CreditCardPurchase>> getPurchasesForCard(String creditCardId);
  Future<List<PurchaseInstallment>> getInstallmentsForPurchase(String purchaseId);
  Future<void> deleteCreditCard(String creditCardId);
  Future<void> deletePurchase(String purchaseId);
}
