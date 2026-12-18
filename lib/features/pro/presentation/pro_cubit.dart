import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/pro/data/pro_service.dart';

/// `true` when Lumina Pro is active. Single source of truth for gating.
class ProCubit extends Cubit<bool> {
  ProCubit(this._service) : super(ProService.unlockedLocally) {
    _service.listen(_set);
    refresh();
  }

  final ProService _service;

  Future<void> refresh() async => _set(await _service.isPro());

  void _set(bool value) {
    if (!isClosed && value != state) emit(value);
  }

  /// After a successful purchase / restore, without waiting for the listener.
  void markPro() => _set(true);
}
