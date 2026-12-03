import '../entities/user_profile.dart';

abstract class IUserRepository {
  Future<UserProfile?> getProfile();
  Future<void> saveProfile(UserProfile profile);
  Future<void> updateProfile(UserProfile profile);
  Future<void> deleteProfile(String id);
}
