import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import 'package:controle_financeiro/features/backup/data/services/backup_service.dart';

void main() {
  late AppDatabase database;
  late BackupService backupService;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    backupService = BackupService(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('Backup export and restore test with password', () async {
    const password = 'secure_password_123';

    // 1. Export backup (initially empty)
    final jsonStr = await backupService.exportToJsonString(password: password);
    expect(jsonStr, isNotEmpty);

    // 2. Restore with correct password
    final success = await backupService.restoreFromJsonString(jsonStr, password: password);
    expect(success, isTrue);

    // 3. Restore with incorrect password should fail
    final successWrongPassword = await backupService.restoreFromJsonString(jsonStr, password: 'wrong_password');
    expect(successWrongPassword, isFalse);
  });
}
