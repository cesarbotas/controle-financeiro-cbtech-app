import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import 'package:controle_financeiro/features/authentication/data/repositories/user_repository_impl.dart';
import 'package:controle_financeiro/features/authentication/domain/entities/user_profile.dart';

void main() {
  late AppDatabase database;
  late UserRepositoryImpl userRepository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    userRepository = UserRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('UserProfile CRUD operations test', () async {
    // 1. Initially profile should be null
    final initialProfile = await userRepository.getProfile();
    expect(initialProfile, isNull);

    // 2. Save profile
    final now = DateTime.now();
    final profile = UserProfile(
      id: 'test-uuid-123',
      name: 'João Teste',
      pinHash: 'dummy_hash',
      biometricEnabled: false,
      createdAt: now,
      updatedAt: now,
    );

    await userRepository.saveProfile(profile);

    // 3. Retrieve profile
    final fetched = await userRepository.getProfile();
    expect(fetched, isNotNull);
    expect(fetched!.id, 'test-uuid-123');
    expect(fetched.name, 'João Teste');
    expect(fetched.pinHash, 'dummy_hash');
    expect(fetched.biometricEnabled, false);

    // 4. Update profile
    final updated = fetched.copyWith(name: 'João Atualizado', biometricEnabled: true);
    await userRepository.updateProfile(updated);

    final fetchedUpdated = await userRepository.getProfile();
    expect(fetchedUpdated!.name, 'João Atualizado');
    expect(fetchedUpdated.biometricEnabled, true);

    // 5. Delete profile
    await userRepository.deleteProfile(profile.id);
    final deleted = await userRepository.getProfile();
    expect(deleted, isNull);
  });
}
