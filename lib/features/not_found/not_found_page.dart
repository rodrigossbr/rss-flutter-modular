import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/status_badge.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, required this.attemptedUri});

  final Uri attemptedUri;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StatusBadge(
                    label: 'HTTP 404 • Rota não encontrada',
                    tone: BadgeTone.warning,
                    icon: Icons.explore_off_outlined,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Nenhuma rota corresponde a este endereço',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A rota fallback /:unknown capturou a navegação dentro do shell sem perder a barra lateral nem o cabeçalho.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.74),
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
                      attemptedUri.toString(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => context.navigate('/guide/overview'),
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('Voltar para Visão Geral'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
