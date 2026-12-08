import 'package:hive/hive.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

class CategoriesLocalDataSource {
  static const migrationKey = 'category_ids_migrated_v1';

  Box<CustomCategory> get _box =>
      Hive.box<CustomCategory>(HiveClient.categoriesBox);
  Box<HistoryExpenseModel> get _history =>
      Hive.box<HistoryExpenseModel>(HiveClient.historyBox);
  Box<dynamic> get _settings => Hive.box(HiveClient.settingsBox);

  List<CustomCategory> getAll() => _box.values.toList();

  bool containsKey(String id) => _box.containsKey(id);

  Set<String> keysAsStrings() => _box.keys.map((k) => k.toString()).toSet();

  CustomCategory? getById(String id) => _box.get(id);

  Future<void> put(String id, CustomCategory model) => _box.put(id, model);

  Future<void> putAll(Map<String, CustomCategory> entries) =>
      _box.putAll(entries);

  Future<void> delete(String id) => _box.delete(id);

  Future<void> deleteAll(Iterable<String> ids) => _box.deleteAll(ids);

  Future<void> remapHistoryCategories(Map<String, String> fromTo) async {
    final updates = <String, HistoryExpenseModel>{};
    for (final rec in _history.values) {
      final target = fromTo[rec.categoryId];
      if (target == null) continue;
      updates[rec.id] = rec.copyWith(categoryId: target, isSynced: false);
    }
    if (updates.isNotEmpty) {
      await _history.putAll(updates);
    }
  }

  bool isLegacyHistoryMigrated() => _settings.get(migrationKey) == true;

  Future<void> setLegacyHistoryMigrated() => _settings.put(migrationKey, true);
}
