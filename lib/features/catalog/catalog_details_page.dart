import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/catalog_service.dart';
import '../../shared/widgets/status_badge.dart';

/// Nested child route rendered inside [CatalogPage]'s inner [RouterOutlet].
class CatalogDetailsPage extends StatelessWidget {
  const CatalogDetailsPage({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context) {
    final product = inject<CatalogService>().findById(itemId);
    final scheme = Theme.of(context).colorScheme;

    return Card(
      color: scheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.4)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const StatusBadge(
              label: 'Rota Filha Aninhada (Inner RouterOutlet)',
              tone: BadgeTone.info,
            ),
            const SizedBox(height: 10),
            Text(
              'Detalhes herdados de /guide/catalog/$itemId/details',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              product != null
                  ? '${product.name} — especificações: ${product.specs.join(' • ')}.'
                  : 'Item #$itemId não localizado no catálogo fictício.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurface.withValues(alpha: 0.78)),
            ),
          ],
        ),
      ),
    );
  }
}
