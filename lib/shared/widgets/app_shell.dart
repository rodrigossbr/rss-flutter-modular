import 'package:flutter_modular/flutter_modular.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/i18n/app_i18n.dart';
import '../../core/services/sandbox_session_service.dart';
import '../../core/state/theme_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/url_launcher_helper.dart';
import 'telemetry_drawer.dart';

class GuideNavItem {
  const GuideNavItem({
    required this.label,
    required this.path,
    required this.matchPrefix,
    required this.badge,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String path;
  final String matchPrefix;
  final String badge;
  final IconData icon;
  final IconData selectedIcon;
}

List<GuideNavItem> buildGuideNavItems(AppStrings s) => [
  GuideNavItem(
    label: s.navOverview,
    path: '/guide/overview',
    matchPrefix: '/guide/overview',
    badge: 'v7',
    icon: Icons.hub_outlined,
    selectedIcon: Icons.hub_rounded,
  ),
  GuideNavItem(
    label: s.navDi,
    path: '/guide/di',
    matchPrefix: '/guide/di',
    badge: 'Module',
    icon: Icons.memory_outlined,
    selectedIcon: Icons.memory_rounded,
  ),
  GuideNavItem(
    label: s.navState,
    path: '/guide/state',
    matchPrefix: '/guide/state',
    badge: 'Scoped',
    icon: Icons.bolt_outlined,
    selectedIcon: Icons.bolt_rounded,
  ),
  GuideNavItem(
    label: s.navNavigation,
    path: '/guide/navigation',
    matchPrefix: '/guide/navigation',
    badge: 'Router',
    icon: Icons.alt_route_outlined,
    selectedIcon: Icons.alt_route_rounded,
  ),
  GuideNavItem(
    label: s.navCatalog,
    path: '/guide/catalog/1',
    matchPrefix: '/guide/catalog',
    badge: ':id',
    icon: Icons.view_quilt_outlined,
    selectedIcon: Icons.view_quilt_rounded,
  ),
  GuideNavItem(
    label: s.navGuards,
    path: '/guide/guards',
    matchPrefix: '/guide/guards',
    badge: 'RBAC',
    icon: Icons.shield_outlined,
    selectedIcon: Icons.shield_rounded,
  ),
  GuideNavItem(
    label: s.navNotFound,
    path: '/guide/rota-inexistente',
    matchPrefix: '/guide/rota-inexistente',
    badge: '404',
    icon: Icons.error_outline_rounded,
    selectedIcon: Icons.error_rounded,
  ),
];

/// Persistent documentation shell mounted at `/guide`.
///
/// Renders the sidebar, top header with live `context.routeState()` URL pill,
/// Dark/Light theme toggle, live Telemetry `endDrawer`, and the nested
/// [RouterOutlet] body.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;
    final routeState = context.routeState();
    final activePath = routeState.uri.path;

    return Scaffold(
      drawer: isDesktop
          ? null
          : Drawer(
              shape: const RoundedRectangleBorder(),
              child: _SideNavigation(
                activePath: activePath,
                onNavigate: (path) {
                  Navigator.of(context).pop();
                  context.navigate(path);
                },
              ),
            ),
      endDrawer: const TelemetryDrawer(),
      body: Row(
        children: [
          if (isDesktop)
            SizedBox(
              width: 262,
              child: _SideNavigation(
                activePath: activePath,
                onNavigate: (path) => context.navigate(path),
              ),
            ),
          Expanded(
            child: Column(
              children: [
                _TopHeader(
                  showMenuButton: !isDesktop,
                  currentUri: routeState.uri.toString(),
                ),
                const Expanded(child: RouterOutlet()),
                const _AppFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({required this.activePath, required this.onNavigate});

  final String activePath;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = AppStrings.of(context);
    final navItems = buildGuideNavItems(s);
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(right: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => onNavigate('/guide/overview'),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF090F1D),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppBrand.oceanCyan.withValues(alpha: 0.4),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Image.asset(
                        AppBrand.logoIconAsset,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              AppBrand.brandGradientVivid.createShader(bounds),
                          child: Text(
                            'RSS Flutter Modular',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          s.shellSubtitle,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: scheme.onSurface.withValues(alpha: 0.65),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              s.shellModulesHeading,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: scheme.onSurface.withValues(alpha: 0.52),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: navItems.length,
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final item = navItems[index];
                final active = activePath.startsWith(item.matchPrefix);
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onNavigate(item.path),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? scheme.primary.withValues(alpha: 0.14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: active
                          ? Border.all(
                              color: scheme.primary.withValues(alpha: 0.35),
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          active ? item.selectedIcon : item.icon,
                          size: 19,
                          color: active
                              ? scheme.primary
                              : scheme.onSurface.withValues(alpha: 0.72),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.label,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: active
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: active
                                      ? scheme.primary
                                      : scheme.onSurface.withValues(
                                          alpha: 0.88,
                                        ),
                                ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            item.badge,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_mosaic_outlined,
                    size: 16,
                    color: scheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.shellSidebarNote,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({required this.showMenuButton, required this.currentUri});

  final bool showMenuButton;
  final String currentUri;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = context.watch<ThemeController>();
    final i18n = context.watch<I18nController>();
    final s = i18n.strings;
    final session = inject<SandboxSessionService>();
    final compact = MediaQuery.sizeOf(context).width < 720;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          if (showMenuButton)
            Builder(
              builder: (ctx) => IconButton(
                tooltip: s.shellOpenMenuTooltip,
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
          Expanded(
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppBrand.emerald,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      currentUri,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          ListenableBuilder(
            listenable: session,
            builder: (context, _) {
              final count = session.events.length;
              return Builder(
                builder: (ctx) => compact
                    ? IconButton(
                        tooltip:
                            '${s.shellInspectorTooltipPrefix} ($count ${s.shellEventsWord})',
                        icon: Badge.count(
                          count: count,
                          isLabelVisible: count > 0,
                          child: const Icon(Icons.monitor_heart_outlined),
                        ),
                        onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                      )
                    : OutlinedButton.icon(
                        onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                        ),
                        icon: const Icon(
                          Icons.monitor_heart_outlined,
                          size: 16,
                        ),
                        label: Text('${s.shellInspectorLabel} ($count)'),
                      ),
              );
            },
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: s.langToggleTooltip,
            child: InkWell(
              key: const ValueKey('lang-toggle-btn'),
              borderRadius: BorderRadius.circular(8),
              onTap: i18n.toggleLang,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'PT',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: i18n.isPt
                            ? scheme.primary
                            : scheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '|',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: scheme.onSurface.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    Text(
                      'EN',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: !i18n.isPt
                            ? scheme.primary
                            : scheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: theme.isDark ? s.shellThemeToLight : s.shellThemeToDark,
            icon: Icon(
              theme.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: theme.toggleTheme,
          ),
          if (!compact) ...[
            const SizedBox(width: 4),
            OutlinedButton.icon(
              onPressed: () => openExternalUrl(AppConfig.githubUrl),
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 15),
              label: const Text('GitHub'),
            ),
          ],
        ],
      ),
    );
  }
}

class _AppFooter extends StatelessWidget {
  const _AppFooter();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = AppStrings.of(context);
    final muted = scheme.onSurface.withValues(alpha: 0.65);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 6,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset(
                  AppBrand.logoIconAsset,
                  width: 18,
                  height: 18,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  s.shellFooterCopy,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: muted),
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => openExternalUrl(AppConfig.modularDocsUrl),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(
                  s.shellDocsLink,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppBrand.brandGradient,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'v${AppConfig.appVersion}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
