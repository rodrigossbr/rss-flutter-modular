import 'package:flutter_modular/flutter_modular.dart';

import '../../core/models/telemetry_event.dart';
import '../../core/services/sandbox_session_service.dart';

/// Functional [ModularGuard] protecting `/vault`.
///
/// Uses `inject<SandboxSessionService>()` directly from the live Modular graph.
/// Returns `null` to allow navigation, or a redirect path with query metadata
/// when access is denied.
String? vaultAccessGuard(RouteState state) {
  final session = inject<SandboxSessionService>();
  if (!session.hasVaultAccess) {
    session.record(
      category: TelemetryCategory.guard,
      title: 'Guard bloqueou ${state.uri.path}',
      detail: 'Motivo: sessão não autenticada -> redirect /guide/guards',
    );
    return '/guide/guards?blocked=true&reason=auth';
  }
  if (!session.isAdmin) {
    session.record(
      category: TelemetryCategory.guard,
      title: 'Guard bloqueou ${state.uri.path} (RBAC)',
      detail: 'Role "${session.activeRole}" sem permissão admin -> redirect',
    );
    return '/guide/guards?blocked=true&reason=role';
  }
  session.record(
    category: TelemetryCategory.guard,
    title: 'Guard liberou ${state.uri.path}',
    detail: 'Sessão ativa + role admin verificados com sucesso',
  );
  return null;
}
