import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:controle_financeiro/features/authentication/application/auth_notifier.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import '../data/repositories/transaction_repository_impl.dart';
import '../../categories/data/repositories/category_repository_impl.dart';
import '../domain/entities/transaction_entity.dart';
import '../../categories/domain/entities/category.dart';
import '../domain/repositories/i_transaction_repository.dart';
import '../../categories/domain/repositories/i_category_repository.dart';

final categoryRepositoryProvider = Provider<ICategoryRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return CategoryRepositoryImpl(db);
});

final transactionRepositoryProvider = Provider<ITransactionRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TransactionRepositoryImpl(db);
});

class CategoriesNotifier extends StateNotifier<List<Category>> {
  final ICategoryRepository _categoryRepository;
  final Ref _ref;

  CategoriesNotifier({required ICategoryRepository categoryRepository, required Ref ref})
      : _categoryRepository = categoryRepository,
        _ref = ref,
        super([]) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;
    final cats = await _categoryRepository.getCategories(userId);
    state = cats;
  }

  Future<void> createCategory(String name, TransactionType type, {String? iconName, String? colorHex}) async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;
    final cat = Category(
      id: const Uuid().v4(),
      userId: userId,
      name: name,
      type: type,
      iconName: iconName,
      colorHex: colorHex,
      createdAt: DateTime.now(),
    );
    await _categoryRepository.createCategory(cat);
    await loadCategories();
  }
}

final categoriesNotifierProvider = StateNotifierProvider<CategoriesNotifier, List<Category>>((ref) {
  return CategoriesNotifier(
    categoryRepository: ref.watch(categoryRepositoryProvider),
    ref: ref,
  );
});

class TransactionsState {
  final List<TransactionEntity> transactions;
  final bool isLoading;
  final String? errorMessage;
  final String? filterAccountId;
  final String? filterCategoryId;
  final TransactionType? filterType;

  const TransactionsState({
    this.transactions = const [],
    this.isLoading = false,
    this.errorMessage,
    this.filterAccountId,
    this.filterCategoryId,
    this.filterType,
  });

  TransactionsState copyWith({
    List<TransactionEntity>? transactions,
    bool? isLoading,
    String? errorMessage,
    String? filterAccountId,
    String? filterCategoryId,
    TransactionType? filterType,
    bool clearAccountFilter = false,
    bool clearCategoryFilter = false,
    bool clearTypeFilter = false,
  }) {
    return TransactionsState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      filterAccountId: clearAccountFilter ? null : (filterAccountId ?? this.filterAccountId),
      filterCategoryId: clearCategoryFilter ? null : (filterCategoryId ?? this.filterCategoryId),
      filterType: clearTypeFilter ? null : (filterType ?? this.filterType),
    );
  }

  List<TransactionEntity> get filteredTransactions {
    return transactions.where((tx) {
      if (filterAccountId != null && tx.accountId != filterAccountId) return false;
      if (filterCategoryId != null && tx.categoryId != filterCategoryId) return false;
      if (filterType != null && tx.type != filterType) return false;
      return true;
    }).toList();
  }

  int get monthlyIncome {
    final now = DateTime.now();
    return transactions
        .where((t) => t.type == TransactionType.income && t.status == TransactionStatus.paid && t.competenceDate.month == now.month && t.competenceDate.year == now.year)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int get monthlyExpense {
    final now = DateTime.now();
    return transactions
        .where((t) => t.type == TransactionType.expense && t.status == TransactionStatus.paid && t.competenceDate.month == now.month && t.competenceDate.year == now.year)
        .fold(0, (sum, t) => sum + t.amount);
  }
}

class TransactionsNotifier extends StateNotifier<TransactionsState> {
  final ITransactionRepository _transactionRepository;
  final Ref _ref;

  TransactionsNotifier({
    required ITransactionRepository transactionRepository,
    required Ref ref,
  })  : _transactionRepository = transactionRepository,
        _ref = ref,
        super(const TransactionsState()) {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;

    state = state.copyWith(isLoading: true);
    try {
      final txs = await _transactionRepository.getTransactions(userId);
      state = state.copyWith(transactions: txs, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> createTransaction({
    required String accountId,
    required String categoryId,
    String? subcategoryId,
    required TransactionType type,
    required int amount,
    required String description,
    required DateTime competenceDate,
    DateTime? dueDate,
    DateTime? paymentDate,
    required TransactionStatus status,
    ExpenseType? expenseType,
    int? installmentNumber,
    int? totalInstallments,
    String? notes,
  }) async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;

    final now = DateTime.now();
    final txId = const Uuid().v4();

    // Calculate account new balance if status is paid
    int? accountNewBalance;
    if (status == TransactionStatus.paid) {
      final accounts = _ref.read(accountsNotifierProvider).accounts;
      final account = accounts.firstWhere((a) => a.id == accountId);
      if (type == TransactionType.income) {
        accountNewBalance = account.currentBalance + amount;
      } else {
        accountNewBalance = account.currentBalance - amount;
      }
    }

    final entity = TransactionEntity(
      id: txId,
      userId: userId,
      accountId: accountId,
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      type: type,
      amount: amount,
      description: description,
      competenceDate: competenceDate,
      dueDate: dueDate,
      paymentDate: status == TransactionStatus.paid ? (paymentDate ?? competenceDate) : null,
      status: status,
      expenseType: expenseType,
      installmentNumber: installmentNumber,
      totalInstallments: totalInstallments,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );

    await _transactionRepository.createTransaction(entity, accountNewBalance: accountNewBalance);
    await loadTransactions();
    await _ref.read(accountsNotifierProvider.notifier).loadData();
  }

  Future<void> updateTransaction({
    required TransactionEntity transaction,
    required String accountId,
    required String categoryId,
    required TransactionType type,
    required int amount,
    required String description,
    required TransactionStatus status,
    DateTime? competenceDate,
    ExpenseType? expenseType,
    String? notes,
  }) async {
    final old = state.transactions.firstWhere((t) => t.id == transaction.id);
    final accounts = _ref.read(accountsNotifierProvider).accounts;
    final accountsNotifier = _ref.read(accountsNotifierProvider.notifier);

    final oldAccount = accounts.firstWhere((a) => a.id == old.accountId);
    final newAccount = accounts.firstWhere((a) => a.id == accountId);

    // Saldo da conta antiga revertendo o efeito da transação original.
    int revertedOldBalance = oldAccount.currentBalance;
    if (old.status == TransactionStatus.paid) {
      revertedOldBalance += old.type == TransactionType.income
          ? -old.amount
          : old.amount;
    }

    // Novo saldo a ser gravado (passado ao repositório junto com a transação).
    int? newAccountBalance;
    if (old.accountId == accountId) {
      // Mesma conta: aplica o novo efeito sobre o saldo revertido.
      if (status == TransactionStatus.paid) {
        newAccountBalance = revertedOldBalance +
            (type == TransactionType.income ? amount : -amount);
      } else {
        newAccountBalance = revertedOldBalance;
      }
    } else {
      // Conta diferente: reverter na antiga, aplicar na nova.
      await accountsNotifier
          .updateAccount(oldAccount.copyWith(currentBalance: revertedOldBalance));

      int newBalance = newAccount.currentBalance;
      if (status == TransactionStatus.paid) {
        newBalance +=
            type == TransactionType.income ? amount : -amount;
      }
      newAccountBalance = newBalance;
    }

    final updated = transaction.copyWith(
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      amount: amount,
      description: description,
      competenceDate: competenceDate ?? transaction.competenceDate,
      status: status,
      expenseType: expenseType,
      notes: notes,
      updatedAt: DateTime.now(),
      paymentDate: status == TransactionStatus.paid
          ? (transaction.paymentDate ?? DateTime.now())
          : null,
    );

    await _transactionRepository.updateTransaction(
      updated,
      accountNewBalance: newAccountBalance,
    );

    await loadTransactions();
    await _ref.read(accountsNotifierProvider.notifier).loadData();
  }

  Future<void> markAsPaid(String transactionId) async {
    final tx = state.transactions.firstWhere((t) => t.id == transactionId);
    if (tx.status == TransactionStatus.paid) return;

    final accounts = _ref.read(accountsNotifierProvider).accounts;
    final account = accounts.firstWhere((a) => a.id == tx.accountId);

    int accountNewBalance;
    if (tx.type == TransactionType.income) {
      accountNewBalance = account.currentBalance + tx.amount;
    } else {
      accountNewBalance = account.currentBalance - tx.amount;
    }

    await _transactionRepository.markAsPaidOrReceived(
      transactionId,
      paymentDate: DateTime.now(),
      accountNewBalance: accountNewBalance,
    );

    await loadTransactions();
    await _ref.read(accountsNotifierProvider.notifier).loadData();
  }

  Future<void> deleteTransaction(String transactionId) async {
    final tx = state.transactions.firstWhere((t) => t.id == transactionId);
    final reversalAmount = tx.type == TransactionType.income ? -tx.amount : tx.amount;

    await _transactionRepository.deleteTransaction(
      transactionId,
      accountId: tx.accountId,
      reversalAmount: reversalAmount,
      wasPaid: tx.status == TransactionStatus.paid,
    );

    await loadTransactions();
    await _ref.read(accountsNotifierProvider.notifier).loadData();
  }

  void setFilters({String? accountId, String? categoryId, TransactionType? type, bool clearAccount = false, bool clearCategory = false, bool clearType = false}) {
    state = state.copyWith(
      filterAccountId: accountId,
      filterCategoryId: categoryId,
      filterType: type,
      clearAccountFilter: clearAccount,
      clearCategoryFilter: clearCategory,
      clearTypeFilter: clearType,
    );
  }
}

final transactionsNotifierProvider =
    StateNotifierProvider<TransactionsNotifier, TransactionsState>((ref) {
  return TransactionsNotifier(
    transactionRepository: ref.watch(transactionRepositoryProvider),
    ref: ref,
  );
});
