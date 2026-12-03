import '../entities/account.dart';

abstract class IAccountRepository {
  Future<List<Account>> getAccounts(String userId);
  Future<Account?> getAccountById(String id);
  Future<void> createAccount(Account account);
  Future<void> updateAccount(Account account);
  Future<void> archiveAccount(String id);
  Future<void> deleteAccount(String id);
}
