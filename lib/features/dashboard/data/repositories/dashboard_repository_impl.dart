import 'package:lumina/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:lumina/features/dashboard/domain/usecases/build_dashboard_summary_usecase.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';

class DashboardRepositoryImpl {
  DashboardRepositoryImpl({
    BuildDashboardSummaryUseCase? buildSummary,
  }) : _buildSummary = buildSummary ?? const BuildDashboardSummaryUseCase();

  final BuildDashboardSummaryUseCase _buildSummary;

  DashboardSummary fromHistoryState(HistoryState state) {
    return _buildSummary(
      totalBalance: state.totalBalance,
      totalIncomes: state.totalIncomes,
      totalExpenses: state.totalExpenses,
      budgetLimit: state.budgetLimit,
    );
  }
}
