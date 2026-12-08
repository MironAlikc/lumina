import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:lumina/features/categories/domain/usecases/categories_usecases.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit({
    GetCategoriesUseCase? getCategories,
    AddCategoryUseCase? addCategoryUseCase,
    UpdateCategoryUseCase? updateCategoryUseCase,
    DeleteCategoryUseCase? deleteCategoryUseCase,
  })  : _getCategories =
            getCategories ?? GetCategoriesUseCase(CategoriesRepositoryImpl()),
        _addCategory = addCategoryUseCase ??
            AddCategoryUseCase(CategoriesRepositoryImpl()),
        _updateCategory = updateCategoryUseCase ??
            UpdateCategoryUseCase(CategoriesRepositoryImpl()),
        _deleteCategory = deleteCategoryUseCase ??
            DeleteCategoryUseCase(CategoriesRepositoryImpl()),
        super(const CategoriesLoading()) {
    loadCategories();
  }

  final GetCategoriesUseCase _getCategories;
  final AddCategoryUseCase _addCategory;
  final UpdateCategoryUseCase _updateCategory;
  final DeleteCategoryUseCase _deleteCategory;

  Future<void> loadCategories() async {
    if (isClosed) return;
    if (state is! CategoriesLoaded) emit(const CategoriesLoading());

    try {
      final list = await _getCategories();
      if (!isClosed) emit(CategoriesLoaded(list));
    } catch (e, st) {
      debugPrint('loadCategories failed: $e\n$st');
      if (!isClosed) emit(const CategoriesError('load_failed'));
    }
  }

  Future<bool> addCategory({
    required String name,
    required String iconKey,
    required int colorHex,
    required String type,
  }) async {
    final previous = state;
    try {
      await _addCategory(
        name: name,
        iconKey: iconKey,
        colorHex: colorHex,
        type: type,
      );
      await loadCategories();
      return true;
    } on CategoryValidationException catch (e) {
      if (!isClosed) {
        emit(CategoriesError(e.code));
        if (previous is CategoriesLoaded) emit(previous);
      }
      return false;
    } catch (e, st) {
      debugPrint('addCategory failed: $e\n$st');
      if (!isClosed) {
        emit(const CategoriesError('add_failed'));
        if (previous is CategoriesLoaded) emit(previous);
      }
      return false;
    }
  }

  Future<bool> updateCategory({
    required String id,
    required String name,
    required String iconKey,
    required int colorHex,
    required String type,
  }) async {
    final previous = state;
    try {
      await _updateCategory(
        id: id,
        name: name,
        iconKey: iconKey,
        colorHex: colorHex,
        type: type,
      );
      await loadCategories();
      return true;
    } on CategoryValidationException catch (e) {
      if (!isClosed) {
        emit(CategoriesError(e.code));
        if (previous is CategoriesLoaded) emit(previous);
      }
      return false;
    } catch (e, st) {
      debugPrint('updateCategory failed: $e\n$st');
      if (!isClosed) {
        emit(const CategoriesError('update_failed'));
        if (previous is CategoriesLoaded) emit(previous);
      }
      return false;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _deleteCategory(id);
      await loadCategories();
    } catch (e, st) {
      debugPrint('deleteCategory failed: $e\n$st');
      if (!isClosed) emit(const CategoriesError('delete_failed'));
    }
  }
}
