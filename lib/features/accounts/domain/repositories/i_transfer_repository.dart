import '../entities/transfer.dart';

abstract class ITransferRepository {
  Future<List<Transfer>> getTransfers(String userId);
  Future<void> createTransfer(Transfer transfer, {required int fromNewBalance, required int toNewBalance});
}
