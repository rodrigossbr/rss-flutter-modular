import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'url_lang_sync_stub.dart'
    if (dart.library.js_interop) 'url_lang_sync_web.dart';

enum AppLang { pt, en }

extension AppLangX on AppLang {
  String get code => this == AppLang.pt ? 'pt' : 'en';
  bool get isPt => this == AppLang.pt;
}

AppLang? parseLangParam(String? raw) {
  if (raw == null) return null;
  final normalized = raw.trim().toLowerCase();
  if (normalized == 'pt' ||
      normalized.startsWith('pt-') ||
      normalized.startsWith('pt_')) {
    return AppLang.pt;
  }
  if (normalized == 'en' ||
      normalized.startsWith('en-') ||
      normalized.startsWith('en_')) {
    return AppLang.en;
  }
  return null;
}

AppLang resolveInitialAppLang({
  Uri? uri,
  AppLang? explicitLang,
  String? savedCode,
  String? deviceLocaleCode,
}) {
  final urlLang = parseLangParam((uri ?? Uri.base).queryParameters['lang']);
  if (urlLang != null) return urlLang;
  if (explicitLang != null) return explicitLang;
  final saved = parseLangParam(savedCode);
  if (saved != null) return saved;
  final locale =
      (deviceLocaleCode ?? PlatformDispatcher.instance.locale.languageCode)
          .toLowerCase();
  return locale.startsWith('pt') ? AppLang.pt : AppLang.en;
}

/// App-scoped bilingual (PT-BR / EN) controller provided above
/// [MaterialApp.router] via `ModularApp(provide: ...)`.
class I18nController extends ChangeNotifier {
  I18nController({
    this.prefs,
    Uri? initialUri,
    AppLang? initialLang,
    String? deviceLocaleCode,
  }) : _lang = resolveInitialAppLang(
         uri: initialUri,
         explicitLang: initialLang,
         savedCode: prefs?.getString(_storageKey),
         deviceLocaleCode: deviceLocaleCode,
       );

  static const String _storageKey = 'rss_flutter_modular_lang';

  final SharedPreferences? prefs;
  AppLang _lang;

  AppLang get lang => _lang;
  bool get isPt => _lang.isPt;
  AppStrings get strings => _lang.isPt ? AppStrings.pt : AppStrings.en;

  Future<void> setLang(AppLang next) async {
    if (_lang == next) return;
    _lang = next;
    notifyListeners();
    syncBrowserUrlLang(next.code);
    await prefs?.setString(_storageKey, next.code);
  }

  Future<void> toggleLang() => setLang(isPt ? AppLang.en : AppLang.pt);
}

class AppI18nScope extends InheritedNotifier<I18nController> {
  const AppI18nScope({
    super.key,
    required I18nController controller,
    required super.child,
  }) : super(notifier: controller);

  static I18nController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppI18nScope>()?.notifier;
  }
}

class CatalogItemCopy {
  const CatalogItemCopy({
    required this.name,
    required this.category,
    required this.summary,
    required this.specs,
  });

  final String name;
  final String category;
  final String summary;
  final List<String> specs;
}

class AppStrings {
  const AppStrings({
    required this.lang,
    required this.langToggleTooltip,
    required this.shellSubtitle,
    required this.shellModulesHeading,
    required this.shellSidebarNote,
    required this.shellOpenMenuTooltip,
    required this.shellInspectorLabel,
    required this.shellInspectorTooltipPrefix,
    required this.shellEventsWord,
    required this.shellThemeToLight,
    required this.shellThemeToDark,
    required this.shellFooterCopy,
    required this.shellDocsLink,
    required this.navOverview,
    required this.navDi,
    required this.navState,
    required this.navNavigation,
    required this.navCatalog,
    required this.navGuards,
    required this.navNotFound,
    required this.copyBtn,
    required this.copiedBtn,
    required this.drawerTitle,
    required this.drawerSubtitle,
    required this.drawerCloseTooltip,
    required this.drawerCurrentRouteState,
    required this.drawerRecordedEvents,
    required this.drawerClear,
    required this.drawerEmpty,
    required this.overviewTitle,
    required this.overviewSubtitle,
    required this.overviewBadgeFunctional,
    required this.overviewTipTitle,
    required this.overviewTipBody,
    required this.overviewStartBtn,
    required this.overviewOpenInspectorBtn,
    required this.overviewExploreLab,
    required this.overviewAnatomyTitle,
    required this.overviewAnatomySubtitle,
    required this.overviewBootstrapSnippet,
    required this.topicDiTitle,
    required this.topicDiDesc,
    required this.topicStateTitle,
    required this.topicStateDesc,
    required this.topicNavTitle,
    required this.topicNavDesc,
    required this.topicCatalogTitle,
    required this.topicCatalogDesc,
    required this.topicGuardsTitle,
    required this.topicGuardsDesc,
    required this.topicNotFoundTitle,
    required this.topicNotFoundDesc,
    required this.diTitle,
    required this.diSubtitle,
    required this.diFeatureTitle,
    required this.diFeatureDesc,
    required this.diActiveInstance,
    required this.diSessionAccesses,
    required this.diReuseSingletonBtn,
    required this.diFactoryTitle,
    required this.diFactoryDesc,
    required this.diLatestTokens,
    required this.diResolveFactoryBtn,
    required this.diCoreTitle,
    required this.diCoreDesc,
    required this.diItemsLoaded,
    required this.diPermanentHash,
    required this.diExitTestDisposeBtn,
    required this.diHistoryTitle,
    required this.diEventsCountSuffix,
    required this.diNoEventsYet,
    required this.diSnippet,
    required this.stateTitle,
    required this.stateSubtitle,
    required this.stateIncrementBtn,
    required this.stateToggleNoteBtn,
    required this.stateResetBtn,
    required this.stateStreamCardTitle,
    required this.stateStreamCardSubtitle,
    required this.stateWatchDesc,
    required this.stateSelectDesc,
    required this.stateNoteField,
    required this.stateSnippetTitle,
    required this.stateSnippet,
    required this.navPageTitle,
    required this.navPageSubtitle,
    required this.navSection1Title,
    required this.navSection1Subtitle,
    required this.navRequestedVia,
    required this.navPushResultPrefix,
    required this.navSection2Title,
    required this.navSection2Subtitle,
    required this.navCatalog2Btn,
    required this.navCatalog3Btn,
    required this.navGoGuardsBtn,
    required this.navSnippetTitle,
    required this.navSnippet,
    required this.pickerAppBarTitle,
    required this.pickerBackTooltip,
    required this.pickerDefaultOrigin,
    required this.pickerHeading,
    required this.pickerReceivedArgPrefix,
    required this.pickerCancelBtn,
    required this.pickerOptions,
    required this.catalogTitle,
    required this.catalogSubtitle,
    required this.catalogProductPrefix,
    required this.catalogToggleCurrency,
    required this.catalogCloseDetailsBtn,
    required this.catalogOpenDetailsBtn,
    required this.catalogMockBadge,
    required this.catalogNotFoundBefore,
    required this.catalogNotFoundAfter,
    required this.catalogSnapshotTitle,
    required this.catalogDetailsBadge,
    required this.catalogDetailsTitlePrefix,
    required this.catalogDetailsSpecsWord,
    required this.catalogDetailsNotFoundPrefix,
    required this.catalogDetailsNotFoundSuffix,
    required this.catalogItems,
    required this.guardsTitle,
    required this.guardsSubtitle,
    required this.guardsBlockedRole,
    required this.guardsBlockedAuth,
    required this.guardsControlsTitle,
    required this.guardsAccessAllowed,
    required this.guardsAccessBlocked,
    required this.guardsAuthSwitchTitle,
    required this.guardsAuthTrueSubtitle,
    required this.guardsAuthFalseSubtitle,
    required this.guardsActiveRoleLabel,
    required this.guardsTestVaultBtn,
    required this.guardsSnippet,
    required this.vaultAppBarTitle,
    required this.vaultBackTooltip,
    required this.vaultApprovedBadge,
    required this.vaultHeadline,
    required this.vaultBodyPrefix,
    required this.vaultBodyMiddle,
    required this.vaultBodySuffix,
    required this.vaultBackBtn,
    required this.vaultRevokeBtn,
    required this.notFoundBadge,
    required this.notFoundHeadline,
    required this.notFoundBody,
    required this.notFoundBackBtn,
  });

  final AppLang lang;
  final String langToggleTooltip;
  final String shellSubtitle;
  final String shellModulesHeading;
  final String shellSidebarNote;
  final String shellOpenMenuTooltip;
  final String shellInspectorLabel;
  final String shellInspectorTooltipPrefix;
  final String shellEventsWord;
  final String shellThemeToLight;
  final String shellThemeToDark;
  final String shellFooterCopy;
  final String shellDocsLink;
  final String navOverview;
  final String navDi;
  final String navState;
  final String navNavigation;
  final String navCatalog;
  final String navGuards;
  final String navNotFound;
  final String copyBtn;
  final String copiedBtn;
  final String drawerTitle;
  final String drawerSubtitle;
  final String drawerCloseTooltip;
  final String drawerCurrentRouteState;
  final String drawerRecordedEvents;
  final String drawerClear;
  final String drawerEmpty;
  final String overviewTitle;
  final String overviewSubtitle;
  final String overviewBadgeFunctional;
  final String overviewTipTitle;
  final String overviewTipBody;
  final String overviewStartBtn;
  final String overviewOpenInspectorBtn;
  final String overviewExploreLab;
  final String overviewAnatomyTitle;
  final String overviewAnatomySubtitle;
  final String overviewBootstrapSnippet;
  final String topicDiTitle;
  final String topicDiDesc;
  final String topicStateTitle;
  final String topicStateDesc;
  final String topicNavTitle;
  final String topicNavDesc;
  final String topicCatalogTitle;
  final String topicCatalogDesc;
  final String topicGuardsTitle;
  final String topicGuardsDesc;
  final String topicNotFoundTitle;
  final String topicNotFoundDesc;
  final String diTitle;
  final String diSubtitle;
  final String diFeatureTitle;
  final String diFeatureDesc;
  final String diActiveInstance;
  final String diSessionAccesses;
  final String diReuseSingletonBtn;
  final String diFactoryTitle;
  final String diFactoryDesc;
  final String diLatestTokens;
  final String diResolveFactoryBtn;
  final String diCoreTitle;
  final String diCoreDesc;
  final String diItemsLoaded;
  final String diPermanentHash;
  final String diExitTestDisposeBtn;
  final String diHistoryTitle;
  final String diEventsCountSuffix;
  final String diNoEventsYet;
  final String diSnippet;
  final String stateTitle;
  final String stateSubtitle;
  final String stateIncrementBtn;
  final String stateToggleNoteBtn;
  final String stateResetBtn;
  final String stateStreamCardTitle;
  final String stateStreamCardSubtitle;
  final String stateWatchDesc;
  final String stateSelectDesc;
  final String stateNoteField;
  final String stateSnippetTitle;
  final String stateSnippet;
  final String navPageTitle;
  final String navPageSubtitle;
  final String navSection1Title;
  final String navSection1Subtitle;
  final String navRequestedVia;
  final String navPushResultPrefix;
  final String navSection2Title;
  final String navSection2Subtitle;
  final String navCatalog2Btn;
  final String navCatalog3Btn;
  final String navGoGuardsBtn;
  final String navSnippetTitle;
  final String navSnippet;
  final String pickerAppBarTitle;
  final String pickerBackTooltip;
  final String pickerDefaultOrigin;
  final String pickerHeading;
  final String pickerReceivedArgPrefix;
  final String pickerCancelBtn;
  final List<String> pickerOptions;
  final String catalogTitle;
  final String catalogSubtitle;
  final String catalogProductPrefix;
  final String catalogToggleCurrency;
  final String catalogCloseDetailsBtn;
  final String catalogOpenDetailsBtn;
  final String catalogMockBadge;
  final String catalogNotFoundBefore;
  final String catalogNotFoundAfter;
  final String catalogSnapshotTitle;
  final String catalogDetailsBadge;
  final String catalogDetailsTitlePrefix;
  final String catalogDetailsSpecsWord;
  final String catalogDetailsNotFoundPrefix;
  final String catalogDetailsNotFoundSuffix;
  final Map<String, CatalogItemCopy> catalogItems;
  final String guardsTitle;
  final String guardsSubtitle;
  final String guardsBlockedRole;
  final String guardsBlockedAuth;
  final String guardsControlsTitle;
  final String guardsAccessAllowed;
  final String guardsAccessBlocked;
  final String guardsAuthSwitchTitle;
  final String guardsAuthTrueSubtitle;
  final String guardsAuthFalseSubtitle;
  final String guardsActiveRoleLabel;
  final String guardsTestVaultBtn;
  final String guardsSnippet;
  final String vaultAppBarTitle;
  final String vaultBackTooltip;
  final String vaultApprovedBadge;
  final String vaultHeadline;
  final String vaultBodyPrefix;
  final String vaultBodyMiddle;
  final String vaultBodySuffix;
  final String vaultBackBtn;
  final String vaultRevokeBtn;
  final String notFoundBadge;
  final String notFoundHeadline;
  final String notFoundBody;
  final String notFoundBackBtn;

  static AppStrings of(BuildContext context) {
    return AppI18nScope.maybeOf(context)?.strings ?? AppStrings.pt;
  }

  static const AppStrings pt = AppStrings(
    lang: AppLang.pt,
    langToggleTooltip: 'Switch to English',
    shellSubtitle: 'Guia Interativo v7',
    shellModulesHeading: 'MÓDULOS DO GUIA',
    shellSidebarNote:
        'flutter_modular 7.1 + AutoInjector 2.2 com dispose automático.',
    shellOpenMenuTooltip: 'Abrir menu',
    shellInspectorLabel: 'Inspetor',
    shellInspectorTooltipPrefix: 'Abrir Inspetor Modular',
    shellEventsWord: 'eventos',
    shellThemeToLight: 'Alternar para tema claro',
    shellThemeToDark: 'Alternar para tema escuro',
    shellFooterCopy: '© 2026 Rodrigo S. Santos • Imbé, RS • Licença MIT • RSS Flutter Modular',
    shellDocsLink: 'Docs Modular',
    navOverview: 'Visão Geral',
    navDi: 'DI & Ciclo de Vida',
    navState: 'Estado por Rota',
    navNavigation: 'Navegação & Transições',
    navCatalog: 'Parâmetros & Outlet',
    navGuards: 'Route Guards',
    navNotFound: 'Testar Rota 404',
    copyBtn: 'Copiar',
    copiedBtn: 'Copiado!',
    drawerTitle: 'Inspetor Modular ao Vivo',
    drawerSubtitle: 'Rotas, Guards e ciclo de vida de DI',
    drawerCloseTooltip: 'Fechar inspetor',
    drawerCurrentRouteState: 'RouteState atual',
    drawerRecordedEvents: 'Eventos registrados',
    drawerClear: 'Limpar',
    drawerEmpty: 'Navegue entre os módulos ou altere guards para acompanhar binds, disposes e redirecionamentos em tempo real.',
    overviewTitle: 'Guia Interativo Avançado de Flutter Modular v7',
    overviewSubtitle: 'Explore na prática a arquitetura modular do Flutter Modular 7.1: módulos funcionais, resolução upward com AutoInjector 2.2, auto-dispose de dependências, estado page-scoped, RouterOutlet e Route Guards.',
    overviewBadgeFunctional: 'Módulos Funcionais',
    overviewTipTitle:
        'Dica: abra o "Inspetor" no canto superior direito a qualquer momento',
    overviewTipBody: 'Ele acompanha em tempo real cada RouteState, criação e descarte (dispose) de dependências de feature e redirecionamentos de guards.',
    overviewStartBtn: 'Começar por DI & Lifecycle',
    overviewOpenInspectorBtn: 'Abrir Inspetor',
    overviewExploreLab: 'Explorar laboratório',
    overviewAnatomyTitle: 'Anatomia do AppModule no Flutter Modular v7',
    overviewAnatomySubtitle: 'Módulos sem path registram dependências compartilhadas na raiz; módulos com path criam escopos isolados que são descartados automaticamente quando sua última rota sai da pilha.',
    overviewBootstrapSnippet: '''
final appModule = createModule(
  register: (c) {
    c
      ..module(coreModule) // path-less: binds raiz (nunca descartados)
      ..route(
        '/guide',
        child: (ctx, state) => const AppShell(),
        children: (c) {
          c
            ..route('/overview', child: (ctx, s) => const OverviewPage())
            ..module(diLifecycleModule) // path: '/di' -> auto-dispose ao sair!
            ..module(catalogModule);    // path: '/catalog' -> :id + /details
        },
      )
      ..route('/vault', guards: [vaultAccessGuard], child: (_, _) => const VaultPage());
  },
);''',
    topicDiTitle: 'DI Modular & Auto-Dispose',
    topicDiDesc: 'Compare Singletons raiz (CoreModule), Singletons de Feature descartados ao sair da rota e Factories efêmeras.',
    topicStateTitle: 'Estado por Rota (Scoped)',
    topicStateDesc: 'Use addChangeNotifier, addStream e Disposable com context.watch vs context.select para rebuilds granulares.',
    topicNavTitle: 'Navegação & Transições',
    topicNavDesc: 'Teste navigate(), pushNamed<T>() com arguments/pop(result), replace() e presets CustomTransition ao vivo.',
    topicCatalogTitle: 'Parâmetros & RouterOutlet',
    topicCatalogDesc: 'Capture path params, query strings e rotas filhas aninhadas sem recriar o layout principal.',
    topicGuardsTitle: 'Route Guards & RBAC',
    topicGuardsDesc: 'Bloqueie ou libere a rota /vault usando inject<SandboxSessionService>() com redirecionamento automático.',
    topicNotFoundTitle: 'Fallback 404 Customizado',
    topicNotFoundDesc: 'Navegue para uma URL inexistente e veja como tratar rotas desconhecidas preservando a experiência do usuário.',
    diTitle: 'Injeção de Dependência & Ciclo de Vida de Módulos',
    diSubtitle: 'Veja na prática a diferença entre Singletons globais (CoreModule sem path), Singletons de Feature (auto-dispose ao sair do módulo) e Factories (nova instância por resolução).',
    diFeatureTitle: 'Feature Singleton (Auto-Dispose)',
    diFeatureDesc: 'Mantém a mesma instância enquanto você está em /guide/di. Saia para outra rota e volte para ver um novo ID nascer após o dispose automático.',
    diActiveInstance: 'Instância ativa',
    diSessionAccesses: 'Acessos nesta sessão',
    diReuseSingletonBtn: 'Reutilizar Singleton',
    diFactoryTitle: 'Factory Efêmera',
    diFactoryDesc: 'Cada chamada a inject<EphemeralToken>() fabrica uma instância inédita — ideal para casos de uso e objetos sem estado compartilhado.',
    diLatestTokens: 'Últimos tokens',
    diResolveFactoryBtn: 'Resolver Nova Factory',
    diCoreTitle: 'Core Singleton (Raiz / Upward)',
    diCoreDesc: 'Registrado sem path no coreModule. Sobrevive a qualquer troca de rota e é injetado automaticamente via construtor nos módulos filhos.',
    diItemsLoaded: 'itens carregados',
    diPermanentHash: 'Hash permanente',
    diExitTestDisposeBtn: 'Sair e testar Auto-Dispose',
    diHistoryTitle: 'Histórico em Tempo Real (Bind / Dispose)',
    diEventsCountSuffix: 'evento(s) DI',
    diNoEventsYet: 'Nenhum evento DI registrado ainda.',
    diSnippet: '''
// 1. Módulo raiz compartilhado (sem path -> nunca descartado)
final coreModule = createModule(
  register: (c) => c
    ..addSingleton<SandboxSessionService>(SandboxSessionService.new)
    ..addLazySingleton<CatalogService>(CatalogService.new),
);

// 2. Módulo de feature (com path -> binds descartados ao sair da rota)
final diLifecycleModule = createModule(
  path: '/di',
  register: (c) => c
    ..addSingleton<FeatureSessionTracker>(FeatureSessionTracker.new)
    ..add<EphemeralToken>(EphemeralToken.new) // Factory (nova instância)
    ..route('/', child: (ctx, state) => const DiLifecyclePage()),
);''',
    stateTitle: 'Estado por Rota (Page-Scoped State)',
    stateSubtitle: 'No Flutter Modular v7, ViewModels vivem 1:1 com a rota via provide(). Ao sair da página, ChangeNotifiers, Streams e recursos Disposable são descartados automaticamente.',
    stateIncrementBtn: 'Incrementar count',
    stateToggleNoteBtn: 'Alterar apenas nota',
    stateResetBtn: 'Resetar',
    stateStreamCardTitle: 'Stream + Recurso Disposable vinculados à rota',
    stateStreamCardSubtitle: 'A Stream é cancelada e o PageResource recebe dispose() assim que você sai de /guide/state.',
    stateWatchDesc: 'Reconstroi em TODA notificação do ViewModel (tanto ao mudar count quanto ao mudar a nota).',
    stateSelectDesc: 'Clique em "Alterar apenas nota" e observe: este card NÃO reconstroi porque vm.count não mudou!',
    stateNoteField: 'nota ',
    stateSnippetTitle: 'Page-Scoped provide() com watch e select',
    stateSnippet: '''
c.route(
  '/state',
  provide: (s) => s
    ..addChangeNotifier<ScopedCounterViewModel>(ScopedCounterViewModel.new)
    ..addStream<int>(() => Stream.periodic(const Duration(seconds: 1), (i) => i + 1))
    ..add<PageResource>(PageResource.new), // Disposable sem reatividade
  child: (ctx, state) => const ScopedStatePage(),
);

// Rebuilds em qualquer notifyListeners():
final vm = context.watch<ScopedCounterViewModel>();

// Rebuild GRANULAR apenas quando vm.count muda:
final count = context.select<ScopedCounterViewModel, int>((vm) => vm.count);''',
    navPageTitle: 'Navegação Declarativa, Arguments & Transições',
    navPageSubtitle: 'No Flutter Modular v7, navigate() substitui o histórico e assume a URL do navegador, enquanto pushNamed<T>() empilha telas modais com arguments e retorno tipado via Future.',
    navSection1Title:
        '1. pushNamed<String>() com arguments + pop(result) + Transições',
    navSection1Subtitle: 'Abra a mesma página seletora usando diferentes PageTransitions registradas no AppModule e veja o valor retornado pelo context.pop(result):',
    navRequestedVia: 'Solicitado via',
    navPushResultPrefix: 'Resultado devolvido pelo Future de pushNamed:',
    navSection2Title:
        '2. navigate() dentro do RouterOutlet (URL + Query Params)',
    navSection2Subtitle: 'Estes atalhos trocam o conteúdo do RouterOutlet preservando o AppShell e refletindo a rota diretamente na barra de URL:',
    navCatalog2Btn: 'Catálogo #2 (USD + Highlight)',
    navCatalog3Btn: 'Catálogo #3 (/details)',
    navGoGuardsBtn: 'Ir para Route Guards',
    navSnippetTitle: 'Navegação tipada com arguments e pop(result)',
    navSnippet: '''
// 1. Substitui a pilha e atualiza a URL do navegador
context.navigate('/guide/catalog/2?currency=USD');

// 2. Empilha uma rota modal passando arguments e aguardando retorno tipado
final picked = await context.pushNamed<String>(
  '/picker',
  arguments: 'Origem: NavigationPage',
);

// 3. Na rota empilhada, devolve o resultado para quem chamou:
context.pop('TransitionType.fade');''',
    pickerAppBarTitle: 'Seletor Empilhado (pushNamed)',
    pickerBackTooltip: 'Voltar sem selecionar',
    pickerDefaultOrigin: 'Acesso direto (sem arguments na URL)',
    pickerHeading: 'Escolha um valor para devolver à rota anterior',
    pickerReceivedArgPrefix: 'Argumento recebido:',
    pickerCancelBtn: 'Cancelar (pop null)',
    pickerOptions: [
      'Arquitetura Feature-First',
      'AutoInjector + Upward Resolution',
      'Page-Scoped State (provide)',
      'Navigator 2.0 + RouterOutlet',
    ],
    catalogTitle: 'Parâmetros Dinâmicos (:id), Query Params & RouterOutlet',
    catalogSubtitle: 'Altere o parâmetro :id, a moeda (?currency=BRL|USD), o destaque (?highlight=true) e abra a rota filha /details dentro do RouterOutlet aninhado.',
    catalogProductPrefix: 'Produto',
    catalogToggleCurrency: 'Alternar Moeda',
    catalogCloseDetailsBtn: 'Fechar Rota Filha /details',
    catalogOpenDetailsBtn: 'Abrir Rota Filha /details',
    catalogMockBadge: 'Dados Fictícios de Exemplo',
    catalogNotFoundBefore: 'Nenhum item fictício encontrado para :id = "',
    catalogNotFoundAfter: '". Selecione um dos produtos acima.',
    catalogSnapshotTitle: 'Snapshot atual de RouteState',
    catalogDetailsBadge: 'Rota Filha Aninhada (Inner RouterOutlet)',
    catalogDetailsTitlePrefix: 'Detalhes herdados de',
    catalogDetailsSpecsWord: 'especificações',
    catalogDetailsNotFoundPrefix: 'Item #',
    catalogDetailsNotFoundSuffix: ' não localizado no catálogo fictício.',
    catalogItems: {
      '1': CatalogItemCopy(
        name: 'Notebook Dev Pro 16',
        category: 'Computadores',
        summary: 'Item fictício de catálogo usado para demonstrar path params (:id), query params (?currency) e RouterOutlet aninhado.',
        specs: [
          '32 GB RAM',
          'SSD NVMe 1 TB',
          'Tela 16 pol. QHD',
          'Teclado Retroiluminado',
        ],
      ),
      '2': CatalogItemCopy(
        name: 'Monitor Ultrawide 34 QHD',
        category: 'Monitores',
        summary: 'Item fictício de catálogo usado para demonstrar troca de parâmetros sem desmontar o shell.',
        specs: [
          '3440 × 1440 px',
          '144 Hz IPS',
          'USB-C 90 W',
          'Suporte Ergonômico',
        ],
      ),
      '3': CatalogItemCopy(
        name: 'Teclado Mecânico Low-Profile',
        category: 'Periféricos',
        summary: 'Item fictício de catálogo usado para testar rotas filhas (/details) e resolução upward do CoreModule.',
        specs: [
          'Switches Táteis',
          'Layout ABNT2',
          'Bluetooth + USB-C',
          'Chassi em Alumínio',
        ],
      ),
    },
    guardsTitle: 'Route Guards Funcionais & RBAC',
    guardsSubtitle: 'Guards no Flutter Modular v7 são funções puras `String? Function(RouteState)`. Retorne null para permitir a navegação ou uma URL de redirecionamento para bloquear.',
    guardsBlockedRole: 'Acesso negado pelo vaultAccessGuard (RBAC): altere a role para "admin" para desbloquear /vault.',
    guardsBlockedAuth: 'Acesso negado pelo vaultAccessGuard: habilite a sessão simulada e a role "admin" para acessar /vault.',
    guardsControlsTitle: 'Controles de Sessão & Role (SandboxSessionService)',
    guardsAccessAllowed: 'Acesso /vault Liberado',
    guardsAccessBlocked: 'Acesso /vault Bloqueado',
    guardsAuthSwitchTitle: 'Sessão autenticada',
    guardsAuthTrueSubtitle:
        'hasVaultAccess = true (passa na checagem de autenticação)',
    guardsAuthFalseSubtitle:
        'hasVaultAccess = false (redireciona com ?reason=auth)',
    guardsActiveRoleLabel: 'Role ativa:',
    guardsTestVaultBtn: 'Testar Navegação para /vault (Guard)',
    guardsSnippet: '''
String? vaultAccessGuard(RouteState state) {
  final session = inject<SandboxSessionService>();
  if (!session.hasVaultAccess) {
    return '/guide/guards?blocked=true&reason=auth';
  }
  if (!session.isAdmin) {
    return '/guide/guards?blocked=true&reason=role';
  }
  return null; // acesso liberado!
}

// Registro no AppModule:
c.route(
  '/vault',
  guards: [vaultAccessGuard],
  transition: ModularTransitions.scaleFade,
  child: (ctx, state) => const ProtectedVaultPage(),
);''',
    vaultAppBarTitle: 'Área Protegida (/vault)',
    vaultBackTooltip: 'Voltar ao Guia de Guards',
    vaultApprovedBadge: 'Guard Aprovado',
    vaultHeadline: 'Acesso autorizado à rota /vault!',
    vaultBodyPrefix: 'O vaultAccessGuard validou hasVaultAccess=',
    vaultBodyMiddle: ' e activeRole="',
    vaultBodySuffix:
        '" via inject<SandboxSessionService>() antes de construir esta página.',
    vaultBackBtn: 'Voltar para Route Guards',
    vaultRevokeBtn: 'Revogar acesso e retestar Guard',
    notFoundBadge: 'HTTP 404 • Rota não encontrada',
    notFoundHeadline: 'Nenhuma rota corresponde a este endereço',
    notFoundBody: 'A rota fallback /:unknown capturou a navegação dentro do shell sem perder a barra lateral nem o cabeçalho.',
    notFoundBackBtn: 'Voltar para Visão Geral',
  );

  static const AppStrings en = AppStrings(
    lang: AppLang.en,
    langToggleTooltip: 'Mudar para Português',
    shellSubtitle: 'Interactive Guide v7',
    shellModulesHeading: 'GUIDE MODULES',
    shellSidebarNote:
        'flutter_modular 7.1 + AutoInjector 2.2 with automatic dispose.',
    shellOpenMenuTooltip: 'Open menu',
    shellInspectorLabel: 'Inspector',
    shellInspectorTooltipPrefix: 'Open Modular Inspector',
    shellEventsWord: 'events',
    shellThemeToLight: 'Switch to light theme',
    shellThemeToDark: 'Switch to dark theme',
    shellFooterCopy: '© 2026 Rodrigo S. Santos • Imbé, RS • MIT License • RSS Flutter Modular',
    shellDocsLink: 'Modular Docs',
    navOverview: 'Overview',
    navDi: 'DI & Lifecycle',
    navState: 'Scoped State',
    navNavigation: 'Navigation & Transitions',
    navCatalog: 'Params & Outlet',
    navGuards: 'Route Guards',
    navNotFound: 'Test 404 Route',
    copyBtn: 'Copy',
    copiedBtn: 'Copied!',
    drawerTitle: 'Live Modular Inspector',
    drawerSubtitle: 'Routes, Guards & DI lifecycle',
    drawerCloseTooltip: 'Close inspector',
    drawerCurrentRouteState: 'Current RouteState',
    drawerRecordedEvents: 'Recorded events',
    drawerClear: 'Clear',
    drawerEmpty: 'Navigate between modules or toggle guards to track binds, disposes, and redirects in real time.',
    overviewTitle: 'Advanced Interactive Flutter Modular v7 Guide',
    overviewSubtitle: 'Explore modern Flutter Modular 7.1 architecture hands-on: functional modules, AutoInjector 2.2 upward resolution, automatic dependency disposal, page-scoped state, RouterOutlet, and Route Guards.',
    overviewBadgeFunctional: 'Functional Modules',
    overviewTipTitle:
        'Tip: open the "Inspector" in the top-right corner at any time',
    overviewTipBody: 'It tracks every RouteState, feature dependency creation/disposal, and guard redirect in real time.',
    overviewStartBtn: 'Start with DI & Lifecycle',
    overviewOpenInspectorBtn: 'Open Inspector',
    overviewExploreLab: 'Explore lab',
    overviewAnatomyTitle: 'AppModule Anatomy in Flutter Modular v7',
    overviewAnatomySubtitle: 'Path-less modules register shared root dependencies; pathed modules create isolated scopes that automatically dispose once their last route leaves the stack.',
    overviewBootstrapSnippet: '''
final appModule = createModule(
  register: (c) {
    c
      ..module(coreModule) // path-less: root binds (never disposed)
      ..route(
        '/guide',
        child: (ctx, state) => const AppShell(),
        children: (c) {
          c
            ..route('/overview', child: (ctx, s) => const OverviewPage())
            ..module(diLifecycleModule) // path: '/di' -> auto-dispose on exit!
            ..module(catalogModule);    // path: '/catalog' -> :id + /details
        },
      )
      ..route('/vault', guards: [vaultAccessGuard], child: (_, _) => const VaultPage());
  },
);''',
    topicDiTitle: 'Modular DI & Auto-Dispose',
    topicDiDesc: 'Compare root Singletons (CoreModule), feature Singletons disposed on route exit, and ephemeral Factories.',
    topicStateTitle: 'Page-Scoped State',
    topicStateDesc: 'Use addChangeNotifier, addStream, and Disposable with context.watch vs context.select for granular rebuilds.',
    topicNavTitle: 'Navigation & Transitions',
    topicNavDesc: 'Test navigate(), pushNamed<T>() with arguments/pop(result), replace(), and CustomTransition presets live.',
    topicCatalogTitle: 'Params & RouterOutlet',
    topicCatalogDesc: 'Read path params, query strings, and nested child routes without rebuilding the main shell.',
    topicGuardsTitle: 'Route Guards & RBAC',
    topicGuardsDesc: 'Block or unlock /vault using inject<SandboxSessionService>() with automatic redirects.',
    topicNotFoundTitle: 'Custom 404 Fallback',
    topicNotFoundDesc: 'Navigate to an unknown URL and see how unmatched routes are handled while preserving the shell.',
    diTitle: 'Dependency Injection & Module Lifecycle',
    diSubtitle: 'See the live difference between global Singletons (path-less CoreModule), Feature Singletons (auto-disposed on module exit), and Factories (fresh instance per resolution).',
    diFeatureTitle: 'Feature Singleton (Auto-Dispose)',
    diFeatureDesc: 'Keeps the same instance while you stay on /guide/di. Leave to another route and come back to watch a brand-new ID spawn after automatic dispose.',
    diActiveInstance: 'Active instance',
    diSessionAccesses: 'Accesses in this session',
    diReuseSingletonBtn: 'Reuse Singleton',
    diFactoryTitle: 'Ephemeral Factory',
    diFactoryDesc: 'Every call to inject<EphemeralToken>() constructs a fresh instance — ideal for use cases and stateless objects.',
    diLatestTokens: 'Latest tokens',
    diResolveFactoryBtn: 'Resolve New Factory',
    diCoreTitle: 'Core Singleton (Root / Upward)',
    diCoreDesc: 'Registered path-less in coreModule. Survives every route transition and is automatically constructor-injected into child modules.',
    diItemsLoaded: 'items loaded',
    diPermanentHash: 'Permanent hash',
    diExitTestDisposeBtn: 'Leave & Test Auto-Dispose',
    diHistoryTitle: 'Real-Time History (Bind / Dispose)',
    diEventsCountSuffix: 'DI event(s)',
    diNoEventsYet: 'No DI events recorded yet.',
    diSnippet: '''
// 1. Shared root module (path-less -> never disposed)
final coreModule = createModule(
  register: (c) => c
    ..addSingleton<SandboxSessionService>(SandboxSessionService.new)
    ..addLazySingleton<CatalogService>(CatalogService.new),
);

// 2. Feature module (pathed -> binds disposed on route exit)
final diLifecycleModule = createModule(
  path: '/di',
  register: (c) => c
    ..addSingleton<FeatureSessionTracker>(FeatureSessionTracker.new)
    ..add<EphemeralToken>(EphemeralToken.new) // Factory (new instance)
    ..route('/', child: (ctx, state) => const DiLifecyclePage()),
);''',
    stateTitle: 'Page-Scoped State',
    stateSubtitle: 'In Flutter Modular v7, ViewModels live 1:1 with the route via provide(). On route exit, ChangeNotifiers, Streams, and Disposable resources are automatically disposed.',
    stateIncrementBtn: 'Increment count',
    stateToggleNoteBtn: 'Change note only',
    stateResetBtn: 'Reset',
    stateStreamCardTitle: 'Route-Bound Stream + Disposable Resource',
    stateStreamCardSubtitle: 'The Stream is cancelled and PageResource receives dispose() the instant you leave /guide/state.',
    stateWatchDesc: 'Rebuilds on EVERY ViewModel notification (both when count changes and when the note changes).',
    stateSelectDesc: 'Click "Change note only" and notice: this card does NOT rebuild because vm.count did not change!',
    stateNoteField: 'note ',
    stateSnippetTitle: 'Page-Scoped provide() with watch & select',
    stateSnippet: '''
c.route(
  '/state',
  provide: (s) => s
    ..addChangeNotifier<ScopedCounterViewModel>(ScopedCounterViewModel.new)
    ..addStream<int>(() => Stream.periodic(const Duration(seconds: 1), (i) => i + 1))
    ..add<PageResource>(PageResource.new), // Non-reactive Disposable
  child: (ctx, state) => const ScopedStatePage(),
);

// Rebuilds on any notifyListeners():
final vm = context.watch<ScopedCounterViewModel>();

// GRANULAR rebuild only when vm.count changes:
final count = context.select<ScopedCounterViewModel, int>((vm) => vm.count);''',
    navPageTitle: 'Declarative Navigation, Arguments & Transitions',
    navPageSubtitle: 'In Flutter Modular v7, navigate() replaces history and owns the browser URL, while pushNamed<T>() stacks modal screens with arguments and typed Future return values.',
    navSection1Title:
        '1. pushNamed<String>() with arguments + pop(result) + Transitions',
    navSection1Subtitle: 'Open the same picker route using different PageTransitions registered in AppModule and inspect the value returned by context.pop(result):',
    navRequestedVia: 'Requested via',
    navPushResultPrefix: 'Result returned by pushNamed Future:',
    navSection2Title: '2. navigate() inside RouterOutlet (URL + Query Params)',
    navSection2Subtitle: 'These shortcuts swap RouterOutlet content while keeping AppShell mounted and updating the browser URL bar:',
    navCatalog2Btn: 'Catalog #2 (USD + Highlight)',
    navCatalog3Btn: 'Catalog #3 (/details)',
    navGoGuardsBtn: 'Go to Route Guards',
    navSnippetTitle: 'Typed navigation with arguments and pop(result)',
    navSnippet: '''
// 1. Replaces stack and updates the browser URL
context.navigate('/guide/catalog/2?currency=USD');

// 2. Pushes a modal route with arguments and awaits a typed return value
final picked = await context.pushNamed<String>(
  '/picker',
  arguments: 'Origin: NavigationPage',
);

// 3. Inside the pushed route, return the result to the caller:
context.pop('TransitionType.fade');''',
    pickerAppBarTitle: 'Stacked Picker (pushNamed)',
    pickerBackTooltip: 'Go back without selecting',
    pickerDefaultOrigin: 'Direct access (no URL arguments)',
    pickerHeading: 'Pick a value to return to the previous route',
    pickerReceivedArgPrefix: 'Received argument:',
    pickerCancelBtn: 'Cancel (pop null)',
    pickerOptions: [
      'Feature-First Architecture',
      'AutoInjector + Upward Resolution',
      'Page-Scoped State (provide)',
      'Navigator 2.0 + RouterOutlet',
    ],
    catalogTitle: 'Dynamic Params (:id), Query Params & RouterOutlet',
    catalogSubtitle: 'Switch the :id parameter, currency (?currency=BRL|USD), highlight (?highlight=true), and open the /details child route inside the nested RouterOutlet.',
    catalogProductPrefix: 'Product',
    catalogToggleCurrency: 'Toggle Currency',
    catalogCloseDetailsBtn: 'Close Child Route /details',
    catalogOpenDetailsBtn: 'Open Child Route /details',
    catalogMockBadge: 'Mock Sample Data',
    catalogNotFoundBefore: 'No mock item found for :id = "',
    catalogNotFoundAfter: '". Select one of the products above.',
    catalogSnapshotTitle: 'Current RouteState Snapshot',
    catalogDetailsBadge: 'Nested Child Route (Inner RouterOutlet)',
    catalogDetailsTitlePrefix: 'Inherited details from',
    catalogDetailsSpecsWord: 'specs',
    catalogDetailsNotFoundPrefix: 'Item #',
    catalogDetailsNotFoundSuffix: ' not found in mock catalog.',
    catalogItems: {
      '1': CatalogItemCopy(
        name: 'Notebook Dev Pro 16',
        category: 'Computers',
        summary: 'Mock catalog item used to demonstrate path params (:id), query params (?currency), and nested RouterOutlet.',
        specs: [
          '32 GB RAM',
          '1 TB NVMe SSD',
          '16" QHD Display',
          'Backlit Keyboard',
        ],
      ),
      '2': CatalogItemCopy(
        name: 'Monitor Ultrawide 34 QHD',
        category: 'Monitors',
        summary: 'Mock catalog item used to demonstrate parameter updates without unmounting the shell.',
        specs: [
          '3440 × 1440 px',
          '144 Hz IPS',
          '90 W USB-C',
          'Ergonomic Stand',
        ],
      ),
      '3': CatalogItemCopy(
        name: 'Low-Profile Mechanical Keyboard',
        category: 'Peripherals',
        summary: 'Mock catalog item used to test child routes (/details) and upward CoreModule resolution.',
        specs: [
          'Tactile Switches',
          'ABNT2 Layout',
          'Bluetooth + USB-C',
          'Aluminum Chassis',
        ],
      ),
    },
    guardsTitle: 'Functional Route Guards & RBAC',
    guardsSubtitle: 'Guards in Flutter Modular v7 are pure `String? Function(RouteState)` functions. Return null to allow navigation or a redirect URL to block access.',
    guardsBlockedRole: 'Access denied by vaultAccessGuard (RBAC): switch role to "admin" to unlock /vault.',
    guardsBlockedAuth: 'Access denied by vaultAccessGuard: enable the simulated session and "admin" role to access /vault.',
    guardsControlsTitle: 'Session & Role Controls (SandboxSessionService)',
    guardsAccessAllowed: '/vault Access Unlocked',
    guardsAccessBlocked: '/vault Access Blocked',
    guardsAuthSwitchTitle: 'Authenticated session',
    guardsAuthTrueSubtitle:
        'hasVaultAccess = true (passes authentication check)',
    guardsAuthFalseSubtitle:
        'hasVaultAccess = false (redirects with ?reason=auth)',
    guardsActiveRoleLabel: 'Active role:',
    guardsTestVaultBtn: 'Test Navigation to /vault (Guard)',
    guardsSnippet: '''
String? vaultAccessGuard(RouteState state) {
  final session = inject<SandboxSessionService>();
  if (!session.hasVaultAccess) {
    return '/guide/guards?blocked=true&reason=auth';
  }
  if (!session.isAdmin) {
    return '/guide/guards?blocked=true&reason=role';
  }
  return null; // access granted!
}

// Registration in AppModule:
c.route(
  '/vault',
  guards: [vaultAccessGuard],
  transition: ModularTransitions.scaleFade,
  child: (ctx, state) => const ProtectedVaultPage(),
);''',
    vaultAppBarTitle: 'Protected Area (/vault)',
    vaultBackTooltip: 'Back to Guards Guide',
    vaultApprovedBadge: 'Guard Approved',
    vaultHeadline: 'Access granted to /vault!',
    vaultBodyPrefix: 'vaultAccessGuard verified hasVaultAccess=',
    vaultBodyMiddle: ' and activeRole="',
    vaultBodySuffix:
        '" via inject<SandboxSessionService>() before building this page.',
    vaultBackBtn: 'Back to Route Guards',
    vaultRevokeBtn: 'Revoke access & retest Guard',
    notFoundBadge: 'HTTP 404 • Route not found',
    notFoundHeadline: 'No route matches this address',
    notFoundBody: 'The fallback /:unknown route captured the navigation inside the shell without losing the sidebar or header.',
    notFoundBackBtn: 'Back to Overview',
  );
}
