import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/core/constants/app_tabs.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/core/widgets/lumina_nav_bar_widget.dart';
import 'package:lumina/features/bank_sync/presentation/monobank_auto_sync.dart';
import 'package:lumina/features/home_widget/home_widget_sync.dart';
import 'package:lumina/features/reminder/presentation/reminder_scheduler.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.shell});

  final StatefulNavigationShell shell;

  AppTab _tabAt(int index) {
    if (index < 0 || index >= AppTab.values.length) {
      return AppTab.values.first;
    }
    return AppTab.values[index];
  }

  void _handleTabSelected(AppTab tab, int currentIndex) {
    final targetIndex = tab.index.clamp(0, AppTab.values.length - 1);
    shell.goBranch(
      targetIndex,
      initialLocation: targetIndex == currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final index = shell.currentIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? LuminaColors.darkBackground : LuminaColors.background;
    final navBarGap = LuminaDimensions.navBarGap(context);

    return HomeWidgetSync(
        child: ReminderScheduler(
            child: MonobankAutoSync(
      child: PopScope(
        canPop: index == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            shell.goBranch(0);
          }
        },
        child: Scaffold(
          backgroundColor: bgColor,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Positioned.fill(child: shell),
              // Content fades out behind the bar instead of peeking out
              // from under it.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: LuminaDimensions.navBarSpace(context),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, 0.6],
                        colors: [bgColor.withValues(alpha: 0), bgColor],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: navBarGap,
                child: Align(
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: LuminaNavBarWidget(
                        activeTab: _tabAt(index),
                        onTabSelected: (tab) => _handleTabSelected(tab, index),
                        onAddPressed: () => context.push('/add-transaction'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    )));
  }
}
