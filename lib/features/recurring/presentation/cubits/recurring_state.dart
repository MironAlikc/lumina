import 'package:flutter/foundation.dart';
import 'package:lumina/features/recurring/domain/entities/recurring_expense.dart';

@immutable
class RecurringState {
  const RecurringState({
    this.items = const [],
    this.hiddenIds = const {},
    this.isLoading = false,
    this.errorMessage,
  });

  final List<RecurringExpense> items;
  final Set<String> hiddenIds;
  final bool isLoading;
  final String? errorMessage;

  List<RecurringExpense> get visibleItems => [
        for (final item in items)
          if (!hiddenIds.contains(item.id)) item,
      ];

  RecurringState copyWith({
    List<RecurringExpense>? items,
    Set<String>? hiddenIds,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RecurringState(
      items: items ?? this.items,
      hiddenIds: hiddenIds ?? this.hiddenIds,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RecurringState &&
        listEquals(other.items, items) &&
        setEquals(other.hiddenIds, hiddenIds) &&
        other.isLoading == isLoading &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(items),
        Object.hashAll(hiddenIds),
        isLoading,
        errorMessage,
      );
}
