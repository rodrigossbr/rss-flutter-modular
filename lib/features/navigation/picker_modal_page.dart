import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/status_badge.dart';

/// Stacked modal route demonstrating `RouteState.arguments` and typed
/// `context.pop<String>(result)`.
class PickerModalPage extends StatelessWidget {
  const PickerModalPage({super.key, required this.routeState});

  final RouteState routeState;

  static const List<String> _options = [
    'Arquitetura Feature-First',
    'AutoInjector + Upward Resolution',
    'Page-Scoped State (provide)',
    'Navigator 2.0 + RouterOutlet',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final origin = routeState.arguments is String
        ? routeState.arguments! as String
        : 'Acesso direto (sem arguments na URL)';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seletor Empilhado (pushNamed)'),
        leading: IconButton(
          tooltip: 'Voltar sem selecionar',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusBadge(
                          label: 'RouteState.arguments',
                          tone: BadgeTone.info,
                        ),
                        StatusBadge(
                          label: 'context.pop(result)',
                          tone: BadgeTone.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Escolha um valor para devolver à rota anterior',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Argumento recebido: $origin',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final option in _options)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: OutlinedButton(
                          onPressed: () => context.pop<String>(option),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: const Text('Cancelar (pop null)'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
