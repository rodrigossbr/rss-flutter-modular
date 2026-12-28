import 'package:flutter_modular/flutter_modular.dart';

import '../../core/models/telemetry_event.dart';
import '../../core/services/sandbox_session_service.dart';

/// Feature-scoped singleton registered inside `diLifecycleModule`.
///
/// Automatically instantiated when entering `/guide/di` and disposed via
/// [Disposable.dispose] the exact moment `/guide/di` leaves the RouterOutlet.
/// Notice how [SandboxSessionService] is injected directly via constructor
/// through AutoInjector upward resolution from `coreModule`.
class FeatureSessionTracker implements Disposable {
  FeatureSessionTracker(this._session)
    : instanceId = 'mod-${++_sequence}',
      createdAt = DateTime.now() {
    _session.record(
      category: TelemetryCategory.diBind,
      title: 'FeatureSingleton criado ($instanceId)',
      detail: 'diLifecycleModule montado em /guide/di (auto-bind)',
    );
  }

  static int _sequence = 0;

  final SandboxSessionService _session;
  final String instanceId;
  final DateTime createdAt;
  int accessCount = 0;
  bool isDisposed = false;

  int recordAccess() {
    accessCount++;
    return accessCount;
  }

  @override
  void dispose() {
    isDisposed = true;
    _session.record(
      category: TelemetryCategory.diDispose,
      title: 'FeatureSingleton descartado ($instanceId)',
      detail: 'dispose() automático disparado ao sair de /guide/di',
    );
  }
}

/// Factory-registered bind (`c.add<EphemeralToken>(EphemeralToken.new)`).
///
/// Every call to `inject<EphemeralToken>()` produces a brand-new instance.
class EphemeralToken {
  EphemeralToken() : tokenId = 'tok-${++_sequence}', createdAt = DateTime.now();

  static int _sequence = 0;

  final String tokenId;
  final DateTime createdAt;
}
