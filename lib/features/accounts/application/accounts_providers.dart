import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:controle_financeiro/features/authentication/application/auth_notifier.dart';
import '../data/repositories/account_repository_impl.dart';
import '../data/repositories/transfer_repository_impl.dart';
import '../domain/entities/account.dart';
import '../domain/entities/transfer.dart';
import '../domain/repositories/i_account_repository.dart';
import '../domain/repositories/i_transfer_repository.dart';

final accountRepositoryProvider = Provider<IAccountRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return AccountRepositoryImpl(db);
});

final transferRepositoryProvider = Provider<ITransferRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TransferRepositoryImpl(db);
});

class AccountsState {
  final List<Account> accounts;
  final List<Transfer> transfers;
  final bool isLoading;
  final String? errorMessage;

  const AccountsState({
    this.accounts = const [],
    this.transfers = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  AccountsState copyWith({
    List<Account>? accounts,
    List<Transfer>? transfers,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AccountsState(
      accounts: accounts ?? this.accounts,
      transfers: transfers ?? this.transfers,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  int get totalBalance => accounts
      .where((a) => a.status == AccountStatus.active)
      .fold(0, (sum, acc) => sum + acc.currentBalance);
}

class AccountsNotifier extends StateNotifier<AccountsState> {
  final IAccountRepository _accountRepository;
  final ITransferRepository _transferRepository;
  final Ref _ref;

  AccountsNotifier({
    required IAccountRepository accountRepository,
    required ITransferRepository transferRepository,
    required Ref ref,
  })  : _accountRepository = accountRepository,
        _transferRepository = transferRepository,
        _ref = ref,
        super(const AccountsState()) {
    loadData();
  }

  Future<void> loadData() async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final accounts = await _accountRepository.getAccounts(userId);
      final transfers = await _transferRepository.getTransfers(userId);
      state = state.copyWith(
        accounts: accounts,
        transfers: transfers,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> createAccount({
    required String name,
    required AccountType type,
    String? institution,
    required int initialBalance,
    String? colorHex,
    String? notes,
  }) async {
    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return;

    final now = DateTime.now();
    final account = Account(
      id: const Uuid().v4(),
      userId: userId,
      name: name,
      type: type,
      institution: institution,
      initialBalance: initialBalance,
      currentBalance: initialBalance,
      status: AccountStatus.active,
      colorHex: colorHex,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );

    await _accountRepository.createAccount(account);
    await loadData();
  }

  Future<void> updateAccount(Account account) async {
    final updated = account.copyWith(updatedAt: DateTime.now());
    await _accountRepository.updateAccount(updated);
    await loadData();
  }

  Future<void> archiveAccount(String id) async {
    await _accountRepository.archiveAccount(id);
    await loadData();
  }

  Future<bool> transfer({
    required String fromAccountId,
    required String toAccountId,
    required int amount,
    required DateTime date,
    String? description,
  }) async {
    if (fromAccountId == toAccountId) return false;
    if (amount <= 0) return false;

    final userId = _ref.read(authNotifierProvider).profile?.id;
    if (userId == null) return false;

    final fromAccount = state.accounts.firstWhere((a) => a.id == fromAccountId);
    final toAccount = state.accounts.firstWhere((a) => a.id == toAccountId);

    final fromNewBalance = fromAccount.currentBalance - amount;
    final toNewBalance = toAccount.currentBalance + amount;

    final transferObj = Transfer(
      id: const Uuid().v4(),
      userId: userId,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      date: date,
      description: description,
      createdAt: DateTime.now(),
    );

    try {
      await _transferRepository.createTransfer(
        transferObj,
        fromNewBalance: fromNewBalance,
        toNewBalance: toNewBalance,
      );
      await loadData();
      return true;
    } catch (_) {
      return false;
    }
  }
}

final accountsNotifierProvider =
    StateNotifierProvider<AccountsNotifier, AccountsState>((ref) {
  return AccountsNotifier(
    accountRepository: ref.watch(accountRepositoryProvider),
    transferRepository: ref.watch(transferRepositoryProvider),
    ref: ref,
  );
});
