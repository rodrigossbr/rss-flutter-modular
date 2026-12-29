import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';

class _TopicCardData {
  const _TopicCardData({
    required this.title,
    required this.badge,
    required this.description,
    required this.path,
    required this.icon,
  });

  final String title;
  final String badge;
  final String description;
  final String path;
  final IconData icon;
}

List<_TopicCardData> _buildTopics(AppStrings s) => [
  _TopicCardData(
    title: s.topicDiTitle,
    badge: 'createModule',
    description: s.topicDiDesc,
    path: '/guide/di',
    icon: Icons.memory_rounded,
  ),
  _TopicCardData(
    title: s.topicStateTitle,
    badge: 'provide()',
    description: s.topicStateDesc,
    path: '/guide/state',
    icon: Icons.bolt_rounded,
  ),
  _TopicCardData(
    title: s.topicNavTitle,
    badge: 'Navigator 2.0',
    description: s.topicNavDesc,
    path: '/guide/navigation',
    icon: Icons.alt_route_rounded,
  ),
  _TopicCardData(
    title: s.topicCatalogTitle,
    badge: ':id + ?query',
    description: s.topicCatalogDesc,
    path: '/guide/catalog/1',
    icon: Icons.view_quilt_rounded,
  ),
  _TopicCardData(
    title: s.topicGuardsTitle,
    badge: 'ModularGuard',
    description: s.topicGuardsDesc,
    path: '/guide/guards',
    icon: Icons.shield_rounded,
  ),
  _TopicCardData(
    title: s.topicNotFoundTitle,
    badge: 'Error Route',
    description: s.topicNotFoundDesc,
    path: '/guide/rota-inexistente',
    icon: Icons.error_outline_rounded,
  ),
];

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = AppStrings.of(context);
    final topics = _buildTopics(s);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: s.overviewTitle,
                subtitle: s.overviewSubtitle,
                badgeLabel: 'Flutter 3.50 • Modular 7.1',
                badgeTone: BadgeTone.success,
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 660),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                StatusBadge(
                                  label: s.overviewBadgeFunctional,
                                  tone: BadgeTone.info,
                                ),
                                const StatusBadge(
                                  label: 'DI + Auto-Dispose',
                                  tone: BadgeTone.success,
                                ),
                                const StatusBadge(
                                  label: 'Navigator 2.0',
                                  tone: BadgeTone.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              s.overviewTipTitle,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.overviewTipBody,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: scheme.onSurface.withValues(
                                      alpha: 0.74,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => context.navigate('/guide/di'),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(s.overviewStartBtn),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                Scaffold.of(context).openEndDrawer(),
                            icon: const Icon(Icons.monitor_heart_outlined),
                            label: Text(s.overviewOpenInspectorBtn),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 820
                      ? 3
                      : constraints.maxWidth >= 540
                      ? 2
                      : 1;
                  const spacing = 14.0;
                  final tileWidth =
                      (constraints.maxWidth - (spacing * (columns - 1))) /
                      columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final topic in topics)
                        SizedBox(
                          width: tileWidth,
                          child: _TopicCard(topic: topic),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.overviewAnatomyTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.overviewAnatomySubtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.74),
                        ),
                      ),
                      const SizedBox(height: 14),
                      CodeSnippetCard(
                        title: 'lib/app_module.dart',
                        code: s.overviewBootstrapSnippet,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({required this.topic});

  final _TopicCardData topic;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = AppStrings.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.navigate(topic.path),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: AppBrand.brandGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(topic.icon, color: Colors.white, size: 20),
                  ),
                  StatusBadge(label: topic.badge),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                topic.title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                topic.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.74),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    s.overviewExploreLab,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: scheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
