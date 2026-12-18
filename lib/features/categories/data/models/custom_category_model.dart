import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:lumina/features/categories/domain/entities/category_entity.dart';
import 'package:lumina/l10n/app_localizations.dart';

part 'custom_category_model.g.dart';

@HiveType(typeId: 2)
class CustomCategory extends HiveObject {
  CustomCategory({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.type,
  });

  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String iconKey;
  @HiveField(3)
  final int colorHex;
  @HiveField(4)
  final String type;

  static const typeExpense = CategoryEntity.typeExpense;
  static const typeIncome = CategoryEntity.typeIncome;
  static const typeTransfer = CategoryEntity.typeTransfer;
  static const transferId = CategoryEntity.transferId;

  bool get isIncome => type == typeIncome;
  bool get isTransfer => type == typeTransfer;
  bool get isDefault => CategoryEntity.defaultIds.contains(id);

  Color get color => Color(0xFF000000 | (colorHex & 0xFFFFFF));

  IconData get icon => CategoryEntity.icons[iconKey] ?? Icons.category_rounded;

  String localizedName(AppLocalizations loc) => toEntity().localizedName(loc);

  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      iconKey: iconKey,
      colorHex: colorHex,
      type: type,
    );
  }

  factory CustomCategory.fromEntity(CategoryEntity entity) {
    return CustomCategory(
      id: entity.id,
      name: entity.name,
      iconKey: entity.iconKey,
      colorHex: entity.colorHex,
      type: entity.type,
    );
  }

  CustomCategory copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorHex,
    String? type,
  }) {
    return CustomCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      type: type ?? this.type,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomCategory &&
          other.id == id &&
          other.name == name &&
          other.iconKey == iconKey &&
          other.colorHex == colorHex &&
          other.type == type;

  @override
  int get hashCode => Object.hash(id, name, iconKey, colorHex, type);

  static List<CustomCategory> defaults() =>
      CategoryEntity.defaults().map(CustomCategory.fromEntity).toList();
}
