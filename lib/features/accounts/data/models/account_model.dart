import 'package:hive/hive.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';

part 'account_model.g.dart';

@HiveType(typeId: 6)
class AccountModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double balance;

  @HiveField(3)
  final String iconCode;

  @HiveField(4)
  final int colorValue;

  // Field 5 held a cloud sync flag; do not reuse the number.

  AccountModel({
    required this.id,
    required this.name,
    required this.balance,
    required this.iconCode,
    required this.colorValue,
  });

  Account toEntity() => Account(
        id: id,
        name: name,
        balance: balance,
        iconCode: iconCode,
        colorValue: colorValue,
      );

  factory AccountModel.fromEntity(Account entity) => AccountModel(
        id: entity.id,
        name: entity.name,
        balance: entity.balance,
        iconCode: entity.iconCode,
        colorValue: entity.colorValue,
      );

  AccountModel copyWith({
    String? id,
    String? name,
    double? balance,
    String? iconCode,
    int? colorValue,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}
