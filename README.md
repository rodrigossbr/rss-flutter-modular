<div align="center">

<img src="docs/logo-icon.png" alt="RSS Flutter Modular" width="112" />

# RSS Flutter Modular

**Interactive Advanced Architecture, Routing & Dependency Injection Guide for Flutter Modular v7**

[![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50%2B-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart 3.14](https://img.shields.io/badge/Dart-3.14%2B-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Flutter Modular 7.1](https://img.shields.io/badge/flutter__modular-7.1-0EA5E9?style=flat-square)](https://pub.dev/packages/flutter_modular)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)](LICENSE)

[Live Interactive Demo (GitHub Pages)](https://rodrigossbr.github.io/rss-flutter-modular/) · [Versão em Português](README.pt-br.md) · [Changelog](CHANGELOG.md)

</div>

---

## Overview

**RSS Flutter Modular** is an interactive, deeply explanatory **Flutter Web** architectural guide built with **Flutter 3.50**, **Dart 3.14**, **Material Design 3 (`material_ui`)**, and **Flutter Modular v7.1** (`createModule`, `AutoInjector 2.2`, `RouterOutlet`, page-scoped `provide()`, functional `ModularGuard`, and `CustomTransition`).

Every topic combines live interactive controls, a real-time **Modular Telemetry Inspector** drawer (`RouteState`, DI binds, automatic `dispose()`, and guard redirects), and copyable Dart code snippets.

---

## Architecture

```mermaid
flowchart TB
  App["ModularApp (ThemeController app-scoped)"] --> Router["MaterialApp.router (ModularApp.routerConfigOf)"]
  Router --> Core["coreModule (path-less / Root Singletons)"]
  Router --> Guide["/guide — AppShell + RouterOutlet"]
  Router --> Vault["/vault — vaultAccessGuard (RBAC)"]
  Router --> Picker["/picker* — CustomTransition + pop(result)"]
  Guide --> Overview["/guide/overview"]
  Guide --> DI["/guide/di — diLifecycleModule (Auto-Dispose)"]
  Guide --> State["/guide/state — provide() watch/select/Stream/Disposable"]
  Guide --> Nav["/guide/navigation — navigate & pushNamed"]
  Guide --> Cat["/guide/catalog/:id — catalogModule + Inner RouterOutlet (/details)"]
  Guide --> Guards["/guide/guards — Session & Role Sandbox"]
  Guide --> NF["/guide/:unknown — Custom 404 Fallback"]
```

---

## Interactive Modules

| Module | Route | Concepts Demonstrated |
| :--- | :--- | :--- |
| **Overview** | `/guide/overview` | `createModule` anatomy, root vs feature modules, quick navigation |
| **DI & Lifecycle** | `/guide/di` | Path-less `coreModule` (upward resolution), feature-scoped `addSingleton` with automatic `Disposable.dispose()`, and ephemeral `add<T>()` factories |
| **Page-Scoped State** | `/guide/state` | `provide()` with `addChangeNotifier`, `context.watch<T>()` vs granular `context.select<T, R>()` (live rebuild counters), `addStream<int>()`, and `Disposable` cleanup |
| **Navigation & Transitions** | `/guide/navigation` | `context.navigate()`, `context.pushNamed<String>()` with `RouteState.arguments` and typed `context.pop(result)`, `TransitionType.fade`, and `CustomTransition` presets |
| **Params & Nested Outlet** | `/guide/catalog/:id` | Dynamic `:id`, `?currency=BRL\|USD`, `?highlight=true`, fictional sample catalog items, and nested child `/details` inside an inner `RouterOutlet` |
| **Route Guards & RBAC** | `/guide/guards` → `/vault` | Functional `ModularGuard` using `inject<SandboxSessionService>()` to enforce authentication + `admin` role with automatic redirect |
| **Custom 404** | `/guide/:unknown` | Fallback route inside the persistent shell preserving navigation |

---

## Running Locally

```bash
# 1. Install dependencies
flutter pub get

# 2. Run in Chrome
flutter run -d chrome

# 3. Verify formatting, lint, tests & HTML coverage report
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --coverage
dart run tool/generate_coverage_report.dart

# 4. Build for GitHub Pages
flutter build web --release --base-href "/rss-flutter-modular/"
```

---

## License

MIT © 2026 [Rodrigo S. Santos](https://github.com/rodrigossbr) — Imbé, RS, Brazil.
