<div align="center">
  <img src="./docs/logo-with-name.png" alt="RSS Flutter Modular" width="240" />
  <h1>RSS Flutter Modular</h1>
  <p><strong>Guia Interativo Avançado de Arquitetura, Rotas e Injeção de Dependência com Flutter Modular v7 — Módulos Funcionais, Auto-Dispose com AutoInjector 2.2, Estado por Rota, <code>RouterOutlet</code> Aninhado, Guards Funcionais e Transições Customizadas</strong></p>

  <p><a href="./README.md">Read in English</a></p>

  [![Versão](https://img.shields.io/badge/Vers%C3%A3o-2.0.0-brightgreen?style=flat-square)](./CHANGELOG.md)
  [![Demo ao Vivo](https://img.shields.io/badge/Demo%20ao%20Vivo-GitHub%20Pages-0284c7?style=flat-square&logo=githubpages&logoColor=white)](https://rodrigossbr.github.io/rss-flutter-modular/?lang=pt)
  [![Flutter](https://img.shields.io/badge/Flutter-3.50%20Web-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev/)
  [![Flutter Modular](https://img.shields.io/badge/Flutter%20Modular-7.1-0EA5E9?style=flat-square)](https://pub.dev/packages/flutter_modular)
  [![Cobertura](https://img.shields.io/badge/Cobertura-99.8%25-10B981?style=flat-square)](./tool/generate_coverage_report.dart)
  [![Licença](https://img.shields.io/badge/Licen%C3%A7a-MIT-yellow.svg?style=flat-square)](./LICENSE)
</div>

---

> [!IMPORTANT]
> **Sobre este projeto:** Guia prático e playground interativo cobrindo os padrões modernos de arquitetura do **Flutter Modular v7** em produção — `createModule` funcional, resolução upward com `AutoInjector 2.2` e `dispose()` automático, estado page-scoped com `provide()`, `RouterOutlet` aninhado, guards funcionais RBAC, transições customizadas, trechos Dart copiáveis e um **Inspetor Modular** em tempo real.

---

## 🧭 Arquitetura Modular e Ciclo de Vida

Cada mudança de rota, criação/descarte de dependências de feature e avaliação de guard é registrada ao vivo pelo `SandboxSessionService` (clique em **Inspetor** na barra superior para acompanhar tudo em tempo real):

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

## 📚 Módulos do Guia Interativo

| Rota | Tópico | O que você testa ao vivo |
| :--- | :--- | :--- |
| `/guide/overview` | **`createModule()` Moderno** | Composição funcional de módulos raiz e de feature, `ModularApp(provide: ...)` acima do `MaterialApp.router` e atalhos para todos os laboratórios. |
| `/guide/di` | **DI Modular & Auto-Dispose** | Comparativo ao vivo entre **`coreModule`** sem path (singletons raiz resolvidos *upward*), **`addSingleton`** de feature (descartado via `Disposable.dispose()` ao sair da rota) e factories efêmeras **`add<T>()`**. |
| `/guide/state` | **Estado por Rota (`provide`)** | `addChangeNotifier` comparando **`context.watch<T>()`** vs **`context.select<T, R>()`** granular (com contadores de rebuild ao vivo), **`addStream<int>()`** (`StreamValue`) e limpeza automática de `Disposable`. |
| `/guide/navigation` | **Navegação, Arguments & Transições** | `context.navigate()` (atualiza a URL) vs **`context.pushNamed<String>()`** com `RouteState.arguments` e retorno tipado via **`context.pop(result)`**, além de `TransitionType.fade` e presets `CustomTransition`. |
| `/guide/catalog/:id` + `/details` | **Parâmetros Dinâmicos & `RouterOutlet` Aninhado** | Path param `:id`, query strings (`?currency=BRL\|USD`, `?highlight=true`), itens fictícios de catálogo e rota filha `/details` renderizada em um `RouterOutlet` interno. |
| `/guide/guards` → `/vault` | **Route Guards Funcionais & RBAC** | Sandbox interativo de sessão e role (`viewer` / `admin`) testando **`vaultAccessGuard`** via `inject<SandboxSessionService>()` com redirecionamento automático e acesso à rota `/vault`. |
| `/guide/:unknown` | **Fallback 404 & SPA no GitHub Pages** | Captura rotas inexistentes preservando o `AppShell`, com setup automático de `404.html` + `.nojekyll` para GitHub Pages. |

---

## 🚀 Executando Localmente

```bash
flutter pub get
flutter run -d chrome
```

## 🧪 Qualidade e Builds

```bash
dart format --output=none --set-exit-if-changed lib test # Verificação de formatação Dart
flutter analyze                                          # Análise estática (flutter_lints)
flutter test --coverage                                  # Testes unitários e de widget (LCOV)
dart run tool/generate_coverage_report.dart              # Relatório HTML de cobertura em Dart puro
flutter build web --release --base-href "/rss-flutter-modular/" # Build Web para GitHub Pages
```

<div align="center">
  <hr>
  <p>Desenvolvido com 💻 e ☕ por <strong>Rodrigo S. Santos</strong></p>
  <img src="https://img.shields.io/badge/Local-Imbé%2C%20RS-blue?style=flat-square&logo=googlemaps&logoColor=white" alt="Local">
  <a href="mailto:rodrigoss.br%40gmail.com" target="_blank">
    <img src="https://img.shields.io/badge/Email-rodrigoss.br%40gmail.com-green?style=flat-square&logo=gmail&logoColor=white" alt="Email">
  </a>
  <a href="./LICENSE">
    <img src="https://img.shields.io/badge/Licen%C3%A7a-MIT-yellow?style=flat-square&logo=opensourceinitiative&logoColor=white" alt="Licença: MIT">
  </a>
  <p>© 2026 Todos os direitos reservados.</p>
</div>
