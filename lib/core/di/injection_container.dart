import 'package:get_it/get_it.dart';
import 'package:lumina/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:lumina/features/accounts/domain/repositories/account_repository.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/analytics/domain/usecases/calculate_month_analytics.dart';
import 'package:lumina/features/analytics/presentation/cubits/analytics_cubit.dart';
import 'package:lumina/features/bank_sync/data/monobank_sync_service.dart';
import 'package:lumina/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:lumina/features/budgets/domain/repositories/budget_repository.dart';
import 'package:lumina/features/budgets/presentation/cubits/budgets_cubit.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:lumina/features/goals/data/repositories/goal_repository_impl.dart';
import 'package:lumina/features/goals/domain/repositories/goal_repository.dart';
import 'package:lumina/features/goals/presentation/cubits/goals_cubit.dart';
import 'package:lumina/features/receipts/data/repositories/receipt_repository_impl.dart';
import 'package:lumina/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:lumina/features/pro/data/pro_service.dart';
import 'package:lumina/features/recurring/data/repositories/recurring_repository_impl.dart';
import 'package:lumina/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:lumina/features/recurring/presentation/cubits/recurring_cubit.dart';
import 'package:lumina/features/transactions/data/repositories/history_repository_impl.dart';
import 'package:lumina/features/transactions/domain/repositories/history_repository.dart';
import 'package:lumina/features/transactions/domain/usecases/save_expense_usecase.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton<IAccountRepository>(() => AccountRepositoryImpl());
  sl.registerLazySingleton<IBudgetRepository>(() => BudgetRepositoryImpl());
  sl.registerLazySingleton<IGoalRepository>(() => GoalRepositoryImpl());
  sl.registerLazySingleton<IRecurringRepository>(
    () => RecurringRepositoryImpl(),
  );
  sl.registerLazySingleton<IReceiptRepository>(() => ReceiptRepositoryImpl());
  sl.registerLazySingleton<IHistoryRepository>(() => HistoryRepositoryImpl());
  sl.registerLazySingleton<ProService>(ProService.new);
  sl.registerLazySingleton<MonobankSyncService>(
    () => MonobankSyncService(historyRepository: sl<IHistoryRepository>()),
  );
  sl.registerLazySingleton<SaveExpenseUseCase>(
    () => SaveExpenseUseCase(sl<IHistoryRepository>()),
  );
  sl.registerLazySingleton<CalculateMonthAnalytics>(
    () => const CalculateMonthAnalytics(),
  );

  sl.registerLazySingleton<AccountCubit>(
    () => AccountCubit(sl<IAccountRepository>()),
    dispose: (c) => c.close(),
  );
  sl.registerLazySingleton<HistoryCubit>(
    () => HistoryCubit(
      sl<IHistoryRepository>(),
      accountCubit: sl<AccountCubit>(),
      recurringRepository: sl<IRecurringRepository>(),
    ),
    dispose: (c) => c.close(),
  );
  sl.registerLazySingleton<CategoriesCubit>(
    () => CategoriesCubit(),
    dispose: (c) => c.close(),
  );

  sl.registerFactory<AnalyticsCubit>(
    () => AnalyticsCubit(
      calculateMonthAnalytics: sl<CalculateMonthAnalytics>(),
    ),
  );
  sl.registerFactory<BudgetsCubit>(
    () => BudgetsCubit(sl<IBudgetRepository>()),
  );
  sl.registerFactory<GoalsCubit>(
    () => GoalsCubit(sl<IGoalRepository>()),
  );
  sl.registerFactory<RecurringCubit>(
    () => RecurringCubit(sl<IRecurringRepository>()),
  );
}
