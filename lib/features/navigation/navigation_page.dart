import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/telemetry_event.dart';
import '../../core/services/sandbox_session_service.dart';
import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';

const String _navigationSnippet = '''
// 1. Substitui a pilha e atualiza a URL do navegador
context.navigate('/guide/catalog/2?currency=USD');

// 2. Empilha uma rota modal passando arguments e aguardando retorno tipado
final picked = await context.pushNamed<String>(
  '/picker',
  arguments: 'Origem: NavigationPage',
);

// 3. Na rota empilhada, devolve o resultado para quem chamou:
context.pop('TransitionType.fade');''';

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  String? _lastPickerResult;

  Future<void> _openPicker(String path, String label) async {
    final session = inject<SandboxSessionService>();
    session.record(
      category: TelemetryCategory.route,
      title: 'pushNamed($path)',
      detail: 'Empilhando modal com arguments e aguardando pop(result)',
    );
    final result = await context.pushNamed<String>(
      path,
      arguments: 'Solicitado via $label',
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                title: 'Navegação Declarativa, Arguments & Transições',
                subtitle: 'No Flutter Modular v7, navigate() substitui o histórico e assume a URL do navegador, enquanto pushNamed<T>() empilha telas modais com arguments e retorno tipado via Future.',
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
                        '1. pushNamed<String>() com arguments + pop(result) + Transições',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Abra a mesma página seletora usando diferentes PageTransitions registradas no AppModule e veja o valor retornado pelo context.pop(result):',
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
                                  'Resultado devolvido pelo Future de pushNamed: "$_lastPickerResult"',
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
                        '2. navigate() dentro do RouterOutlet (URL + Query Params)',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Estes atalhos trocam o conteúdo do RouterOutlet preservando o AppShell e refletindo a rota diretamente na barra de URL:',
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
                            child: const Text('Catálogo #2 (USD + Highlight)'),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                context.navigate('/guide/catalog/3/details'),
                            child: const Text('Catálogo #3 (/details)'),
                          ),
                          OutlinedButton(
                            onPressed: () => context.navigate('/guide/guards'),
                            child: const Text('Ir para Route Guards'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const CodeSnippetCard(
                title: 'Navegação tipada com arguments e pop(result)',
                code: _navigationSnippet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
