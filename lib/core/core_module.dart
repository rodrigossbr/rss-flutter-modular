import 'package:flutter_modular/flutter_modular.dart';

import 'services/catalog_service.dart';
import 'services/sandbox_session_service.dart';

/// Path-less shared DI module (root-owned, never disposed).
///
/// In Flutter Modular v7, including a module WITHOUT a `path` mounts its binds
/// directly into the root injector. Feature modules resolve these dependencies
/// upward automatically (`auto_injector >= 2.2.0`).
final Module coreModule = createModule(
  register: (c) {
    c
      ..addSingleton<SandboxSessionService>(SandboxSessionService.new)
      ..addLazySingleton<CatalogService>(CatalogService.new);
  },
);
