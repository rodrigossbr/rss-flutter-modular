<div align="center">

<img src="docs/logo-icon.png" alt="RSS Flutter Modular" width="112" />

# RSS Flutter Modular

**Guia Interativo Avançado de Arquitetura, Rotas e Injeção de Dependência com Flutter Modular v7**

[![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50%2B-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart 3.14](https://img.shields.io/badge/Dart-3.14%2B-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Flutter Modular 7.1](https://img.shields.io/badge/flutter__modular-7.1-0EA5E9?style=flat-square)](https://pub.dev/packages/flutter_modular)
[![Licença: MIT](https://img.shields.io/badge/Licen%C3%A7a-MIT-10B981?style=flat-square)](LICENSE)

[Demo Interativa (GitHub Pages)](https://rodrigossbr.github.io/rss-flutter-modular/) · [English Version](README.md) · [Changelog](CHANGELOG.md)

</div>

---

## Visão Geral

O **RSS Flutter Modular** é um guia interativo avançado em **Flutter Web** construído com **Flutter 3.50**, **Dart 3.14**, **Material Design 3 (`material_ui`)** e **Flutter Modular v7.1** (`createModule`, `AutoInjector 2.2`, `RouterOutlet`, estado page-scoped com `provide()`, `ModularGuard` funcional e `CustomTransition`).

Cada módulo combina controles interativos ao vivo, um **Inspetor Modular** em tempo real (`RouteState`, binds de DI, `dispose()` automático e redirecionamentos de guards) e trechos de código Dart prontos para copiar.

---

## Arquitetura

```mermaid
flowchart TB
  App["ModularApp (ThemeController app-scoped)"] --> Router["MaterialApp.router (ModularApp.routerConfigOf)"]
  Router --> Core["coreModule (sem path / Singletons Raiz)"]
  Router --> Guide["/guide — AppShell + RouterOutlet"]
  Router --> Vault["/vault — vaultAccessGuard (RBAC)"]
  Router --> Picker["/picker* — CustomTransition + pop(result)"]
  Guide --> Overview["/guide/overview"]
  Guide --> DI["/guide/di — diLifecycleModule (Auto-Dispose)"]
  Guide --> State["/guide/state — provide() watch/select/Stream/Disposable"]
  Guide --> Nav["/guide/navigation — navigate & pushNamed"]
  Guide --> Cat["/guide/catalog/:id — catalogModule + RouterOutlet interno (/details)"]
  Guide --> Guards["/guide/guards — Sandbox de Sessão & Role"]
  Guide --> NF["/guide/:unknown — Fallback 404 Customizado"]
```

---

## Módulos Interativos

| Módulo | Rota | Conceitos Demonstrados |
| :--- | :--- | :--- |
| **Visão Geral** | `/guide/overview` | Anatomia do `createModule`, módulos raiz vs feature e atalhos rápidos |
| **DI & Ciclo de Vida** | `/guide/di` | `coreModule` sem path (resolução upward), `addSingleton` de feature com `Disposable.dispose()` automático ao sair e factories `add<T>()` |
| **Estado por Rota** | `/guide/state` | `provide()` com `addChangeNotifier`, `context.watch<T>()` vs `context.select<T, R>()` (contadores de rebuild ao vivo), `addStream<int>()` e `Disposable` |
| **Navegação & Transições** | `/guide/navigation` | `context.navigate()`, `context.pushNamed<String>()` com `RouteState.arguments` e retorno tipado via `context.pop(result)`, `TransitionType.fade` e `CustomTransition` |
| **Parâmetros & Outlet** | `/guide/catalog/:id` | Path param `:id`, query `?currency=BRL\|USD`, `?highlight=true`, catálogo fictício de exemplo e rota filha `/details` em um `RouterOutlet` aninhado |
| **Route Guards & RBAC** | `/guide/guards` → `/vault` | `ModularGuard` funcional usando `inject<SandboxSessionService>()` para validar autenticação + role `admin` com redirecionamento automático |
| **Rota 404** | `/guide/:unknown` | Fallback customizado dentro do shell preservando a navegação |

---

## Executando Localmente

```bash
# 1. Instalar dependências
flutter pub get

# 2. Rodar no Chrome
flutter run -d chrome

# 3. Validar formatação, análise estática, testes e relatório HTML de cobertura
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --coverage
dart run tool/generate_coverage_report.dart

# 4. Build de produção para o GitHub Pages
flutter build web --release --base-href "/rss-flutter-modular/"
```

---

## Licença

MIT © 2026 [Rodrigo S. Santos](https://github.com/rodrigossbr) — Imbé, RS, Brasil.
