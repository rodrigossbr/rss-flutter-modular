import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../core/services/sandbox_session_service.dart';
import '../../shared/widgets/status_badge.dart';

/// Top-level route protected by `vaultAccessGuard`.
class ProtectedVaultPage extends StatelessWidget {
  const ProtectedVaultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = inject<SandboxSessionService>();
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.vaultAppBarTitle),
        leading: IconButton(
          tooltip: s.vaultBackTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.navigate('/guide/guards'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusBadge(
                          label: s.vaultApprovedBadge,
                          tone: BadgeTone.success,
                          icon: Icons.verified_user_outlined,
                        ),
                        const StatusBadge(
                          label: 'Role: admin',
                          tone: BadgeTone.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.vaultHeadline,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${s.vaultBodyPrefix}${session.hasVaultAccess}${s.vaultBodyMiddle}${session.activeRole}${s.vaultBodySuffix}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.78),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () => context.navigate('/guide/guards'),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: Text(s.vaultBackBtn),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            session.setVaultAccess(false);
                            context.navigate('/vault');
                          },
                          icon: const Icon(Icons.logout_rounded),
                          label: Text(s.vaultRevokeBtn),
                        ),
                      ],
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
