import 'package:lumina/features/categories/domain/entities/category_entity.dart';

abstract interface class ICategoriesRepository {
  Future<List<CategoryEntity>> loadCategories();
  Future<CategoryEntity> addCategory({
    required String name,
    required String iconKey,
    required int colorHex,
    required String type,
  });
  Future<CategoryEntity> updateCategory({
    required String id,
    required String name,
    required String iconKey,
    required int colorHex,
    required String type,
  });
  Future<void> deleteCategory(String id);
}
