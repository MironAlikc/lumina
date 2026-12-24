import 'package:hive/hive.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

part 'history_expense_model.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  income,
  @HiveField(1)
  expense,
  @HiveField(2)
  transfer,
}

@HiveType(typeId: 1)
class HistoryExpenseModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final DateTime date;
  @HiveField(2)
  final String productName;
  @HiveField(3)
  final double price;
  // Field 4 held a cloud sync flag; do not reuse the number.
  @HiveField(5)
  final String categoryId;
  @HiveField(6)
  final TransactionType type;
  @HiveField(7)
  final String? categoryName;
  @HiveField(8)
  final String? accountId;
  @HiveField(9)
  final String? targetAccountId;

  HistoryExpenseModel({
    required this.id,
    required this.date,
    required this.productName,
    required this.price,
    required this.categoryId,
    this.type = TransactionType.expense,
    this.categoryName,
    this.accountId,
    this.targetAccountId,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;
  bool get isTransfer => type == TransactionType.transfer;

  HistoryExpenseModel copyWith({
    String? id,
    DateTime? date,
    String? productName,
    double? price,
    String? categoryId,
    TransactionType? type,
    String? categoryName,
    String? accountId,
    String? targetAccountId,
  }) {
    return HistoryExpenseModel(
      id: id ?? this.id,
      date: date ?? this.date,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      categoryName: categoryName ?? this.categoryName,
      accountId: accountId ?? this.accountId,
      targetAccountId: targetAccountId ?? this.targetAccountId,
    );
  }

  HistoryExpense toEntity() => HistoryExpense(
        id: id,
        date: date,
        productName: productName,
        price: price,
        category: categoryId,
        type: type.name,
        accountId: accountId,
        targetAccountId: targetAccountId,
      );

  factory HistoryExpenseModel.fromEntity(HistoryExpense entity) {
    final parsedType = switch (entity.type) {
      'income' => TransactionType.income,
      'transfer' => TransactionType.transfer,
      _ => TransactionType.expense,
    };

    return HistoryExpenseModel(
      id: entity.id,
      date: entity.date,
      productName: entity.productName,
      price: entity.price,
      categoryId: entity.category,
      categoryName: null,
      type: parsedType,
      accountId: entity.accountId,
      targetAccountId: entity.targetAccountId,
    );
  }
}
