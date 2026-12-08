import 'package:lumina/features/categories/domain/entities/category_entity.dart';
import 'package:lumina/features/categories/domain/repositories/categories_repository.dart';

class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);

  final ICategoriesRepository _repository;

  Future<List<CategoryEntity>> call() => _repository.loadCategories();
}

class AddCategoryUseCase {
  const AddCategoryUseCase(this._repository);

  final ICategoriesRepository _repository;

  Future<CategoryEntity> call({
    required String name,
    required String iconKey,
    required int colorHex,
    required String type,
  }) {
    return _repository.addCategory(
      name: name,
      iconKey: iconKey,
      colorHex: colorHex,
      type: type,
    );
  }
}

class UpdateCategoryUseCase {
  const UpdateCategoryUseCase(this._repository);

  final ICategoriesRepository _repository;

  Future<CategoryEntity> call({
    required String id,
    required String name,
    required String iconKey,
    required int colorHex,
    required String type,
  }) {
    return _repository.updateCategory(
      id: id,
      name: name,
      iconKey: iconKey,
      colorHex: colorHex,
      type: type,
    );
  }
}

class DeleteCategoryUseCase {
  const DeleteCategoryUseCase(this._repository);

  final ICategoriesRepository _repository;

  Future<void> call(String id) => _repository.deleteCategory(id);
}
