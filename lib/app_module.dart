import 'package:flutter_modular/flutter_modular.dart';

import 'core/core_module.dart';
import 'core/utils/modular_transitions.dart';
import 'features/catalog/catalog_module.dart';
import 'features/di_lifecycle/di_lifecycle_module.dart';
import 'features/guards/guards_page.dart';
import 'features/guards/protected_vault_page.dart';
import 'features/guards/vault_access_guard.dart';
import 'features/navigation/navigation_page.dart';
import 'features/navigation/picker_modal_page.dart';
import 'features/not_found/not_found_page.dart';
import 'features/overview/overview_page.dart';
import 'features/scoped_state/scoped_state_models.dart';
import 'features/scoped_state/scoped_state_page.dart';
import 'shared/widgets/app_shell.dart';

/// Root module of **RSS Flutter Modular**.
///
/// Composes the path-less [coreModule] (root-owned singletons), the persistent
/// `/guide` [AppShell] with nested [RouterOutlet] routes and feature modules,
/// guarded `/vault`, and modal transition demonstrations.
final Module appModule = createModule(
  register: (c) {
    c
      ..module(coreModule)
      ..route(
        '/',
        guards: [(_) => '/guide/overview'],
        child: (_, _) => const OverviewPage(),
      )
      ..route(
        '/guide',
        child: (_, _) => const AppShell(),
        children: (c) {
          c
            ..route(
              '/overview',
              transition: TransitionType.fade,
              child: (_, _) => const OverviewPage(),
            )
            ..module(diLifecycleModule)
            ..route(
              '/state',
              transition: TransitionType.fade,
              provide: (s) => s
                ..addChangeNotifier<ScopedCounterViewModel>(
                  ScopedCounterViewModel.new,
                )
                ..addStream<int>(
                  () => Stream<int>.periodic(
                    const Duration(seconds: 1),
                    (tick) => tick + 1,
                  ),
                )
                ..add<PageResource>(PageResource.new),
              child: (_, _) => const ScopedStatePage(),
            )
            ..route(
              '/navigation',
              transition: TransitionType.fade,
              child: (_, _) => const NavigationPage(),
            )
            ..module(catalogModule)
            ..route(
              '/guards',
              transition: TransitionType.fade,
              child: (_, state) => GuardsPage(routeState: state),
            )
            ..route(
              '/:unknown',
              transition: TransitionType.fade,
              child: (_, state) => NotFoundPage(attemptedUri: state.uri),
            );
        },
      )
      ..route(
        '/vault',
        guards: [vaultAccessGuard],
        transition: ModularTransitions.scaleFade,
        child: (_, _) => const ProtectedVaultPage(),
      )
      ..route(
        '/picker',
        transition: ModularTransitions.slideFromRight,
        child: (_, state) => PickerModalPage(routeState: state),
      )
      ..route(
        '/picker-scale',
        transition: ModularTransitions.scaleFade,
        child: (_, state) => PickerModalPage(routeState: state),
      )
      ..route(
        '/picker-fade',
        transition: TransitionType.fade,
        child: (_, state) => PickerModalPage(routeState: state),
      );
  },
);
