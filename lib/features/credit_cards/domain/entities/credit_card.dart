enum CardStatus {
  active,
  archived,
}

class CreditCard {
  final String id;
  final String userId;
  final String name;
  final String? institution;
  final String? brand;
  final String? lastFourDigits;
  final int limitAmount; // in centavos
  final int closingDay;
  final int dueDay;
  final String paymentAccountId;
  final String? colorHex;
  final CardStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int availableLimit; // calculated dynamically

  const CreditCard({
    required this.id,
    required this.userId,
    required this.name,
    this.institution,
    this.brand,
    this.lastFourDigits,
    required this.limitAmount,
    required this.closingDay,
    required this.dueDay,
    required this.paymentAccountId,
    this.colorHex,
    this.status = CardStatus.active,
    required this.createdAt,
    required this.updatedAt,
    this.availableLimit = 0,
  });

  CreditCard copyWith({
    String? id,
    String? userId,
    String? name,
    String? institution,
    String? brand,
    String? lastFourDigits,
    int? limitAmount,
    int? closingDay,
    int? dueDay,
    String? paymentAccountId,
    String? colorHex,
    CardStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? availableLimit,
  }) {
    return CreditCard(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      institution: institution ?? this.institution,
      brand: brand ?? this.brand,
      lastFourDigits: lastFourDigits ?? this.lastFourDigits,
      limitAmount: limitAmount ?? this.limitAmount,
      closingDay: closingDay ?? this.closingDay,
      dueDay: dueDay ?? this.dueDay,
      paymentAccountId: paymentAccountId ?? this.paymentAccountId,
      colorHex: colorHex ?? this.colorHex,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      availableLimit: availableLimit ?? this.availableLimit,
    );
  }
}
