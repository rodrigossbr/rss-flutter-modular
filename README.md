<div align="center">
  <img src="./docs/logo-with-name.png" alt="RSS Flutter Modular" width="240" />
  <h1>RSS Flutter Modular</h1>
  <p><strong>Interactive Advanced Architecture, Routing &amp; Dependency Injection Guide for Flutter Modular v7 — Functional Modules, AutoInjector 2.2 Auto-Dispose, Page-Scoped State, Nested <code>RouterOutlet</code>, Functional Guards &amp; Custom Transitions</strong></p>

  <p><a href="./README.pt-br.md">Leia em Português (PT-BR)</a></p>

  [![Version](https://img.shields.io/badge/Version-2.0.0-brightgreen?style=flat-square)](./CHANGELOG.md)
  [![Live Demo](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-0284c7?style=flat-square&logo=githubpages&logoColor=white)](https://rodrigossbr.github.io/rss-flutter-modular/?lang=en)
  [![Flutter](https://img.shields.io/badge/Flutter-3.50%20Web-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev/)
  [![Flutter Modular](https://img.shields.io/badge/Flutter%20Modular-7.1-0EA5E9?style=flat-square)](https://pub.dev/packages/flutter_modular)
  [![Coverage](https://img.shields.io/badge/Coverage-99.8%25-10B981?style=flat-square)](./tool/generate_coverage_report.dart)
  [![License](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](./LICENSE)
</div>

---

> [!IMPORTANT]
> **About this project:** A hands-on reference guide and live interactive playground covering modern **Flutter Modular v7** architecture in production — functional `createModule`, `AutoInjector 2.2` upward resolution & automatic `dispose()`, page-scoped `provide()` state, nested `RouterOutlet`, functional RBAC guards, custom transitions, copyable Dart snippets, and a live **Modular Telemetry Inspector** drawer.

---

## 🧭 Modular Architecture & Lifecycle

Every route change, feature-scoped DI bind/dispose, and guard evaluation is tracked live via `SandboxSessionService` (open the **Inspetor** drawer in the top bar to follow events in real time):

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

## 📚 Modules Covered in the Interactive Guide

| Route | Topic | What You Can Test Live |
| :--- | :--- | :--- |
| `/guide/overview` | **Modern `createModule()`** | Functional root & feature module composition, `ModularApp(provide: ...)` above `MaterialApp.router`, and shortcuts to every interactive lab. |
| `/guide/di` | **DI Modular & Auto-Dispose** | Live comparison of path-less **`coreModule`** (root singletons resolved upward), feature-scoped **`addSingleton`** (automatically disposed via `Disposable.dispose()` on route exit), and ephemeral **`add<T>()`** factories. |
| `/guide/state` | **Page-Scoped State (`provide`)** | `addChangeNotifier` comparing **`context.watch<T>()`** vs granular **`context.select<T, R>()`** (with live rebuild counters), **`addStream<int>()`** (`StreamValue`), and non-reactive `Disposable` auto-cleanup. |
| `/guide/navigation` | **Navigation, Arguments & Transitions** | `context.navigate()` (URL ownership) vs **`context.pushNamed<String>()`** with `RouteState.arguments` and typed **`context.pop(result)`**, plus `TransitionType.fade` and custom `CustomTransition` presets. |
| `/guide/catalog/:id` + `/details` | **Dynamic Params & Nested `RouterOutlet`** | Dynamic `:id`, query strings (`?currency=BRL\|USD`, `?highlight=true`), fictional sample catalog items, and a nested child `/details` route rendered inside an inner `RouterOutlet`. |
| `/guide/guards` → `/vault` | **Functional Route Guards & RBAC** | Interactive session & role (`viewer` / `admin`) sandbox testing **`vaultAccessGuard`** via `inject<SandboxSessionService>()` with automatic redirects and unlocked `/vault` view. |
| `/guide/:unknown` | **Custom 404 & SPA Fallback** | Captures unmatched routes inside the persistent `AppShell`, paired with GitHub Pages `404.html` + `.nojekyll` deployment setup. |

---

## 🚀 Quick Start

```bash
flutter pub get
flutter run -d chrome
```

## 🧪 Quality & Builds

```bash
dart format --output=none --set-exit-if-changed lib test # Formatting check
flutter analyze                                          # Static analysis (flutter_lints)
flutter test --coverage                                  # Unit & widget tests (LCOV)
dart run tool/generate_coverage_report.dart              # Pure-Dart HTML coverage report
flutter build web --release --base-href "/rss-flutter-modular/" # GitHub Pages Web build
```

<div align="center">
  <hr>
  <p>Developed with 💻 and ☕ by <strong>Rodrigo S. Santos</strong></p>
  <img src="https://img.shields.io/badge/Location-Imbé%2C%20RS-blue?style=flat-square&logo=googlemaps&logoColor=white" alt="Location">
  <a href="mailto:rodrigoss.br%40gmail.com" target="_blank">
    <img src="https://img.shields.io/badge/Email-rodrigoss.br%40gmail.com-green?style=flat-square&logo=gmail&logoColor=white" alt="Email">
  </a>
  <a href="./LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-yellow?style=flat-square&logo=opensourceinitiative&logoColor=white" alt="License: MIT">
  </a>
  <p>© 2026 All rights reserved.</p>
</div>
