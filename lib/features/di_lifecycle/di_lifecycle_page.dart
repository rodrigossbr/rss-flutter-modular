import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../core/models/telemetry_event.dart';
import '../../core/services/catalog_service.dart';
import '../../core/services/sandbox_session_service.dart';
import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'di_lifecycle_services.dart';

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
    final s = AppStrings.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: s.diTitle,
                subtitle: s.diSubtitle,
                badgeLabel: 'AutoInjector 2.2 • Upward Resolution',
                badgeTone: BadgeTone.success,
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 780;
                  final cards = [
                    _ScopeCard(
                      title: s.diFeatureTitle,
                      badge: 'addSingleton',
                      tone: BadgeTone.success,
                      description: s.diFeatureDesc,
                      highlightText:
                          '${s.diActiveInstance}: ${_tracker.instanceId}\n${s.diSessionAccesses}: ${_tracker.accessCount}',
                      actionLabel: s.diReuseSingletonBtn,
                      onAction: _pingFeatureSingleton,
                    ),
                    _ScopeCard(
                      title: s.diFactoryTitle,
                      badge: 'add<T>()',
                      tone: BadgeTone.info,
                      description: s.diFactoryDesc,
                      highlightText:
                          '${s.diLatestTokens}:\n${_factoryHistory.join('  •  ')}',
                      actionLabel: s.diResolveFactoryBtn,
                      onAction: _spawnFactoryToken,
                    ),
                    _ScopeCard(
                      title: s.diCoreTitle,
                      badge: 'coreModule',
                      tone: BadgeTone.warning,
                      description: s.diCoreDesc,
                      highlightText:
                          'CatalogService: ${_catalog.allItems.length} ${s.diItemsLoaded}\n${s.diPermanentHash}: #${identityHashCode(_catalog) % 10000}',
                      actionLabel: s.diExitTestDisposeBtn,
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
                                  s.diHistoryTitle,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              StatusBadge(
                                label:
                                    '${diEvents.length} ${s.diEventsCountSuffix}',
                                tone: BadgeTone.info,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (diEvents.isEmpty)
                            Text(
                              s.diNoEventsYet,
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
              CodeSnippetCard(
                title: 'CoreModule (Upward) + FeatureModule (Auto-Dispose)',
                code: s.diSnippet,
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
