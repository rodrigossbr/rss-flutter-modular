import 'package:flutter_modular/flutter_modular.dart';

import 'di_lifecycle_page.dart';
import 'di_lifecycle_services.dart';

/// Feature module mounted at `/di` inside `/guide`.
///
/// Because it declares `path: '/di'`, all binds registered here are
/// feature-scoped: created when entering `/guide/di` and disposed automatically
/// when navigating away.
final Module diLifecycleModule = createModule(
  path: '/di',
  register: (c) {
    c
      ..addSingleton<FeatureSessionTracker>(FeatureSessionTracker.new)
      ..add<EphemeralToken>(EphemeralToken.new)
      ..route('/', child: (ctx, state) => const DiLifecyclePage());
  },
);
