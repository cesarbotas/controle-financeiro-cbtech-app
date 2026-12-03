enum AccountType {
  checking,      // Conta corrente
  savings,       // Poupança
  cash,          // Dinheiro em espécie
  digitalWallet, // Carteira digital
  investment,    // Investimento
  other,         // Outros
}

enum AccountStatus {
  active,
  archived,
}

class Account {
  final String id;
  final String userId;
  final String name;
  final AccountType type;
  final String? institution;
  final int initialBalance; // in centavos
  final int currentBalance; // in centavos
  final AccountStatus status;
  final String? colorHex;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Account({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.institution,
    required this.initialBalance,
    required this.currentBalance,
    this.status = AccountStatus.active,
    this.colorHex,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Account copyWith({
    String? id,
    String? userId,
    String? name,
    AccountType? type,
    String? institution,
    int? initialBalance,
    int? currentBalance,
    AccountStatus? status,
    String? colorHex,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Account(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      institution: institution ?? this.institution,
      initialBalance: initialBalance ?? this.initialBalance,
      currentBalance: currentBalance ?? this.currentBalance,
      status: status ?? this.status,
      colorHex: colorHex ?? this.colorHex,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static String typeToString(AccountType type) {
    switch (type) {
      case AccountType.checking:
        return 'Conta Corrente';
      case AccountType.savings:
        return 'Poupança';
      case AccountType.cash:
        return 'Dinheiro';
      case AccountType.digitalWallet:
        return 'Carteira Digital';
      case AccountType.investment:
        return 'Investimento';
      case AccountType.other:
        return 'Outros';
    }
  }

  static AccountType stringToType(String value) {
    switch (value) {
      case 'checking':
        return AccountType.checking;
      case 'savings':
        return AccountType.savings;
      case 'cash':
        return AccountType.cash;
      case 'digitalWallet':
      case 'digital_wallet':
        return AccountType.digitalWallet;
      case 'investment':
        return AccountType.investment;
      default:
        return AccountType.other;
    }
  }
}
