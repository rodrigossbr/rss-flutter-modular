import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-scoped ChangeNotifier provided above [MaterialApp.router] via
/// `ModularApp(provide: ...)`.
class ThemeController extends ChangeNotifier {
  ThemeController({this.prefs}) {
    final saved = prefs?.getString(_storageKey);
    if (saved == 'light') {
      _mode = ThemeMode.light;
    }
  }

  static const String _storageKey = 'rss_flutter_modular_theme';

  final SharedPreferences? prefs;
  ThemeMode _mode = ThemeMode.dark;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> toggleTheme() async {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await prefs?.setString(_storageKey, isDark ? 'dark' : 'light');
  }

  Future<void> setTheme(ThemeMode nextMode) async {
    if (_mode == nextMode) return;
    _mode = nextMode;
    notifyListeners();
    await prefs?.setString(_storageKey, isDark ? 'dark' : 'light');
  }
}
