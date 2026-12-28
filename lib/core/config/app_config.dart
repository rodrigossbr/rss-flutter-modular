class AppConfig {
  const AppConfig._();

  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '2.0.0',
  );

  static const String appTitle = 'RSS Flutter Modular';
  static const String githubUrl =
      'https://github.com/rodrigossbr/rss-flutter-modular';
  static const String modularDocsUrl = 'https://modular.flutterando.com.br';
  static const String pubDevUrl = 'https://pub.dev/packages/flutter_modular';
}
