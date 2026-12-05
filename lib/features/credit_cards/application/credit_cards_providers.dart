import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:controle_financeiro/features/authentication/application/auth_notifier.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import '../data/repositories/credit_card_repository_impl.dart';
import '../data/repositories/invoice_repository_impl.dart';
import '../domain/entities/credit_card.dart';
import '../domain/entities/invoice.dart';
import '../domain/repositories/i_credit_card_repository.dart';
import '../domain/repositories/i_invoice_repository.dart';
import 'package:controle_financeiro/core/database/app_database.dart';

final creditCardRepositoryProvider = Provider<ICreditCardRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return CreditCardRepositoryImpl(db);
});

final invoiceRepositoryProvider = Provider<IInvoiceRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return InvoiceRepositoryImpl(db);
});

class CreditCardsState {
  final List<CreditCard> cards;
  final bool isLoading;
  final String? errorMessage;

  const CreditCardsState({
    this.cards = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  CreditCardsState copyWith({
    List<CreditCard>? cards,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CreditCardsState(
      cards: cards ?? this.cards,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class CreditCardsNotifier extends StateNotifier<CreditCardsState> {
  final ICreditCardRepository _cardRepository;
  final IInvoiceRepository _invoiceRepository;
  final Ref _ref;

  CreditCardsNotifier({
    required ICreditCardRepository cardRepository,
    required IInvoiceRepository invoiceRepository,
    required Ref ref,
  })  : _cardRepository = cardRepository,
        _invoiceRepository = invoiceRepository,
        _ref = ref,
        super(const CreditCardsState()) {
    loadCards();
  }

  Future<void> loadCards() async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;

    state = state.copyWith(isLoading: true);
    try {
      final cards = await _cardRepository.getCreditCards(userId);
      state = state.copyWith(cards: cards, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> createCreditCard({
    required String name,
    String? institution,
    String? brand,
    String? lastFourDigits,
    required int limitAmount,
    required int closingDay,
    required int dueDay,
    required String paymentAccountId,
    String? colorHex,
  }) async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;

    final now = DateTime.now();
    final card = CreditCard(
      id: const Uuid().v4(),
      userId: userId,
      name: name,
      institution: institution,
      brand: brand,
      lastFourDigits: lastFourDigits,
      limitAmount: limitAmount,
      closingDay: closingDay,
      dueDay: dueDay,
      paymentAccountId: paymentAccountId,
      colorHex: colorHex,
      status: CardStatus.active,
      createdAt: now,
      updatedAt: now,
    );

    await _cardRepository.createCreditCard(card);
    await loadCards();
  }

  Future<void> archiveCard(String id) async {
    await _cardRepository.archiveCreditCard(id);
    await loadCards();
  }

  Future<void> deleteCard(String id) async {
    await _cardRepository.deleteCreditCard(id);
    await loadCards();
  }

  Future<void> createPurchase({
    required String creditCardId,
    required String categoryId,
    required String description,
    required int totalAmount,
    required DateTime purchaseDate,
    required int installmentsCount,
    String? notes,
  }) async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;

    final card = state.cards.firstWhere((c) => c.id == creditCardId);
    if (totalAmount > card.availableLimit) {
      throw Exception('Limite insuficiente no cartão');
    }

    final purchaseId = const Uuid().v4();
    final purchase = CreditCardPurchase(
      id: purchaseId,
      userId: userId,
      creditCardId: creditCardId,
      categoryId: categoryId,
      description: description,
      totalAmount: totalAmount,
      purchaseDate: purchaseDate,
      installmentsCount: installmentsCount,
      notes: notes,
      createdAt: DateTime.now(),
    );

    final List<PurchaseInstallment> installments = [];
    final installmentAmount = (totalAmount / installmentsCount).round();
    final db = _ref.read(databaseProvider);

    for (int i = 0; i < installmentsCount; i++) {
      // Calcula o mês competente da parcela:
      // começa no mês da compra + i, e empurra +1 apenas se o dia
      // da compra já passou do fechamento (aplica só uma vez, não por parcela).
      final baseMonth =
          purchaseDate.month + i + (purchaseDate.day > card.closingDay ? 1 : 0);
      final targetDate = DateTime(purchaseDate.year, baseMonth, 1);

      final month = targetDate.month;
      final year = targetDate.year;

      final existingInvoice = await (db.select(db.invoices)
            ..where((t) => t.creditCardId.equals(creditCardId) & t.month.equals(month) & t.year.equals(year)))
          .getSingleOrNull();

      String invoiceId;
      if (existingInvoice != null) {
        invoiceId = existingInvoice.id;
      } else {
        invoiceId = const Uuid().v4();
        final closingDate = DateTime(year, month, card.closingDay);
        final dueDate = DateTime(year, month, card.dueDay);
        await db.into(db.invoices).insert(
              InvoicesCompanion(
                id: Value(invoiceId),
                creditCardId: Value(creditCardId),
                month: Value(month),
                year: Value(year),
                closingDate: Value(closingDate),
                dueDate: Value(dueDate),
                totalAmount: const Value(0),
                paidAmount: const Value(0),
                status: const Value('open'),
                createdAt: Value(DateTime.now()),
                updatedAt: Value(DateTime.now()),
              ),
            );
      }

      final amount = (i == installmentsCount - 1)
          ? (totalAmount - (installmentAmount * (installmentsCount - 1)))
          : installmentAmount;

      installments.add(PurchaseInstallment(
        id: const Uuid().v4(),
        purchaseId: purchaseId,
        invoiceId: invoiceId,
        installmentNumber: i + 1,
        amount: amount,
        status: 'pending',
        createdAt: DateTime.now(),
      ));
    }

    await _cardRepository.createPurchase(purchase, installments);
    await loadCards();
  }

  Future<void> updatePurchase({
    required CreditCardPurchase purchase,
    required String categoryId,
    required String description,
    required DateTime purchaseDate,
    String? notes,
  }) async {
    final updated = purchase.copyWith(
      categoryId: categoryId,
      description: description,
      purchaseDate: purchaseDate,
      notes: notes,
    );
    await _cardRepository.updatePurchase(updated);
    await loadCards();
  }

  /// Exclui uma compra. Retorna false se ela já tiver parcelas pagas
  /// (o dinheiro já saiu da conta).
  Future<bool> deletePurchase(String purchaseId) async {
    final installments =
        await _cardRepository.getInstallmentsForPurchase(purchaseId);
    if (installments.any((i) => i.status == 'paid')) {
      return false;
    }
    await _cardRepository.deletePurchase(purchaseId);
    await loadCards();
    return true;
  }

  Future<void> payInvoice({
    required String invoiceId,
    required String accountId,
    required int amount,
  }) async {
    final accounts = _ref.read(accountsNotifierProvider).accounts;
    final account = accounts.firstWhere((a) => a.id == accountId);
    final newBalance = account.currentBalance - amount;

    await _invoiceRepository.payInvoice(
      invoiceId,
      accountId,
      amount,
      DateTime.now(),
      newBalance,
    );

    await loadCards();
    await _ref.read(accountsNotifierProvider.notifier).loadData();
  }
}

final creditCardsNotifierProvider =
    StateNotifierProvider<CreditCardsNotifier, CreditCardsState>((ref) {
  return CreditCardsNotifier(
    cardRepository: ref.watch(creditCardRepositoryProvider),
    invoiceRepository: ref.watch(invoiceRepositoryProvider),
    ref: ref,
  );
});

/// Compras de um cartão (recarrega quando a lista de cartões muda).
final cardPurchasesProvider =
    FutureProvider.family<List<CreditCardPurchase>, String>((ref, cardId) {
  final repo = ref.watch(creditCardRepositoryProvider);
  ref.watch(creditCardsNotifierProvider);
  return repo.getPurchasesForCard(cardId);
});

/// Parcelas de uma compra.
final purchaseInstallmentsProvider =
    FutureProvider.family<List<PurchaseInstallment>, String>((ref, purchaseId) {
  final repo = ref.watch(creditCardRepositoryProvider);
  return repo.getInstallmentsForPurchase(purchaseId);
});

/// Faturas em aberto (não pagas) de todos os cartões do usuário.
/// Valor pendente = totalAmount - paidAmount por fatura.
final openInvoicesProvider =
    FutureProvider<List<Invoice>>((ref) async {
  final repo = ref.watch(invoiceRepositoryProvider);
  ref.watch(creditCardsNotifierProvider);
  final userId = ref.watch(authNotifierProvider).profile?.id;
  if (userId == null) return [];
  return repo.getOpenInvoices(userId);
});
