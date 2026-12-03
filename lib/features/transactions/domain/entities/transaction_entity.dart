import 'package:controle_financeiro/features/categories/domain/entities/category.dart';

enum TransactionStatus {
  pending,
  paid,
}

enum ExpenseType {
  fixed,
  variable,
}

class TransactionEntity {
  final String id;
  final String userId;
  final String accountId;
  final String categoryId;
  final String? subcategoryId;
  final TransactionType type;
  final int amount; // in centavos
  final String description;
  final DateTime competenceDate;
  final DateTime? dueDate;
  final DateTime? paymentDate;
  final TransactionStatus status;
  final ExpenseType? expenseType;
  final int? installmentNumber;
  final int? totalInstallments;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TransactionEntity({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.categoryId,
    this.subcategoryId,
    required this.type,
    required this.amount,
    required this.description,
    required this.competenceDate,
    this.dueDate,
    this.paymentDate,
    required this.status,
    this.expenseType,
    this.installmentNumber,
    this.totalInstallments,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  TransactionEntity copyWith({
    String? id,
    String? userId,
    String? accountId,
    String? categoryId,
    String? subcategoryId,
    TransactionType? type,
    int? amount,
    String? description,
    DateTime? competenceDate,
    DateTime? dueDate,
    DateTime? paymentDate,
    TransactionStatus? status,
    ExpenseType? expenseType,
    int? installmentNumber,
    int? totalInstallments,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      competenceDate: competenceDate ?? this.competenceDate,
      dueDate: dueDate ?? this.dueDate,
      paymentDate: paymentDate ?? this.paymentDate,
      status: status ?? this.status,
      expenseType: expenseType ?? this.expenseType,
      installmentNumber: installmentNumber ?? this.installmentNumber,
      totalInstallments: totalInstallments ?? this.totalInstallments,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
