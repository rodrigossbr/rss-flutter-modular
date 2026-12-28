# AGENTS.md — RSS Flutter Modular

Persistent AI coding-assistant guidelines for `rss-flutter-modular`, aligned with the official Flutter AI recommendations (`https://docs.flutter.dev/ai/get-started`).

## 1. Tech Stack & Runtime

- **Flutter SDK:** `3.50+` (Web target, Wasm-compatible)
- **Dart SDK:** `3.14+`
- **Routing & DI:** `flutter_modular` `^7.1.1` (`createModule`, `ModularApp`, `RouterOutlet`, `Scoped`/`provide`, `ModularGuard`, `PageTransition`/`CustomTransition`, `inject<T>()`)
- **UI Package:** `package:material_ui/material_ui.dart` (Material Design 3) — **never** import legacy `package:flutter/material.dart` in application code.
- **Web Interop:** `package:web/web.dart` via conditional imports (`*_stub.dart` / `*_web.dart`). Never use `dart:html` or `dart:js`.

## 2. Dart & Flutter MCP Server Workflow

When `dart mcp-server` is connected:
- Use MCP tools for live diagnostics, symbol lookup, `pub.dev` searches, `dart format`, and running tests before falling back to shell commands.
- Resolve all analyzer warnings, lints, and test coverage regressions before finishing a task.

## 3. Repository Architecture

```text
lib/
  main.dart                 # Bootstrap, PathUrlStrategy (Web) & SharedPreferences
  app.dart                  # buildRssModularApp + RssModularApp (ThemeController above MaterialApp)
  app_module.dart           # Root createModule composing coreModule, /guide AppShell, /vault, /picker*
  core/
    core_module.dart        # Path-less shared DI module (root-owned singletons, upward resolution)
    config/                 # AppConfig (compile-time APP_VERSION & external links)
    models/                 # CatalogItem (sample data) & TelemetryEvent
    services/               # SandboxSessionService & CatalogService
    state/                  # ThemeController (app-scoped ChangeNotifier)
    theme/                  # AppBrand & AppTheme (RSS Dev Dark default + Light theme)
    utils/                  # ModularTransitions & Wasm-safe URL launcher
  features/
    overview/               # Guide landing page & architectural map
    di_lifecycle/           # Feature-scoped DI module (/guide/di) proving auto-bind & auto-dispose
    scoped_state/           # Page-scoped provide(): ChangeNotifier (watch vs select), Stream, Disposable
    navigation/             # navigate(), pushNamed<T>() + arguments + pop(result) & CustomTransitions
    catalog/                # Dynamic :id, ?currency, ?highlight & nested child RouterOutlet (/details)
    guards/                 # Functional vaultAccessGuard (RBAC) + ProtectedVaultPage (/vault)
    not_found/              # Custom 404 fallback route (/:unknown)
  shared/
    widgets/                # AppShell, TelemetryDrawer, CodeSnippetCard, SectionHeader, StatusBadge
test/                       # Unit & widget tests targeting ~100% coverage
tool/                       # Pure-Dart LCOV -> HTML coverage report generator
```

## 4. Coding & UI Guidelines

- Prefer `const` constructors, `final` fields, and `withValues(alpha: ...)` (never deprecated `withOpacity`).
- Keep Dark and Light themes high-contrast and prevent `RenderFlex` overflows using `Expanded`, `Flexible`, `Wrap`, and `TextOverflow.ellipsis`.
- Clearly mark fictional sample data with the `Dados Fictícios de Exemplo` badge.

## 5. Verification Commands

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --coverage
dart run tool/generate_coverage_report.dart
flutter build web --release --base-href "/rss-flutter-modular/"
```
