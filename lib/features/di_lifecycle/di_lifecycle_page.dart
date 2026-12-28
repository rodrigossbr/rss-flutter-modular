import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/telemetry_event.dart';
import '../../core/services/catalog_service.dart';
import '../../core/services/sandbox_session_service.dart';
import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'di_lifecycle_services.dart';

const String _diSnippet = '''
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
);''';

class DiLifecyclePage extends StatefulWidget {
  const DiLifecyclePage({super.key});

  @override
  State<DiLifecyclePage> createState() => _DiLifecyclePageState();
}

class _DiLifecyclePageState extends State<DiLifecyclePage> {
  late final FeatureSessionTracker _tracker;
  late final CatalogService _catalog;
  late final SandboxSessionService _session;
  final List<String> _factoryHistory = [];

  @override
  void initState() {
    super.initState();
    _tracker = inject<FeatureSessionTracker>();
    _catalog = inject<CatalogService>();
    _session = inject<SandboxSessionService>();
    _factoryHistory.add(inject<EphemeralToken>().tokenId);
  }

  void _pingFeatureSingleton() {
    setState(() {
      _tracker.recordAccess();
    });
  }

  void _spawnFactoryToken() {
    final token = inject<EphemeralToken>();
    setState(() {
      _factoryHistory.insert(0, token.tokenId);
      if (_factoryHistory.length > 5) {
        _factoryHistory.removeLast();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                title: 'Injeção de Dependência & Ciclo de Vida de Módulos',
                subtitle: 'Veja na prática a diferença entre Singletons globais (CoreModule sem path), Singletons de Feature (auto-dispose ao sair do módulo) e Factories (nova instância por resolução).',
                badgeLabel: 'AutoInjector 2.2 • Upward Resolution',
                badgeTone: BadgeTone.success,
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 780;
                  final cards = [
                    _ScopeCard(
                      title: 'Feature Singleton (Auto-Dispose)',
                      badge: 'addSingleton',
                      tone: BadgeTone.success,
                      description: 'Mantém a mesma instância enquanto você está em /guide/di. Saia para outra rota e volte para ver um novo ID nascer após o dispose automático.',
                      highlightText:
                          'Instância ativa: ${_tracker.instanceId}\nAcessos nesta sessão: ${_tracker.accessCount}',
                      actionLabel: 'Reutilizar Singleton',
                      onAction: _pingFeatureSingleton,
                    ),
                    _ScopeCard(
                      title: 'Factory Efêmera',
                      badge: 'add<T>()',
                      tone: BadgeTone.info,
                      description: 'Cada chamada a inject<EphemeralToken>() fabrica uma instância inédita — ideal para casos de uso e objetos sem estado compartilhado.',
                      highlightText:
                          'Últimos tokens:\n${_factoryHistory.join('  •  ')}',
                      actionLabel: 'Resolver Nova Factory',
                      onAction: _spawnFactoryToken,
                    ),
                    _ScopeCard(
                      title: 'Core Singleton (Raiz / Upward)',
                      badge: 'coreModule',
                      tone: BadgeTone.warning,
                      description: 'Registrado sem path no coreModule. Sobrevive a qualquer troca de rota e é injetado automaticamente via construtor nos módulos filhos.',
                      highlightText:
                          'CatalogService: ${_catalog.allItems.length} itens carregados\nHash permanente: #${identityHashCode(_catalog) % 10000}',
                      actionLabel: 'Sair e testar Auto-Dispose',
                      onAction: () => context.navigate('/guide/overview'),
                    ),
                  ];

                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          cards[i],
                          if (i < cards.length - 1) const SizedBox(height: 14),
                        ],
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        Expanded(child: cards[i]),
                        if (i < cards.length - 1) const SizedBox(width: 14),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ListenableBuilder(
                    listenable: _session,
                    builder: (context, _) {
                      final diEvents = _session.events
                          .where(
                            (e) =>
                                e.category == TelemetryCategory.diBind ||
                                e.category == TelemetryCategory.diDispose,
                          )
                          .take(6)
                          .toList();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Histórico em Tempo Real (Bind / Dispose)',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              StatusBadge(
                                label: '${diEvents.length} evento(s) DI',
                                tone: BadgeTone.info,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (diEvents.isEmpty)
                            Text(
                              'Nenhum evento DI registrado ainda.',
                              style: Theme.of(context).textTheme.bodySmall,
                            )
                          else
                            for (final event in diEvents)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: scheme.outlineVariant,
                                    ),
                                  ),
                                  child: Wrap(
                                    spacing: 10,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      StatusBadge(
                                        label:
                                            event.category ==
                                                TelemetryCategory.diBind
                                            ? 'BIND'
                                            : 'DISPOSE',
                                        tone:
                                            event.category ==
                                                TelemetryCategory.diBind
                                            ? BadgeTone.success
                                            : BadgeTone.warning,
                                      ),
                                      Text(
                                        event.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        '(${event.formattedTime}) • ${event.detail}',
                                        style: TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 11.5,
                                          color: scheme.onSurface.withValues(
                                            alpha: 0.72,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const CodeSnippetCard(
                title: 'CoreModule (Upward) + FeatureModule (Auto-Dispose)',
                code: _diSnippet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScopeCard extends StatelessWidget {
  const _ScopeCard({
    required this.title,
    required this.badge,
    required this.tone,
    required this.description,
    required this.highlightText,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String badge;
  final BadgeTone tone;
  final String description;
  final String highlightText;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                StatusBadge(label: badge, tone: tone),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.74),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Text(
                highlightText,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
