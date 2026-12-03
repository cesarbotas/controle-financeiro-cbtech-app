enum TransactionType {
  income,
  expense,
}

class Subcategory {
  final String id;
  final String categoryId;
  final String name;
  final DateTime createdAt;

  const Subcategory({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.createdAt,
  });

  Subcategory copyWith({
    String? id,
    String? categoryId,
    String? name,
    DateTime? createdAt,
  }) {
    return Subcategory(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class Category {
  final String id;
  final String userId;
  final String name;
  final TransactionType type;
  final String? iconName;
  final String? colorHex;
  final bool isDefault;
  final DateTime createdAt;
  final List<Subcategory> subcategories;

  const Category({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.iconName,
    this.colorHex,
    this.isDefault = false,
    required this.createdAt,
    this.subcategories = const [],
  });

  Category copyWith({
    String? id,
    String? userId,
    String? name,
    TransactionType? type,
    String? iconName,
    String? colorHex,
    bool? isDefault,
    DateTime? createdAt,
    List<Subcategory>? subcategories,
  }) {
    return Category(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      subcategories: subcategories ?? this.subcategories,
    );
  }
}
