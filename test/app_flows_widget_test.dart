import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rss_flutter_modular/app.dart';
import 'package:rss_flutter_modular/core/i18n/app_i18n.dart';
import 'package:rss_flutter_modular/core/services/sandbox_session_service.dart';
import 'package:rss_flutter_modular/shared/widgets/code_snippet_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') return null;
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('Desktop end-to-end guide navigation across all 7 modules', (
    tester,
  ) async {
    await setViewport(tester, const Size(1440, 960));
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      buildRssModularApp(prefs: prefs, initialLang: AppLang.pt),
    );
    await tester.pumpAndSettle();

    // 1. Overview page + theme toggle + copy snippet + CTA buttons + footer links
    expect(
      find.text('Guia Interativo Avançado de Flutter Modular v7'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Alternar para tema claro'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Alternar para tema escuro'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('GitHub'));
    await tester.pump();
    await tester.tap(find.text('Docs Modular'));
    await tester.pump();
    await tester.tap(find.text('Abrir Inspetor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fechar inspetor'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Copiar').first);
    await tester.tap(find.text('Copiar').first);
    await tester.pump();
    expect(find.text('Copiado!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));

    // Topic card navigation + sidebar brand header tap
    await tester.ensureVisible(find.text('DI Modular & Auto-Dispose'));
    await tester.tap(find.text('DI Modular & Auto-Dispose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RSS Flutter Modular'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Começar por DI & Lifecycle'));
    await tester.pumpAndSettle();
    expect(
      find.text('Injeção de Dependência & Ciclo de Vida de Módulos'),
      findsOneWidget,
    );
    await tester.tap(find.text('Reutilizar Singleton'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Acessos nesta sessão: 1'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.text('Resolver Nova Factory'));
      await tester.pump();
    }
    await tester.tap(find.text('Sair e testar Auto-Dispose'));
    await tester.pumpAndSettle();

    // Re-enter DI after clearing events to cover empty DI feed state too
    inject<SandboxSessionService>().clearEvents();
    await tester.tap(find.text('DI & Ciclo de Vida'));
    await tester.pumpAndSettle();

    // 3. Scoped State module (/guide/state) — watch vs select + stream + dispose
    await tester.tap(find.text('Estado por Rota'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Estado por Rota (Page-Scoped State)'), findsOneWidget);

    await tester.tap(find.text('Alterar apenas nota'));
    await tester.pump();
    expect(find.textContaining('Nota atualizada'), findsOneWidget);

    await tester.tap(find.text('Incrementar count'));
    await tester.pump();
    expect(find.textContaining('selected count = 1'), findsOneWidget);

    await tester.tap(find.text('Resetar'));
    await tester.pump();
    expect(find.textContaining('selected count = 0'), findsOneWidget);

    // 4. Navigation & Transitions (/guide/navigation) — pushNamed + pop(result)
    await tester.tap(find.text('Navegação & Transições'));
    await tester.pumpAndSettle();
    expect(
      find.text('Navegação Declarativa, Arguments & Transições'),
      findsOneWidget,
    );

    await tester.tap(find.text('Slide + Fade (/picker)'));
    await tester.pumpAndSettle();
    expect(find.text('Seletor Empilhado (pushNamed)'), findsOneWidget);
    await tester.tap(find.text('AutoInjector + Upward Resolution'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('AutoInjector + Upward Resolution'),
      findsOneWidget,
    );

    await tester.tap(find.text('Scale + Fade (/picker-scale)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar (pop null)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fade Preset (/picker-fade)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Voltar sem selecionar'));
    await tester.pumpAndSettle();

    // Test navigation shortcut buttons
    await tester.tap(find.text('Catálogo #3 (/details)'));
    await tester.pumpAndSettle();
    expect(find.text('Teclado Mecânico Low-Profile'), findsOneWidget);

    await tester.tap(find.text('Navegação & Transições'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ir para Route Guards'));
    await tester.pumpAndSettle();
    expect(find.text('Route Guards Funcionais & RBAC'), findsOneWidget);

    await tester.tap(find.text('Navegação & Transições'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catálogo #2 (USD + Highlight)'));
    await tester.pumpAndSettle();
    expect(find.text('Monitor Ultrawide 34 QHD'), findsOneWidget);

    // 5. Catalog + Nested RouterOutlet (/guide/catalog/1 -> /details)
    await tester.tap(find.text('Parâmetros & Outlet'));
    await tester.pumpAndSettle();
    expect(find.text('Notebook Dev Pro 16'), findsOneWidget);
    expect(find.text('Dados Fictícios de Exemplo'), findsOneWidget);
    await tester.tap(find.text('Produto #1'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Produto #2'));
    await tester.pumpAndSettle();
    expect(find.text('Monitor Ultrawide 34 QHD'), findsOneWidget);

    await tester.tap(find.text('Alternar Moeda (USD)'));
    await tester.pumpAndSettle();
    expect(find.text('US\$ 579.00'), findsOneWidget);

    await tester.tap(find.text('Highlight: OFF'));
    await tester.pumpAndSettle();
    expect(find.text('Highlight: ON'), findsOneWidget);

    await tester.tap(find.text('Abrir Rota Filha /details'));
    await tester.pumpAndSettle();
    expect(
      find.text('Rota Filha Aninhada (Inner RouterOutlet)'),
      findsOneWidget,
    );
    expect(
      find.text('Detalhes herdados de /guide/catalog/2/details'),
      findsOneWidget,
    );

    // Open Telemetry Drawer while on a route with both :id params and ?query
    await tester.tap(find.textContaining('Inspetor ('));
    await tester.pumpAndSettle();
    expect(find.text('params: {id: 2}'), findsOneWidget);
    expect(
      find.text('query: {currency: USD, highlight: true}'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Fechar inspetor'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fechar Rota Filha /details'));
    await tester.pumpAndSettle();

    // 6. Guards & RBAC (/guide/guards -> /vault blocked & unlocked)
    await tester.tap(find.text('Route Guards'));
    await tester.pumpAndSettle();
    expect(find.text('Route Guards Funcionais & RBAC'), findsOneWidget);

    // Blocked by auth
    await tester.tap(find.text('Testar Navegação para /vault (Guard)'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Acesso negado pelo vaultAccessGuard'),
      findsOneWidget,
    );

    // Enable auth but keep viewer -> blocked by role
    await tester.tap(find.text('Sessão autenticada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testar Navegação para /vault (Guard)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('alter'), findsWidgets);

    // Switch to admin -> unlocked!
    await tester.tap(find.text('admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('viewer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testar Navegação para /vault (Guard)'));
    await tester.pumpAndSettle();
    expect(find.text('Acesso autorizado à rota /vault!'), findsOneWidget);

    // Test AppBar back arrow & primary back button on /vault
    await tester.tap(find.byTooltip('Voltar ao Guia de Guards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testar Navegação para /vault (Guard)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voltar para Route Guards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testar Navegação para /vault (Guard)'));
    await tester.pumpAndSettle();

    // Revoke & retest guard -> redirected back to /guide/guards
    await tester.tap(find.text('Revogar acesso e retestar Guard'));
    await tester.pumpAndSettle();
    expect(find.text('Route Guards Funcionais & RBAC'), findsOneWidget);

    // 7. Telemetry EndDrawer inspection & clear
    await tester.tap(find.textContaining('Inspetor ('));
    await tester.pumpAndSettle();
    expect(find.text('Inspetor Modular ao Vivo'), findsOneWidget);
    expect(find.text('Limpar'), findsOneWidget);
    await tester.tap(find.text('Limpar'));
    await tester.pumpAndSettle();
    expect(inject<SandboxSessionService>().events, isEmpty);
    await tester.tap(find.byTooltip('Fechar inspetor'));
    await tester.pumpAndSettle();

    // 8. 404 NotFound fallback route
    await tester.tap(find.text('Testar Rota 404'));
    await tester.pumpAndSettle();
    expect(find.text('HTTP 404 • Rota não encontrada'), findsOneWidget);
    await tester.tap(find.text('Voltar para Visão Geral'));
    await tester.pumpAndSettle();
    expect(
      find.text('Guia Interativo Avançado de Flutter Modular v7'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Mobile responsive drawer, root redirect, and unknown catalog ID',
    (tester) async {
      await setViewport(tester, const Size(430, 860));
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        buildRssModularApp(
          prefs: prefs,
          initialRoute: '/',
          initialLang: AppLang.pt,
        ),
      );
      await tester.pumpAndSettle();

      // Root '/' guard redirected to '/guide/overview'
      expect(
        find.text('Guia Interativo Avançado de Flutter Modular v7'),
        findsOneWidget,
      );

      // Open mobile navigation drawer and navigate to unknown catalog item
      await tester.tap(find.byTooltip('Abrir menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DI & Ciclo de Vida'));
      await tester.pumpAndSettle();
      expect(
        find.text('Injeção de Dependência & Ciclo de Vida de Módulos'),
        findsOneWidget,
      );

      // Open compact mobile inspector IconButton
      await tester.tap(find.byIcon(Icons.monitor_heart_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Inspetor Modular ao Vivo'), findsOneWidget);
      await tester.tap(find.byTooltip('Fechar inspetor'));
      await tester.pumpAndSettle();

      // Navigate to unknown catalog item ID + details directly
      await tester.pumpWidget(
        buildRssModularApp(
          key: const ValueKey('catalog-999'),
          prefs: prefs,
          initialRoute: '/guide/catalog/999/details',
          initialLang: AppLang.pt,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Nenhum item fictício encontrado'),
        findsOneWidget,
      );
      expect(find.textContaining('Item #999 não localizado'), findsOneWidget);
    },
  );

  testWidgets('PT/EN toggle button and ?lang= URL query param override', (
    tester,
  ) async {
    await setViewport(tester, const Size(1440, 960));
    SharedPreferences.setMockInitialValues({'rss_flutter_modular_lang': 'pt'});
    final prefs = await SharedPreferences.getInstance();

    // ?lang=en from English README overrides cached PT preference
    await tester.pumpWidget(
      buildRssModularApp(
        key: const ValueKey('i18n-en'),
        prefs: prefs,
        initialUri: Uri.parse(
          'https://rodrigossbr.github.io/rss-flutter-modular/?lang=en',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Advanced Interactive Flutter Modular v7 Guide'),
      findsOneWidget,
    );
    expect(find.text('Copy'), findsOneWidget);

    // Toggle EN -> PT using top bar pill button
    await tester.tap(find.byKey(const ValueKey('lang-toggle-btn')));
    await tester.pumpAndSettle();
    expect(
      find.text('Guia Interativo Avançado de Flutter Modular v7'),
      findsOneWidget,
    );
    expect(prefs.getString('rss_flutter_modular_lang'), 'pt');

    // Toggle PT -> EN again
    await tester.tap(find.byKey(const ValueKey('lang-toggle-btn')));
    await tester.pumpAndSettle();
    expect(
      find.text('Advanced Interactive Flutter Modular v7 Guide'),
      findsOneWidget,
    );
    expect(prefs.getString('rss_flutter_modular_lang'), 'en');
  });

  testWidgets('CodeSnippetCard renders title, language, and code', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CodeSnippetCard(title: 'sample.dart', code: 'void main() {}'),
        ),
      ),
    );
    expect(find.text('sample.dart'), findsOneWidget);
    expect(find.text('dart'), findsOneWidget);
    expect(find.text('void main() {}'), findsOneWidget);
  });
}
