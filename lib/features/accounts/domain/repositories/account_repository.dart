import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

abstract interface class IAccountRepository {
  Future<List<Account>> loadAccounts();
  Future<List<Account>> addAccount(Account account);
  Future<List<Account>> updateAccount(Account account);
  Future<List<Account>> deleteAccount(String id);
  Future<List<Account>> processTransaction(HistoryExpenseModel transaction);
  Future<List<Account>> rollbackTransaction(HistoryExpenseModel transaction);
  Future<List<Account>> replaceTransaction(
    HistoryExpenseModel oldTransaction,
    HistoryExpenseModel newTransaction,
  );
}
