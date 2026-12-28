import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_module.dart';
import 'core/config/app_config.dart';
import 'core/state/theme_controller.dart';
import 'core/theme/app_theme.dart';

/// Builds the full [ModularApp] root widget (reusable in tests with custom
/// [SharedPreferences] or [initialRoute]).
Widget buildRssModularApp({
  Key? key,
  SharedPreferences? prefs,
  String initialRoute = '/guide/overview',
}) {
  return ModularApp(
    key: key,
    module: appModule,
    initialRoute: initialRoute,
    defaultTransition: TransitionType.fade,
    provide: (s) => s.addChangeNotifier<ThemeController>(
      () => ThemeController(prefs: prefs),
    ),
    child: const RssModularApp(),
  );
}

class RssModularApp extends StatelessWidget {
  const RssModularApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    return MaterialApp.router(
      title: AppConfig.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: theme.mode,
      routerConfig: ModularApp.routerConfigOf(context),
    );
  }
}
