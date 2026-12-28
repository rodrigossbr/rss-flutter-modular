import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/sandbox_session_service.dart';
import '../../shared/widgets/code_snippet_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';

const String _guardSnippet = '''
String? vaultAccessGuard(RouteState state) {
  final session = inject<SandboxSessionService>();
  if (!session.hasVaultAccess) {
    return '/guide/guards?blocked=true&reason=auth';
  }
  if (!session.isAdmin) {
    return '/guide/guards?blocked=true&reason=role';
  }
  return null; // acesso liberado!
}

// Registro no AppModule:
c.route(
  '/vault',
  guards: [vaultAccessGuard],
  transition: ModularTransitions.scaleFade,
  child: (ctx, state) => const ProtectedVaultPage(),
);''';

class GuardsPage extends StatelessWidget {
  const GuardsPage({super.key, required this.routeState});

  final RouteState routeState;

  @override
  Widget build(BuildContext context) {
    final session = inject<SandboxSessionService>();
    final blocked = routeState.query['blocked'] == 'true';
    final reason = routeState.query['reason'];
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: ListenableBuilder(
            listenable: session,
            builder: (context, _) {
              final canEnter = session.hasVaultAccess && session.isAdmin;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    title: 'Route Guards Funcionais & RBAC',
                    subtitle: 'Guards no Flutter Modular v7 são funções puras `String? Function(RouteState)`. Retorne null para permitir a navegação ou uma URL de redirecionamento para bloquear.',
                    badgeLabel: 'ModularGuard • inject<T>()',
                    badgeTone: BadgeTone.danger,
                  ),
                  const SizedBox(height: 20),
                  if (blocked) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: scheme.error.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.gpp_bad_outlined, color: scheme.error),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              reason == 'role'
                                  ? 'Acesso negado pelo vaultAccessGuard (RBAC): altere a role para "admin" para desbloquear /vault.'
                                  : 'Acesso negado pelo vaultAccessGuard: habilite a sessão simulada e a role "admin" para acessar /vault.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              Text(
                                'Controles de Sessão & Role (SandboxSessionService)',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              StatusBadge(
                                label: canEnter
                                    ? 'Acesso /vault Liberado'
                                    : 'Acesso /vault Bloqueado',
                                tone: canEnter
                                    ? BadgeTone.success
                                    : BadgeTone.danger,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Sessão autenticada'),
                            subtitle: Text(
                              session.hasVaultAccess
                                  ? 'hasVaultAccess = true (passa na checagem de autenticação)'
                                  : 'hasVaultAccess = false (redireciona com ?reason=auth)',
                            ),
                            value: session.hasVaultAccess,
                            onChanged: session.setVaultAccess,
                          ),
                          const Divider(height: 20),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Role ativa:',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              ChoiceChip(
                                label: const Text('viewer'),
                                selected: !session.isAdmin,
                                onSelected: (_) => session.setRole('viewer'),
                              ),
                              ChoiceChip(
                                label: const Text('admin'),
                                selected: session.isAdmin,
                                onSelected: (_) => session.setRole('admin'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: () => context.navigate('/vault'),
                            icon: Icon(
                              canEnter
                                  ? Icons.lock_open_rounded
                                  : Icons.lock_outline_rounded,
                            ),
                            label: const Text(
                              'Testar Navegação para /vault (Guard)',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const CodeSnippetCard(
                    title: 'lib/features/guards/vault_access_guard.dart',
                    code: _guardSnippet,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
