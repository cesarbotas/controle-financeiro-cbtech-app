import '../entities/category.dart';

abstract class ICategoryRepository {
  Future<List<Category>> getCategories(String userId);
  Future<void> createCategory(Category category);
  Future<void> seedDefaultCategoriesIfNeeded(String userId);
}
