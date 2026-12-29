import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_module.dart';
import 'core/config/app_config.dart';
import 'core/i18n/app_i18n.dart';
import 'core/state/theme_controller.dart';
import 'core/theme/app_theme.dart';

/// Builds the full [ModularApp] root widget (reusable in tests with custom
/// [SharedPreferences], [initialRoute], [initialUri], or [initialLang]).
Widget buildRssModularApp({
  Key? key,
  SharedPreferences? prefs,
  String initialRoute = '/guide/overview',
  Uri? initialUri,
  AppLang? initialLang,
}) {
  return ModularApp(
    key: key,
    module: appModule,
    initialRoute: initialRoute,
    defaultTransition: TransitionType.fade,
    provide: (s) => s
      ..addChangeNotifier<ThemeController>(() => ThemeController(prefs: prefs))
      ..addChangeNotifier<I18nController>(
        () => I18nController(
          prefs: prefs,
          initialUri: initialUri,
          initialLang: initialLang,
        ),
      ),
    child: const RssModularApp(),
  );
}

class RssModularApp extends StatelessWidget {
  const RssModularApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final i18n = context.watch<I18nController>();
    return AppI18nScope(
      controller: i18n,
      child: MaterialApp.router(
        title: AppConfig.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: theme.mode,
        routerConfig: ModularApp.routerConfigOf(context),
      ),
    );
  }
}
