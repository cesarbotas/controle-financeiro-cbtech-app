import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/secure_storage_service.dart';
import '../data/repositories/user_repository_impl.dart';
import '../domain/entities/user_profile.dart';
import '../domain/repositories/i_user_repository.dart';

// Providers
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});

final userRepositoryProvider = Provider<IUserRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return UserRepositoryImpl(db);
});

enum AuthStateStatus {
  initial,
  loading,
  needsOnboarding,
  needsPinSetup,
  locked,
  authenticated,
}

class AuthState {
  final AuthStateStatus status;
  final UserProfile? profile;
  final String? errorMessage;
  final bool isBiometricAvailable;

  const AuthState({
    this.status = AuthStateStatus.initial,
    this.profile,
    this.errorMessage,
    this.isBiometricAvailable = false,
  });

  AuthState copyWith({
    AuthStateStatus? status,
    UserProfile? profile,
    String? errorMessage,
    bool? isBiometricAvailable,
  }) {
    return AuthState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: errorMessage,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final IUserRepository _userRepository;
  final SecureStorageService _secureStorage;
  final BiometricService _biometricService;

  AuthNotifier({
    required IUserRepository userRepository,
    required SecureStorageService secureStorage,
    required BiometricService biometricService,
  })  : _userRepository = userRepository,
        _secureStorage = secureStorage,
        _biometricService = biometricService,
        super(const AuthState()) {
    checkInitialStatus();
  }

  Future<void> checkInitialStatus() async {
    state = state.copyWith(status: AuthStateStatus.loading);
    try {
      final profile = await _userRepository.getProfile();
      final canBio = await _biometricService.canCheckBiometrics();

      if (profile == null) {
        state = state.copyWith(
          status: AuthStateStatus.needsOnboarding,
          isBiometricAvailable: canBio,
        );
        return;
      }

      final hasPinSet = await _secureStorage.hasPin();
      if (!hasPinSet) {
        state = state.copyWith(
          status: AuthStateStatus.needsPinSetup,
          profile: profile,
          isBiometricAvailable: canBio,
        );
        return;
      }

      // If profile exists and PIN is set, start locked requiring authentication
      state = state.copyWith(
        status: AuthStateStatus.locked,
        profile: profile,
        isBiometricAvailable: canBio,
      );

      // Attempt biometric auto-login if enabled
      if (profile.biometricEnabled && canBio) {
        await authenticateWithBiometrics();
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStateStatus.needsOnboarding,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> createProfile(String name) async {
    state = state.copyWith(status: AuthStateStatus.loading);
    try {
      final now = DateTime.now();
      final uuid = const Uuid().v4();
      final profile = UserProfile(
        id: uuid,
        name: name,
        createdAt: now,
        updatedAt: now,
      );

      await _userRepository.saveProfile(profile);
      await _secureStorage.saveUserId(uuid);

      state = state.copyWith(
        status: AuthStateStatus.needsPinSetup,
        profile: profile,
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> setupPin(String pin) async {
    state = state.copyWith(status: AuthStateStatus.loading);
    try {
      await _secureStorage.savePin(pin);
      final profile = state.profile;
      if (profile != null) {
        final updated = profile.copyWith(updatedAt: DateTime.now());
        await _userRepository.updateProfile(updated);
        state = state.copyWith(
          status: AuthStateStatus.authenticated,
          profile: updated,
        );
      } else {
        final profile = await _userRepository.getProfile();
        state = state.copyWith(
          status: AuthStateStatus.authenticated,
          profile: profile,
        );
      }
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<bool> verifyPin(String pin) async {
    final isValid = await _secureStorage.verifyPin(pin);
    if (isValid) {
      state = state.copyWith(status: AuthStateStatus.authenticated);
    }
    return isValid;
  }

  Future<bool> authenticateWithBiometrics() async {
    if (!state.isBiometricAvailable) return false;
    final success = await _biometricService.authenticate(
      localizedReason: 'Autentique-se para acessar o Organizador Financeiro',
    );
    if (success) {
      state = state.copyWith(status: AuthStateStatus.authenticated);
    }
    return success;
  }

  Future<void> toggleBiometric(bool enable) async {
    final profile = state.profile;
    if (profile == null) return;

    if (enable) {
      final success = await _biometricService.authenticate(
        localizedReason: 'Confirme sua biometria para habilitar o acesso rápido',
      );
      if (!success) return;
    }

    await _secureStorage.setBiometricEnabled(enable);
    final updated = profile.copyWith(
      biometricEnabled: enable,
      updatedAt: DateTime.now(),
    );
    await _userRepository.updateProfile(updated);
    state = state.copyWith(profile: updated);
  }

  Future<void> logout() async {
    state = state.copyWith(status: AuthStateStatus.locked);
  }

  Future<void> resetAllData() async {
    await _secureStorage.clearAll();
    final profile = state.profile;
    if (profile != null) {
      await _userRepository.deleteProfile(profile.id);
    }
    state = const AuthState(status: AuthStateStatus.needsOnboarding);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    userRepository: ref.watch(userRepositoryProvider),
    secureStorage: ref.watch(secureStorageProvider),
    biometricService: ref.watch(biometricServiceProvider),
  );
});
