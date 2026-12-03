class Transfer {
  final String id;
  final String userId;
  final String fromAccountId;
  final String toAccountId;
  final int amount; // in centavos
  final DateTime date;
  final String? description;
  final DateTime createdAt;

  const Transfer({
    required this.id,
    required this.userId,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.date,
    this.description,
    required this.createdAt,
  });

  Transfer copyWith({
    String? id,
    String? userId,
    String? fromAccountId,
    String? toAccountId,
    int? amount,
    DateTime? date,
    String? description,
    DateTime? createdAt,
  }) {
    return Transfer(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
