import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/telemetry_event.dart';
import '../../core/services/sandbox_session_service.dart';

/// Page-scoped [ChangeNotifier] provided via `route(provide: ...)`.
///
/// Automatically disposed by Modular when `/guide/state` unmounts.
class ScopedCounterViewModel extends ChangeNotifier {
  int _count = 0;
  String _label = 'Estado inicial';

  int get count => _count;
  String get label => _label;

  void increment() {
    _count++;
    notifyListeners();
  }

  void toggleLabel() {
    _label = _label == 'Estado inicial'
        ? 'Nota atualizada (count inalterado)'
        : 'Estado inicial';
    notifyListeners();
  }

  void reset() {
    _count = 0;
    _label = 'Estado inicial';
    notifyListeners();
  }
}

/// Non-reactive page-scoped resource implementing [Disposable].
///
/// Registered with `s.add<PageResource>(PageResource.new)` and cleaned up
/// automatically on route unmount without needing a ChangeNotifier.
class PageResource implements Disposable {
  PageResource(this._session) : resourceId = 'res-${++_sequence}' {
    _session.record(
      category: TelemetryCategory.state,
      title: 'PageResource montado ($resourceId)',
      detail: 'provide: s.add<PageResource>() vinculado ao ciclo da página',
    );
  }

  static int _sequence = 0;

  final SandboxSessionService _session;
  final String resourceId;
  bool disposed = false;

  @override
  void dispose() {
    disposed = true;
    _session.record(
      category: TelemetryCategory.diDispose,
      title: 'PageResource descartado ($resourceId)',
      detail: 'dispose() chamado automaticamente ao desmontar /guide/state',
    );
  }
}
