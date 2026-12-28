# Changelog

All notable changes to **RSS Flutter Modular** are documented in this file.

## [2.0.0] - 2026-12-27

### Added
- Complete rewrite targeting **Flutter 3.50**, **Dart 3.14**, **Material Design 3 (`material_ui`)**, and **Flutter Modular v7.1** (`createModule`, `AutoInjector 2.2`, `RouterOutlet`, `Scoped`/`provide`, `ModularGuard`, `CustomTransition`).
- **RSS Dev** visual identity (Royal Cobalt `#1D4ED8` → Ocean Cyan `#0EA5E9` → Emerald `#10B981`) with persistent Dark/Light theme switching via app-scoped `ThemeController` + `SharedPreferences`.
- **7 interactive guide modules**: Overview, DI & Auto-Dispose Lifecycle, Page-Scoped State (`watch` vs `select`, `StreamValue`, `Disposable`), Navigation & Transitions (`pushNamed<T>` + `arguments` + `pop(result)`), Dynamic Params & Nested `RouterOutlet` (`/catalog/:id/details`), Functional RBAC Route Guards (`/vault`), and Custom 404 fallback.
- Live **Modular Telemetry Inspector** drawer displaying real-time `RouteState`, DI bind/dispose events, and guard evaluations.
- Comprehensive unit and widget test suite with pure-Dart LCOV → HTML coverage report generator (`tool/generate_coverage_report.dart`).
- Official Flutter AI configuration (`AGENTS.md`, `GEMINI.md`, `.mcp.json`, `.gemini/settings.json`).
- GitHub Actions CI (`ci.yml`) and automatic GitHub Pages deployment (`deploy-demo.yml`).

## [1.0.0] - 2023-10-01

### Added
- Initial Flutter Modular 6.3 basic routing example.
