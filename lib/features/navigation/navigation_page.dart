import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../core/models/telemetry_event.dart';
import '../../core/services/sandbox_session_service.dart';
import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  String? _lastPickerResult;

  Future<void> _openPicker(String path, String label) async {
    final s = AppStrings.of(context);
    final session = inject<SandboxSessionService>();
    session.record(
      category: TelemetryCategory.route,
      title: 'pushNamed($path)',
      detail: 'Empilhando modal com arguments e aguardando pop(result)',
    );
    final result = await context.pushNamed<String>(
      path,
      arguments: '${s.navRequestedVia} $label',
    );
    if (!mounted) return;
    if (result != null) {
      session.record(
        category: TelemetryCategory.route,
        title: 'pop(result) recebido',
        detail: 'Valor devolvido: "$result"',
      );
      setState(() => _lastPickerResult = result);
    }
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
                title: s.navPageTitle,
                subtitle: s.navPageSubtitle,
                badgeLabel: 'navigate • pushNamed • CustomTransition',
                badgeTone: BadgeTone.info,
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.navSection1Title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.navSection1Subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.74),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _openPicker(
                              '/picker',
                              'CustomTransition Slide',
                            ),
                            icon: const Icon(Icons.slideshow_rounded),
                            label: const Text('Slide + Fade (/picker)'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _openPicker(
                              '/picker-scale',
                              'CustomTransition Scale',
                            ),
                            icon: const Icon(Icons.zoom_out_map_rounded),
                            label: const Text('Scale + Fade (/picker-scale)'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _openPicker(
                              '/picker-fade',
                              'TransitionType.fade',
                            ),
                            icon: const Icon(Icons.blur_on_rounded),
                            label: const Text('Fade Preset (/picker-fade)'),
                          ),
                        ],
                      ),
                      if (_lastPickerResult != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.secondary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: scheme.secondary.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                color: scheme.secondary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${s.navPushResultPrefix} "$_lastPickerResult"',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.navSection2Title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.navSection2Subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.74),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton(
                            onPressed: () => context.navigate(
                              '/guide/catalog/2?currency=USD&highlight=true',
                            ),
                            child: Text(s.navCatalog2Btn),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                context.navigate('/guide/catalog/3/details'),
                            child: Text(s.navCatalog3Btn),
                          ),
                          OutlinedButton(
                            onPressed: () => context.navigate('/guide/guards'),
                            child: Text(s.navGoGuardsBtn),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              CodeSnippetCard(title: s.navSnippetTitle, code: s.navSnippet),
            ],
          ),
        ),
      ),
    );
  }
}
