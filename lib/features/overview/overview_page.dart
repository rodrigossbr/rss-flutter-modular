import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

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

const List<_TopicCardData> _topics = [
  _TopicCardData(
    title: 'DI Modular & Auto-Dispose',
    badge: 'createModule',
    description: 'Compare Singletons raiz (CoreModule), Singletons de Feature descartados ao sair da rota e Factories efêmeras.',
    path: '/guide/di',
    icon: Icons.memory_rounded,
  ),
  _TopicCardData(
    title: 'Estado por Rota (Scoped)',
    badge: 'provide()',
    description: 'Use addChangeNotifier, addStream e Disposable com context.watch vs context.select para rebuilds granulares.',
    path: '/guide/state',
    icon: Icons.bolt_rounded,
  ),
  _TopicCardData(
    title: 'Navegação & Transições',
    badge: 'Navigator 2.0',
    description: 'Teste navigate(), pushNamed<T>() com arguments/pop(result), replace() e presets CustomTransition ao vivo.',
    path: '/guide/navigation',
    icon: Icons.alt_route_rounded,
  ),
  _TopicCardData(
    title: 'Parâmetros & RouterOutlet',
    badge: ':id + ?query',
    description: 'Capture path params, query strings e rotas filhas aninhadas sem recriar o layout principal.',
    path: '/guide/catalog/1',
    icon: Icons.view_quilt_rounded,
  ),
  _TopicCardData(
    title: 'Route Guards & RBAC',
    badge: 'ModularGuard',
    description: 'Bloqueie ou libere a rota /vault usando inject<SandboxSessionService>() com redirecionamento automático.',
    path: '/guide/guards',
    icon: Icons.shield_rounded,
  ),
  _TopicCardData(
    title: 'Fallback 404 Customizado',
    badge: 'Error Route',
    description: 'Navegue para uma URL inexistente e veja como tratar rotas desconhecidas preservando a experiência do usuário.',
    path: '/guide/rota-inexistente',
    icon: Icons.error_outline_rounded,
  ),
];

const String _bootstrapSnippet = '''
final appModule = createModule(
  register: (c) {
    c
      ..module(coreModule) // path-less: binds raiz (nunca descartados)
      ..route(
        '/guide',
        child: (ctx, state) => const AppShell(),
        children: (c) {
          c
            ..route('/overview', child: (ctx, s) => const OverviewPage())
            ..module(diLifecycleModule) // path: '/di' -> auto-dispose ao sair!
            ..module(catalogModule);    // path: '/catalog' -> :id + /details
        },
      )
      ..route('/vault', guards: [vaultAccessGuard], child: (_, _) => const VaultPage());
  },
);''';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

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
                title: 'Guia Interativo Avançado de Flutter Modular v7',
                subtitle: 'Explore na prática a arquitetura modular do Flutter Modular 7.1: módulos funcionais, resolução upward com AutoInjector 2.2, auto-dispose de dependências, estado page-scoped, RouterOutlet e Route Guards.',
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
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                StatusBadge(
                                  label: 'Módulos Funcionais',
                                  tone: BadgeTone.info,
                                ),
                                StatusBadge(
                                  label: 'DI + Auto-Dispose',
                                  tone: BadgeTone.success,
                                ),
                                StatusBadge(
                                  label: 'Navigator 2.0',
                                  tone: BadgeTone.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Dica: abra o "Inspetor" no canto superior direito a qualquer momento',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ele acompanha em tempo real cada RouteState, criação e descarte (dispose) de dependências de feature e redirecionamentos de guards.',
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
                            label: const Text('Começar por DI & Lifecycle'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                Scaffold.of(context).openEndDrawer(),
                            icon: const Icon(Icons.monitor_heart_outlined),
                            label: const Text('Abrir Inspetor'),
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
                      for (final topic in _topics)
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
                        'Anatomia do AppModule no Flutter Modular v7',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Módulos sem path registram dependências compartilhadas na raiz; módulos com path criam escopos isolados que são descartados automaticamente quando sua última rota sai da pilha.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.74),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const CodeSnippetCard(
                        title: 'lib/app_module.dart',
                        code: _bootstrapSnippet,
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
                    'Explorar laboratório',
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
