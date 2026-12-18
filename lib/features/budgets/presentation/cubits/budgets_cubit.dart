import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/budgets/domain/entities/budget.dart';
import 'package:lumina/features/budgets/domain/repositories/budget_repository.dart';
import 'package:lumina/features/budgets/presentation/cubits/budgets_state.dart';

class BudgetsCubit extends Cubit<BudgetsState> {
  BudgetsCubit(this._repository)
      : super(
          BudgetsState(
            period: DateTime(DateTime.now().year, DateTime.now().month),
            isLoading: true,
          ),
        ) {
    _subscribe();
  }

  final IBudgetRepository _repository;
  StreamSubscription<List<Budget>>? _subscription;

  void _subscribe() {
    _subscription?.cancel();
    if (isClosed) return;
    emit(state.copyWith(isLoading: true, errorMessage: null));

    _subscription = _repository
        .watchBudgetsForMonth(
      month: state.period.month,
      year: state.period.year,
    )
        .listen(
      (budgets) {
        if (!isClosed) {
          emit(
            state.copyWith(
              budgets: budgets,
              isLoading: false,
              errorMessage: null,
            ),
          );
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('watchBudgetsForMonth failed: $error\n$stackTrace');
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

  void shiftMonth(int delta) {
    final next = DateTime(state.period.year, state.period.month + delta);
    if (next == state.period) return;
    emit(state.copyWith(period: next, hiddenIds: const {}));
    _subscribe();
  }

  Future<void> setBudget({
    required String categoryId,
    required double limitAmount,
  }) async {
    await _repository.setBudget(
      categoryId: categoryId,
      limitAmount: limitAmount,
      month: state.period.month,
      year: state.period.year,
    );
  }

  Future<void> deleteBudgetWithUndo(Budget budget) async {
    final updatedHidden = {...state.hiddenIds, budget.id};
    emit(state.copyWith(hiddenIds: updatedHidden));

    try {
      await _repository.deleteBudget(budget.id);
    } catch (e, st) {
      debugPrint('deleteBudget failed: $e\n$st');
      if (!isClosed) {
        final reverted = {...state.hiddenIds}..remove(budget.id);
        emit(state.copyWith(hiddenIds: reverted));
      }
      rethrow;
    }
  }

  Future<void> restoreBudget(Budget budget) async {
    await _repository.restoreBudget(budget);
    if (!isClosed) {
      final updatedHidden = {...state.hiddenIds}..remove(budget.id);
      emit(state.copyWith(hiddenIds: updatedHidden));
    }
  }

  Future<int> copyFromPreviousMonth() {
    return _repository.copyFromPreviousMonth(
      month: state.period.month,
      year: state.period.year,
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
