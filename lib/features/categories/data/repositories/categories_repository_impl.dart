import 'package:flutter/foundation.dart';
import 'package:lumina/features/categories/data/datasources/categories_local_datasource.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/categories/domain/entities/category_entity.dart';
import 'package:lumina/features/categories/domain/repositories/categories_repository.dart';
import 'package:uuid/uuid.dart';

class CategoryValidationException implements Exception {
  const CategoryValidationException(this.code);

  final String code;
}

class CategoriesRepositoryImpl implements ICategoriesRepository {
  CategoriesRepositoryImpl({CategoriesLocalDataSource? localDataSource})
      : _local = localDataSource ?? CategoriesLocalDataSource();

  final CategoriesLocalDataSource _local;

  static const _aliasToDefaultId = <String, String>{
    'food': 'cat_food',
    'food & drinks': 'cat_food',
    'еда и напитки': 'cat_food',
    'їжа та напої': 'cat_food',
    'transport': 'cat_transport',
    'транспорт': 'cat_transport',
    'shopping': 'cat_shopping',
    'покупки': 'cat_shopping',
    'entertainment': 'cat_entertainment',
    'развлечения': 'cat_entertainment',
    'розваги': 'cat_entertainment',
    'housing': 'cat_housing',
    'home': 'cat_housing',
    'жильё': 'cat_housing',
    'житло': 'cat_housing',
    'salary': 'cat_salary',
    'зарплата': 'cat_salary',
    'income': 'cat_salary',
    'доход': 'cat_salary',
    'доходы': 'cat_salary',
    'доходи': 'cat_salary',
  };

  @override
  Future<List<CategoryEntity>> loadCategories() async {
    await _ensureDefaultCategories();
    await _mergeAliasDuplicates();
    await _migrateLegacyHistory();
    return _sortedEntities();
  }

  List<CategoryEntity> _sortedEntities() {
    final order = {
      for (final (i, c) in CategoryEntity.defaults().indexed) c.id: i,
    };
    int rank(String type) => switch (type) {
          CategoryEntity.typeExpense => 0,
          CategoryEntity.typeIncome => 1,
          _ => 2,
        };

    final items = _local.getAll().map((m) => m.toEntity()).toList()
      ..sort((a, b) {
        final byType = rank(a.type).compareTo(rank(b.type));
        if (byType != 0) return byType;
        final ia = order[a.id];
        final ib = order[b.id];
        if (ia != null && ib != null) return ia.compareTo(ib);
        if (ia != null) return -1;
        if (ib != null) return 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return items;
  }

  Future<void> _ensureDefaultCategories() async {
    final missing = <String, CustomCategory>{
      for (final d in CategoryEntity.defaults())
        if (!_local.containsKey(d.id)) d.id: CustomCategory.fromEntity(d),
    };
    if (missing.isNotEmpty) {
      await _local.putAll(missing);
    }
  }

  Future<void> _mergeAliasDuplicates() async {
    final remap = <String, String>{};
    for (final cat in _local.getAll()) {
      if (cat.isDefault) continue;
      final targetId = _aliasToDefaultId[cat.name.trim().toLowerCase()];
      if (targetId == null) continue;
      final target = _local.getById(targetId);
      if (target == null || target.type != cat.type) continue;
      remap[cat.id] = targetId;
    }
    if (remap.isEmpty) return;

    await _local.remapHistoryCategories(remap);
    await _local.deleteAll(remap.keys);
  }

  Future<void> _migrateLegacyHistory() async {
    if (_local.isLegacyHistoryMigrated()) return;

    try {
      final ids = _local.keysAsStrings();
      final lookup = <String, String>{
        for (final e in _aliasToDefaultId.entries)
          if (ids.contains(e.value)) e.key: e.value,
        for (final c in _local.getAll()) c.name.trim().toLowerCase(): c.id,
      };

      final all = _local.getAll();
      final fromTo = <String, String>{};
      for (final c in all) {
        if (!ids.contains(c.id)) {
          final target = lookup[c.id.trim().toLowerCase()] ??
              lookup[c.name.trim().toLowerCase()];
          if (target != null) fromTo[c.id] = target;
        }
      }

      if (fromTo.isNotEmpty) {
        await _local.remapHistoryCategories(fromTo);
      }
      await _local.setLegacyHistoryMigrated();
    } catch (e, st) {
      debugPrint('Legacy category migration failed: $e\n$st');
    }
  }

  String _formatName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  bool _isDuplicateName(String name, {String? exceptId}) {
    final needle = name.toLowerCase();
    for (final c in _local.getAll()) {
      if (c.id != exceptId && c.name.toLowerCase() == needle) return true;
    }
    final defaultId = _aliasToDefaultId[needle];
    return defaultId != null &&
        defaultId != exceptId &&
        _local.containsKey(defaultId);
  }

  @override
  Future<CategoryEntity> addCategory({
    required String name,
    required String iconKey,
    required int colorHex,
    required String type,
  }) async {
    final formatted = _formatName(name);
    if (formatted.isEmpty) {
      throw const CategoryValidationException('empty_name');
    }
    if (type != CategoryEntity.typeExpense &&
        type != CategoryEntity.typeIncome) {
      throw const CategoryValidationException('invalid_type');
    }
    if (_isDuplicateName(formatted)) {
      throw const CategoryValidationException('duplicate');
    }

    final entity = CategoryEntity(
      id: 'cat_${const Uuid().v4()}',
      name: formatted,
      iconKey: iconKey,
      colorHex: colorHex,
      type: type,
    );
    await _local.put(entity.id, CustomCategory.fromEntity(entity));
    return entity;
  }

  @override
  Future<CategoryEntity> updateCategory({
    required String id,
    required String name,
    required String iconKey,
    required int colorHex,
    required String type,
  }) async {
    if (id == CategoryEntity.transferId || !_local.containsKey(id)) {
      throw const CategoryValidationException('not_editable');
    }
    final formatted = _formatName(name);
    if (formatted.isEmpty) {
      throw const CategoryValidationException('empty_name');
    }
    if (_isDuplicateName(formatted, exceptId: id)) {
      throw const CategoryValidationException('duplicate');
    }

    final entity = CategoryEntity(
      id: id,
      name: formatted,
      iconKey: iconKey,
      colorHex: colorHex,
      type: type,
    );
    await _local.put(id, CustomCategory.fromEntity(entity));
    return entity;
  }

  @override
  Future<void> deleteCategory(String id) async {
    if (CategoryEntity.defaultIds.contains(id)) return;
    await _local.delete(id);
  }
}
