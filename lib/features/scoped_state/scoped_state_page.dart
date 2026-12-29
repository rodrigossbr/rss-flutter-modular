import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'scoped_state_models.dart';

class ScopedStatePage extends StatelessWidget {
  const ScopedStatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final resource = context.read<PageResource>();
    final streamTick = context.watch<StreamValue<int>>().value ?? 0;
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
                title: s.stateTitle,
                subtitle: s.stateSubtitle,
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
                        label: Text(s.stateIncrementBtn),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context
                            .read<ScopedCounterViewModel>()
                            .toggleLabel(),
                        icon: const Icon(Icons.edit_note_rounded),
                        label: Text(s.stateToggleNoteBtn),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.read<ScopedCounterViewModel>().reset(),
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: Text(s.stateResetBtn),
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
                            s.stateStreamCardTitle,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.stateStreamCardSubtitle,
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
              CodeSnippetCard(title: s.stateSnippetTitle, code: s.stateSnippet),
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
    final s = AppStrings.of(context);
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
              s.stateWatchDesc,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurface.withValues(alpha: 0.72)),
            ),
            const SizedBox(height: 12),
            Text(
              'count = ${vm.count}\n${s.stateNoteField} = "${vm.label}"',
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
    final s = AppStrings.of(context);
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
              s.stateSelectDesc,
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
