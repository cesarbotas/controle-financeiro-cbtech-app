enum InvoiceStatus {
  open,
  closed,
  partiallyPaid,
  paid,
}

class Invoice {
  final String id;
  final String creditCardId;
  final int month;
  final int year;
  final DateTime closingDate;
  final DateTime dueDate;
  final int totalAmount; // centavos
  final int paidAmount; // centavos
  final InvoiceStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Invoice({
    required this.id,
    required this.creditCardId,
    required this.month,
    required this.year,
    required this.closingDate,
    required this.dueDate,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  Invoice copyWith({
    String? id,
    String? creditCardId,
    int? month,
    int? year,
    DateTime? closingDate,
    DateTime? dueDate,
    int? totalAmount,
    int? paidAmount,
    InvoiceStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      creditCardId: creditCardId ?? this.creditCardId,
      month: month ?? this.month,
      year: year ?? this.year,
      closingDate: closingDate ?? this.closingDate,
      dueDate: dueDate ?? this.dueDate,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CreditCardPurchase {
  final String id;
  final String userId;
  final String creditCardId;
  final String categoryId;
  final String description;
  final int totalAmount; // centavos
  final DateTime purchaseDate;
  final int installmentsCount;
  final String? notes;
  final DateTime createdAt;

  const CreditCardPurchase({
    required this.id,
    required this.userId,
    required this.creditCardId,
    required this.categoryId,
    required this.description,
    required this.totalAmount,
    required this.purchaseDate,
    required this.installmentsCount,
    this.notes,
    required this.createdAt,
  });

  CreditCardPurchase copyWith({
    String? id,
    String? userId,
    String? creditCardId,
    String? categoryId,
    String? description,
    int? totalAmount,
    DateTime? purchaseDate,
    int? installmentsCount,
    String? notes,
    DateTime? createdAt,
  }) {
    return CreditCardPurchase(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      creditCardId: creditCardId ?? this.creditCardId,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      totalAmount: totalAmount ?? this.totalAmount,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      installmentsCount: installmentsCount ?? this.installmentsCount,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class PurchaseInstallment {
  final String id;
  final String purchaseId;
  final String invoiceId;
  final int installmentNumber;
  final int amount; // centavos
  final String status; // pending, paid
  final DateTime createdAt;

  const PurchaseInstallment({
    required this.id,
    required this.purchaseId,
    required this.invoiceId,
    required this.installmentNumber,
    required this.amount,
    required this.status,
    required this.createdAt,
  });
}
