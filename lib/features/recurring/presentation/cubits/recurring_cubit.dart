import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/recurring/domain/entities/recurring_expense.dart';
import 'package:lumina/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:lumina/features/recurring/presentation/cubits/recurring_state.dart';

class RecurringCubit extends Cubit<RecurringState> {
  RecurringCubit(this._repository)
      : super(const RecurringState(isLoading: true)) {
    _subscribe();
  }

  final IRecurringRepository _repository;
  StreamSubscription<List<RecurringExpense>>? _subscription;

  void _subscribe() {
    _subscription?.cancel();
    _subscription = _repository.watchRecurring().listen(
      (items) {
        if (!isClosed) {
          emit(state.copyWith(
              items: items, isLoading: false, errorMessage: null));
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('watchRecurring failed: $error\n$stackTrace');
        if (!isClosed) {
          emit(
            state.copyWith(
              isLoading: false,
              errorMessage: error.toString(),
            ),
          );
        }
      },
    );
  }

  Future<void> addRecurring({
    required String productName,
    required double price,
    required String categoryId,
    required bool isIncome,
    required int dayOfMonth,
    String? accountId,
  }) async {
    await _repository.addRecurring(
      productName: productName,
      price: price,
      categoryId: categoryId,
      isIncome: isIncome,
      dayOfMonth: dayOfMonth,
      accountId: accountId,
    );
  }

  Future<void> update({
    required String id,
    required String productName,
    required double price,
    required String categoryId,
    required bool isIncome,
    required int dayOfMonth,
    String? accountId,
  }) async {
    await _repository.update(
      id: id,
      productName: productName,
      price: price,
      categoryId: categoryId,
      isIncome: isIncome,
      dayOfMonth: dayOfMonth,
      accountId: accountId,
    );
  }

  Future<void> deleteWithUndo(RecurringExpense item) async {
    final updatedHidden = {...state.hiddenIds, item.id};
    emit(state.copyWith(hiddenIds: updatedHidden));

    try {
      await _repository.delete(item.id);
    } catch (e, st) {
      debugPrint('deleteRecurring failed: $e\n$st');
      if (!isClosed) {
        final reverted = {...state.hiddenIds}..remove(item.id);
        emit(state.copyWith(hiddenIds: reverted));
      }
      rethrow;
    }
  }

  Future<void> restore(RecurringExpense item) async {
    await _repository.restore(item);
    if (!isClosed) {
      final updatedHidden = {...state.hiddenIds}..remove(item.id);
      emit(state.copyWith(hiddenIds: updatedHidden));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
