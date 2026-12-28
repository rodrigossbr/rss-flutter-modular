import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../models/telemetry_event.dart';

/// Root-owned shared service registered inside [coreModule].
///
/// Demonstrates Flutter Modular v7 upward resolution: every feature module and
/// route guard can access this singleton via `inject<SandboxSessionService>()`
/// or constructor injection without ever disposing it between route changes.
class SandboxSessionService extends ChangeNotifier {
  static const int maxEvents = 40;

  bool _hasVaultAccess = false;
  String _activeRole = 'viewer';
  int _nextEventId = 1;
  bool _disposed = false;
  bool _pendingNotify = false;
  final List<TelemetryEvent> _events = [];

  bool get hasVaultAccess => _hasVaultAccess;
  String get activeRole => _activeRole;
  bool get isAdmin => _activeRole == 'admin';
  List<TelemetryEvent> get events => List.unmodifiable(_events);

  void setVaultAccess(bool allowed) {
    if (_hasVaultAccess == allowed) return;
    _hasVaultAccess = allowed;
    record(
      category: TelemetryCategory.guard,
      title: allowed ? 'Acesso /vault liberado' : 'Acesso /vault bloqueado',
      detail: 'SandboxSessionService.hasVaultAccess = $allowed',
    );
  }

  void setRole(String role) {
    if (_activeRole == role) return;
    _activeRole = role;
    record(
      category: TelemetryCategory.guard,
      title: 'Role ativa alterada',
      detail: 'SandboxSessionService.activeRole = "$role"',
    );
  }

  void record({
    required TelemetryCategory category,
    required String title,
    required String detail,
  }) {
    _events.insert(
      0,
      TelemetryEvent(
        id: _nextEventId++,
        category: category,
        title: title,
        detail: detail,
        timestamp: DateTime.now(),
      ),
    );
    if (_events.length > maxEvents) {
      _events.removeRange(maxEvents, _events.length);
    }
    _notifySafely();
  }

  void clearEvents() {
    if (_events.isEmpty) return;
    _events.clear();
    _notifySafely();
  }

  /// Avoids triggering `setState() called during build` when feature-scoped
  /// binds or page-scoped resources log creation/disposal during mount/unmount.
  void _notifySafely() {
    if (_disposed) return;
    try {
      final binding = SchedulerBinding.instance;
      if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
        if (!_pendingNotify) {
          _pendingNotify = true;
          binding.addPostFrameCallback((_) {
            _pendingNotify = false;
            if (!_disposed) notifyListeners();
          });
        }
        return;
      }
    } catch (_) {
      // Pure unit test without a Flutter SchedulerBinding initialized.
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
