class UserProfile {
  final String id;
  final String name;
  final String? pinHash;
  final bool biometricEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? preferencesJson;

  const UserProfile({
    required this.id,
    required this.name,
    this.pinHash,
    this.biometricEnabled = false,
    required this.createdAt,
    required this.updatedAt,
    this.preferencesJson,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? pinHash,
    bool? biometricEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? preferencesJson,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      pinHash: pinHash ?? this.pinHash,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      preferencesJson: preferencesJson ?? this.preferencesJson,
    );
  }
}
