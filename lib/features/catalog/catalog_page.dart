import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../core/services/catalog_service.dart';
import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';

const String _catalogSnippet = '''
final catalogModule = createModule(
  path: '/catalog',
  register: (c) {
    c.route(
      '/:id',
      child: (ctx, state) => CatalogPage(routeState: state),
      children: (c) {
        c.route(
          '/details',
          child: (ctx, state) => CatalogDetailsPage(itemId: state.params['id']!),
        );
      },
    );
  },
);''';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key, required this.routeState});

  final RouteState routeState;

  @override
  Widget build(BuildContext context) {
    final catalog = inject<CatalogService>();
    final s = AppStrings.of(context);
    final id = routeState.params['id'] ?? '1';
    final currency = (routeState.query['currency'] ?? 'BRL').toUpperCase();
    final highlight = routeState.query['highlight'] == 'true';
    final product = catalog.findById(id);
    final copy = product != null ? s.catalogItems[product.id] : null;
    final isDetailsOpen = routeState.uri.path.endsWith('/details');
    final scheme = Theme.of(context).colorScheme;

    String buildUrl(
      String targetId, {
      String? targetCurrency,
      bool? targetHighlight,
      bool details = false,
    }) {
      final cur = targetCurrency ?? currency;
      final hi = targetHighlight ?? highlight;
      final suffix = details ? '/details' : '';
      return '/guide/catalog/$targetId$suffix?currency=$cur&highlight=$hi';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: s.catalogTitle,
                subtitle: s.catalogSubtitle,
                badgeLabel: 'RouteState • Nested Outlet',
                badgeTone: BadgeTone.success,
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final item in catalog.allItems)
                        item.id == id
                            ? FilledButton(
                                onPressed: () => context.navigate(
                                  buildUrl(item.id, details: isDetailsOpen),
                                ),
                                child: Text(
                                  '${s.catalogProductPrefix} #${item.id}',
                                ),
                              )
                            : OutlinedButton(
                                onPressed: () => context.navigate(
                                  buildUrl(item.id, details: isDetailsOpen),
                                ),
                                child: Text(
                                  '${s.catalogProductPrefix} #${item.id}',
                                ),
                              ),
                      OutlinedButton(
                        onPressed: () => context.navigate(
                          buildUrl(
                            id,
                            targetCurrency: currency == 'USD' ? 'BRL' : 'USD',
                            details: isDetailsOpen,
                          ),
                        ),
                        child: Text(
                          '${s.catalogToggleCurrency} (${currency == 'USD' ? 'BRL' : 'USD'})',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => context.navigate(
                          buildUrl(
                            id,
                            targetHighlight: !highlight,
                            details: isDetailsOpen,
                          ),
                        ),
                        child: Text('Highlight: ${highlight ? 'ON' : 'OFF'}'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => context.navigate(
                          buildUrl(id, details: !isDetailsOpen),
                        ),
                        icon: Icon(
                          isDetailsOpen
                              ? Icons.close_fullscreen_rounded
                              : Icons.open_in_full_rounded,
                          size: 16,
                        ),
                        label: Text(
                          isDetailsOpen
                              ? s.catalogCloseDetailsBtn
                              : s.catalogOpenDetailsBtn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (product != null)
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: highlight
                          ? scheme.secondary
                          : scheme.outlineVariant,
                      width: highlight ? 2 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.start,
                          spacing: 16,
                          runSpacing: 10,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      StatusBadge(
                                        label:
                                            copy?.category ?? product.category,
                                        tone: BadgeTone.info,
                                      ),
                                      StatusBadge(
                                        label: s.catalogMockBadge,
                                        tone: BadgeTone.warning,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    copy?.name ?? product.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    copy?.summary ?? product.summary,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: scheme.onSurface.withValues(
                                            alpha: 0.74,
                                          ),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              product.formattedPrice(currency),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w800,
                                    color: scheme.secondary,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final spec in copy?.specs ?? product.specs)
                              StatusBadge(label: spec, tone: BadgeTone.success),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      '${s.catalogNotFoundBefore}$id${s.catalogNotFoundAfter}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              if (isDetailsOpen) ...[
                const SizedBox(height: 16),
                const SizedBox(height: 184, child: RouterOutlet()),
              ],
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.catalogSnapshotTitle,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'uri:       ${routeState.uri}\n'
                        'params:    ${routeState.params}\n'
                        'query:     ${routeState.query}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const CodeSnippetCard(
                title: 'lib/features/catalog/catalog_module.dart',
                code: _catalogSnippet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
