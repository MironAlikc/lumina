import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/accounts/domain/repositories/account_repository.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_state.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

class AccountInUseException implements Exception {
  const AccountInUseException(this.accountId);
  final String accountId;

  @override
  String toString() => 'Account $accountId has transactions';
}

class AccountCubit extends Cubit<AccountState> {
  AccountCubit(this._repository) : super(const AccountState()) {
    loadAccounts();
  }

  final IAccountRepository _repository;
  bool _loading = false;

  Future<void> loadAccounts() async {
    if (_loading || isClosed) return;
    _loading = true;
    emit(state.copyWith(isLoading: true));
    try {
      final accounts = await _repository.loadAccounts();
      if (isClosed) return;
      emit(state.copyWith(accounts: accounts, isLoading: false));
    } catch (e, st) {
      debugPrint('Failed to load accounts: $e\n$st');
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      }
    } finally {
      _loading = false;
    }
  }

  Future<void> addAccount(Account account) async {
    try {
      final accounts = await _repository.addAccount(account);
      _emitAccounts(accounts);
    } catch (e, st) {
      debugPrint('addAccount failed: $e\n$st');
      _emitError(e);
      rethrow;
    }
  }

  Future<void> updateAccount(Account account) async {
    try {
      final accounts = await _repository.updateAccount(account);
      _emitAccounts(accounts);
    } catch (e, st) {
      debugPrint('updateAccount failed: $e\n$st');
      _emitError(e);
      rethrow;
    }
  }

  Future<void> deleteAccount(String id) async {
    try {
      final accounts = await _repository.deleteAccount(id);
      _emitAccounts(accounts);
    } on AccountInUseException {
      rethrow;
    } catch (e, st) {
      debugPrint('deleteAccount failed: $e\n$st');
      _emitError(e);
      rethrow;
    }
  }

  Future<void> processTransaction(HistoryExpenseModel t) async {
    final accounts = await _repository.processTransaction(t);
    _emitAccounts(accounts);
  }

  Future<void> rollbackTransaction(HistoryExpenseModel t) async {
    final accounts = await _repository.rollbackTransaction(t);
    _emitAccounts(accounts);
  }

  Future<void> replaceTransaction(
    HistoryExpenseModel oldT,
    HistoryExpenseModel newT,
  ) async {
    final accounts = await _repository.replaceTransaction(oldT, newT);
    _emitAccounts(accounts);
  }

  void _emitAccounts(List<Account> accounts) {
    if (isClosed) return;
    emit(state.copyWith(accounts: accounts, isLoading: false));
  }

  void _emitError(Object e) {
    if (isClosed) return;
    emit(state.copyWith(errorMessage: e.toString()));
  }
}
