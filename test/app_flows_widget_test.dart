import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rss_flutter_modular/app.dart';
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
    await tester.pumpWidget(buildRssModularApp(prefs: prefs));
    await tester.pumpAndSettle();

    // 1. Overview page + theme toggle + copy snippet
    expect(
      find.text('Guia Interativo Avançado de Flutter Modular v7'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Alternar para tema claro'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Alternar para tema escuro'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Copiar').first);
    await tester.tap(find.text('Copiar').first);
    await tester.pump();
    expect(find.text('Copiado!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));

    // 2. DI & Lifecycle module (/guide/di) — auto-bind & auto-dispose
    await tester.tap(find.text('DI & Ciclo de Vida'));
    await tester.pumpAndSettle();
    expect(
      find.text('Injeção de Dependência & Ciclo de Vida de Módulos'),
      findsOneWidget,
    );
    await tester.tap(find.text('Reutilizar Singleton'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Acessos nesta sessão: 1'), findsOneWidget);
    await tester.tap(find.text('Resolver Nova Factory'));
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

    // 5. Catalog + Nested RouterOutlet (/guide/catalog/1 -> /details)
    await tester.tap(find.text('Parâmetros & Outlet'));
    await tester.pumpAndSettle();
    expect(find.text('Notebook Dev Pro 16'), findsOneWidget);
    expect(find.text('Dados Fictícios de Exemplo'), findsOneWidget);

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
    await tester.tap(find.text('Testar Navegação para /vault (Guard)'));
    await tester.pumpAndSettle();
    expect(find.text('Acesso autorizado à rota /vault!'), findsOneWidget);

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
        buildRssModularApp(prefs: prefs, initialRoute: '/'),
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

      // Navigate to unknown catalog item ID directly
      await tester.pumpWidget(
        buildRssModularApp(
          key: const ValueKey('catalog-999'),
          prefs: prefs,
          initialRoute: '/guide/catalog/999',
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Nenhum item fictício encontrado'),
        findsOneWidget,
      );
    },
  );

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
