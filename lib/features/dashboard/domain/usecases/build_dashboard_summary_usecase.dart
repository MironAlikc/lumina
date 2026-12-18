import 'package:lumina/features/dashboard/domain/entities/dashboard_summary.dart';

class BuildDashboardSummaryUseCase {
  const BuildDashboardSummaryUseCase();

  DashboardSummary call({
    required double totalBalance,
    required double totalIncomes,
    required double totalExpenses,
    required double budgetLimit,
  }) {
    return DashboardSummary(
      balance: totalBalance,
      income: totalIncomes,
      expenses: totalExpenses,
      budgetLimit: budgetLimit,
    );
  }
}
