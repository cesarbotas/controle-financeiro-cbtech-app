import 'package:drift/drift.dart';
import 'package:controle_financeiro/core/database/app_database.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/i_category_repository.dart';

class CategoryRepositoryImpl implements ICategoryRepository {
  final AppDatabase _db;

  CategoryRepositoryImpl(this._db);

  @override
  Future<List<Category>> getCategories(String userId) async {
    await seedDefaultCategoriesIfNeeded(userId);

    final catRows = await (_db.select(_db.categories)
          ..where((t) => t.userId.equals(userId) | t.isDefault.equals(true)))
        .get();

    final List<Category> categories = [];
    for (final catRow in catRows) {
      final subRows = await (_db.select(_db.subcategories)
            ..where((t) => t.categoryId.equals(catRow.id)))
          .get();

      final subcategories = subRows
          .map((s) => Subcategory(
                id: s.id,
                categoryId: s.categoryId,
                name: s.name,
                createdAt: s.createdAt,
              ))
          .toList();

      categories.add(Category(
        id: catRow.id,
        userId: catRow.userId,
        name: catRow.name,
        type: catRow.type == 'income' ? TransactionType.income : TransactionType.expense,
        iconName: catRow.iconName,
        colorHex: catRow.colorHex,
        isDefault: catRow.isDefault,
        createdAt: catRow.createdAt,
        subcategories: subcategories,
      ));
    }
    return categories;
  }

  @override
  Future<void> createCategory(Category category) async {
    await _db.transaction(() async {
      await _db.into(_db.categories).insert(
            CategoriesCompanion.insert(
              id: category.id,
              userId: category.userId,
              name: category.name,
              type: category.type.name,
              iconName: Value(category.iconName),
              colorHex: Value(category.colorHex),
              isDefault: Value(category.isDefault),
              createdAt: category.createdAt,
            ),
          );

      for (final sub in category.subcategories) {
        await _db.into(_db.subcategories).insert(
              SubcategoriesCompanion.insert(
                id: sub.id,
                categoryId: sub.categoryId,
                name: sub.name,
                createdAt: sub.createdAt,
              ),
            );
      }
    });
  }

  @override
  Future<void> seedDefaultCategoriesIfNeeded(String userId) async {
    final existing = await (_db.select(_db.categories)
          ..where((t) => t.userId.equals(userId) & t.isDefault.equals(true)))
        .get();

    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final defaultIncomes = ['Salário', 'Freelance', 'Rendimentos', 'Vendas', 'Outros'];
    final defaultExpenses = [
      'Moradia',
      'Alimentação',
      'Transporte',
      'Saúde',
      'Educação',
      'Lazer',
      'Compras',
      'Serviços',
      'Assinaturas',
      'Outros'
    ];

    await _db.transaction(() async {
      for (final name in defaultIncomes) {
        await _db.into(_db.categories).insertOnConflictUpdate(
              CategoriesCompanion.insert(
                id: const Uuid().v4(),
                userId: userId,
                name: name,
                type: 'income',
                isDefault: const Value(true),
                createdAt: now,
              ),
            );
      }

      for (final name in defaultExpenses) {
        await _db.into(_db.categories).insertOnConflictUpdate(
              CategoriesCompanion.insert(
                id: const Uuid().v4(),
                userId: userId,
                name: name,
                type: 'expense',
                isDefault: const Value(true),
                createdAt: now,
              ),
            );
      }
    });
  }
}
