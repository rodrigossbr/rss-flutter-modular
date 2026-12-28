import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'scoped_state_models.dart';

const String _scopedStateSnippet = '''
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
final count = context.select<ScopedCounterViewModel, int>((vm) => vm.count);''';

class ScopedStatePage extends StatelessWidget {
  const ScopedStatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final resource = context.read<PageResource>();
    final streamTick = context.watch<StreamValue<int>>().value ?? 0;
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
                title: 'Estado por Rota (Page-Scoped State)',
                subtitle: 'No Flutter Modular v7, ViewModels vivem 1:1 com a rota via provide(). Ao sair da página, ChangeNotifiers, Streams e recursos Disposable são descartados automaticamente.',
                badgeLabel: 'watch • select • read',
                badgeTone: BadgeTone.info,
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            context.read<ScopedCounterViewModel>().increment(),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Incrementar count'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context
                            .read<ScopedCounterViewModel>()
                            .toggleLabel(),
                        icon: const Icon(Icons.edit_note_rounded),
                        label: const Text('Alterar apenas nota'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.read<ScopedCounterViewModel>().reset(),
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('Resetar'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 760;
                  const watchCard = _WatchObserverCard();
                  const selectCard = _SelectObserverCard();
                  if (!wide) {
                    return const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [watchCard, SizedBox(height: 14), selectCard],
                    );
                  }
                  return const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: watchCard),
                      SizedBox(width: 14),
                      Expanded(child: selectCard),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stream + Recurso Disposable vinculados à rota',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'A Stream é cancelada e o PageResource recebe dispose() assim que você sai de /guide/state.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: scheme.onSurface.withValues(
                                    alpha: 0.72,
                                  ),
                                ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          StatusBadge(
                            label: 'StreamValue<int>: ${streamTick}s',
                            tone: BadgeTone.info,
                            icon: Icons.timer_outlined,
                          ),
                          StatusBadge(
                            label: 'Disposable: ${resource.resourceId}',
                            tone: BadgeTone.success,
                            icon: Icons.cleaning_services_outlined,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const CodeSnippetCard(
                title: 'Page-Scoped provide() com watch e select',
                code: _scopedStateSnippet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WatchObserverCard extends StatefulWidget {
  const _WatchObserverCard();

  @override
  State<_WatchObserverCard> createState() => _WatchObserverCardState();
}

class _WatchObserverCardState extends State<_WatchObserverCard> {
  int _builds = 0;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScopedCounterViewModel>();
    _builds++;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'context.watch<VM>()',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusBadge(label: 'Builds: $_builds', tone: BadgeTone.warning),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Reconstroi em TODA notificação do ViewModel (tanto ao mudar count quanto ao mudar a nota).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurface.withValues(alpha: 0.72)),
            ),
            const SizedBox(height: 12),
            Text(
              'count = ${vm.count}\nnota  = "${vm.label}"',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectObserverCard extends StatefulWidget {
  const _SelectObserverCard();

  @override
  State<_SelectObserverCard> createState() => _SelectObserverCardState();
}

class _SelectObserverCardState extends State<_SelectObserverCard> {
  int _builds = 0;

  @override
  Widget build(BuildContext context) {
    final count = context.select<ScopedCounterViewModel, int>((vm) => vm.count);
    _builds++;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'context.select<VM, int>()',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusBadge(label: 'Builds: $_builds', tone: BadgeTone.success),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Clique em "Alterar apenas nota" e observe: este card NÃO reconstroi porque vm.count não mudou!',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurface.withValues(alpha: 0.72)),
            ),
            const SizedBox(height: 12),
            Text(
              'selected count = $count',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
