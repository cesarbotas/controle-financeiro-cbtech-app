import 'package:drift/drift.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import 'package:controle_financeiro/features/authentication/domain/entities/user_profile.dart';
import 'package:controle_financeiro/features/authentication/domain/repositories/i_user_repository.dart';

class UserRepositoryImpl implements IUserRepository {
  final AppDatabase _db;

  UserRepositoryImpl(this._db);

  @override
  Future<UserProfile?> getProfile() async {
    final query = _db.select(_db.userProfiles);
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapRowToEntity(row);
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await _db.into(_db.userProfiles).insertOnConflictUpdate(
          UserProfilesCompanion.insert(
            id: profile.id,
            name: profile.name,
            pinHash: Value(profile.pinHash),
            biometricEnabled: Value(profile.biometricEnabled),
            createdAt: profile.createdAt,
            updatedAt: profile.updatedAt,
            preferencesJson: Value(profile.preferencesJson),
          ),
        );
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await (_db.update(_db.userProfiles)..where((t) => t.id.equals(profile.id)))
        .write(
      UserProfilesCompanion(
        name: Value(profile.name),
        pinHash: Value(profile.pinHash),
        biometricEnabled: Value(profile.biometricEnabled),
        updatedAt: Value(profile.updatedAt),
        preferencesJson: Value(profile.preferencesJson),
      ),
    );
  }

  @override
  Future<void> deleteProfile(String id) async {
    await (_db.delete(_db.userProfiles)..where((t) => t.id.equals(id))).go();
  }

  UserProfile _mapRowToEntity(UserProfileData row) {
    return UserProfile(
      id: row.id,
      name: row.name,
      pinHash: row.pinHash,
      biometricEnabled: row.biometricEnabled,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      preferencesJson: row.preferencesJson,
    );
  }
}
