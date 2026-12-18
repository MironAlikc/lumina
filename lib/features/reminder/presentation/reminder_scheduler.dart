import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/core/services/notification_service.dart';
import 'package:lumina/features/reminder/data/reminder_service.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// Keeps the evening reminder in step with the day: moved to tomorrow as
/// soon as something is logged today, rescheduled when the app comes back
/// (new day, summer/winter time, changed language). Tapping the reminder
/// opens the "add expense" screen.
class ReminderScheduler extends StatefulWidget {
  const ReminderScheduler({super.key, required this.child});

  final Widget child;

  @override
  State<ReminderScheduler> createState() => _ReminderSchedulerState();
}

class _ReminderSchedulerState extends State<ReminderScheduler>
    with WidgetsBindingObserver {
  final _reminder = ReminderService.instance;
  final _notifications = NotificationService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reminder.config.addListener(_reschedule);
    _notifications.onOpenAdd = _openAdd;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _reschedule();
      final payload = await _notifications.takeLaunchPayload();
      if (payload == NotificationService.openAddPayload) _openAdd();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reminder.config.removeListener(_reschedule);
    if (_notifications.onOpenAdd == _openAdd) _notifications.onOpenAdd = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reschedule();
  }

  void _openAdd() {
    if (!mounted) return;
    context.pushNamed('add-transaction');
  }

  void _reschedule() {
    if (!mounted) return;
    final config = _reminder.config.value;
    if (!config.enabled) {
      _notifications.cancel(ReminderService.notificationId);
      return;
    }
    final loc = AppLocalizations.of(context);
    if (loc == null) return;
    final now = DateTime.now();
    final records = context.read<HistoryCubit>().state.allRecords;
    final loggedToday = records.any(
      (r) =>
          r.date.year == now.year &&
          r.date.month == now.month &&
          r.date.day == now.day,
    );
    _notifications.scheduleDaily(
      id: ReminderService.notificationId,
      title: loc.reminderNotifTitle,
      body: loc.reminderNotifBody,
      firstAt: ReminderService.nextFire(
        config,
        now: now,
        loggedToday: loggedToday,
      ),
      payload: NotificationService.openAddPayload,
    );
  }

  bool _loggedTodayChanged(HistoryState a, HistoryState b) {
    bool logged(HistoryState s) {
      final now = DateTime.now();
      return s.allRecords.any(
        (r) =>
            r.date.year == now.year &&
            r.date.month == now.month &&
            r.date.day == now.day,
      );
    }

    return logged(a) != logged(b);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HistoryCubit, HistoryState>(
      listenWhen: _loggedTodayChanged,
      listener: (_, __) => _reschedule(),
      child: widget.child,
    );
  }
}
