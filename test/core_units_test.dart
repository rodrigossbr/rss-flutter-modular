import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rss_flutter_modular/app_module.dart';
import 'package:rss_flutter_modular/core/config/app_config.dart';
import 'package:rss_flutter_modular/core/i18n/app_i18n.dart';
import 'package:rss_flutter_modular/core/models/catalog_item.dart';
import 'package:rss_flutter_modular/core/models/telemetry_event.dart';
import 'package:rss_flutter_modular/core/services/catalog_service.dart';
import 'package:rss_flutter_modular/core/services/sandbox_session_service.dart';
import 'package:rss_flutter_modular/core/state/theme_controller.dart';
import 'package:rss_flutter_modular/core/theme/app_theme.dart';
import 'package:rss_flutter_modular/core/utils/modular_transitions.dart';
import 'package:rss_flutter_modular/core/utils/url_launcher_helper.dart';
import 'package:rss_flutter_modular/features/di_lifecycle/di_lifecycle_services.dart';
import 'package:rss_flutter_modular/features/guards/vault_access_guard.dart';
import 'package:rss_flutter_modular/features/scoped_state/scoped_state_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Core models & services', () {
    test('CatalogItem formats BRL and USD prices accurately', () {
      final item = sampleCatalogItems.first;
      expect(item.priceFor('BRL'), item.priceBrl);
      expect(item.priceFor('usd'), item.priceUsd);
      expect(item.formattedPrice('BRL'), 'R\$ 8499,90');
      expect(item.formattedPrice('USD'), 'US\$ 1699.90');
    });

    test('CatalogService returns all items and handles missing IDs', () {
      final service = CatalogService();
      expect(service.allItems.length, 3);
      expect(service.findById('2')?.name, 'Monitor Ultrawide 34 QHD');
      expect(service.findById('999'), isNull);
    });

    test('TelemetryEvent formats HH:mm:ss timestamp', () {
      final event = TelemetryEvent(
        id: 1,
        category: TelemetryCategory.route,
        title: 'Test',
        detail: 'Detail',
        timestamp: DateTime(2026, 12, 27, 9, 5, 3),
      );
      expect(event.formattedTime, '09:05:03');
    });

    test('SandboxSessionService tracks role, access, cap, and clear', () {
      final session = SandboxSessionService();
      expect(session.hasVaultAccess, isFalse);
      expect(session.activeRole, 'viewer');
      expect(session.isAdmin, isFalse);

      // No-op calls should not log duplicates.
      session.setVaultAccess(false);
      session.setRole('viewer');
      session.clearEvents();
      expect(session.events, isEmpty);

      session.setVaultAccess(true);
      session.setRole('admin');
      expect(session.hasVaultAccess, isTrue);
      expect(session.isAdmin, isTrue);
      expect(session.events.length, 2);

      for (var i = 0; i < SandboxSessionService.maxEvents + 5; i++) {
        session.record(
          category: TelemetryCategory.route,
          title: 'Event $i',
          detail: 'detail',
        );
      }
      expect(session.events.length, SandboxSessionService.maxEvents);

      session.clearEvents();
      expect(session.events, isEmpty);

      session.dispose();
      // Recording after dispose safely ignores notifications.
      session.record(
        category: TelemetryCategory.state,
        title: 'Post-dispose',
        detail: 'safe',
      );
    });

    test('ThemeController persists and restores dark/light modes', () async {
      SharedPreferences.setMockInitialValues({
        'rss_flutter_modular_theme': 'light',
      });
      final prefs = await SharedPreferences.getInstance();
      final controller = ThemeController(prefs: prefs);
      expect(controller.mode, ThemeMode.light);
      expect(controller.isDark, isFalse);

      await controller.setTheme(ThemeMode.light); // no-op
      await controller.toggleTheme();
      expect(controller.isDark, isTrue);
      expect(prefs.getString('rss_flutter_modular_theme'), 'dark');

      await controller.setTheme(ThemeMode.light);
      expect(controller.mode, ThemeMode.light);
      expect(prefs.getString('rss_flutter_modular_theme'), 'light');
    });

    test(
      'I18nController resolves ?lang=, saved prefs, locale, and toggles',
      () async {
        expect(parseLangParam(null), isNull);
        expect(parseLangParam('pt'), AppLang.pt);
        expect(parseLangParam('pt-BR'), AppLang.pt);
        expect(parseLangParam('en_US'), AppLang.en);
        expect(parseLangParam('fr'), isNull);

        expect(
          resolveInitialAppLang(
            uri: Uri.parse('https://example.com/?lang=en'),
            savedCode: 'pt',
            deviceLocaleCode: 'pt',
          ),
          AppLang.en,
        );
        expect(
          resolveInitialAppLang(
            uri: Uri.parse('https://example.com/'),
            savedCode: 'pt',
            deviceLocaleCode: 'en',
          ),
          AppLang.pt,
        );
        expect(
          resolveInitialAppLang(
            uri: Uri.parse('https://example.com/'),
            deviceLocaleCode: 'pt',
          ),
          AppLang.pt,
        );
        expect(
          resolveInitialAppLang(
            uri: Uri.parse('https://example.com/'),
            deviceLocaleCode: 'en',
          ),
          AppLang.en,
        );

        SharedPreferences.setMockInitialValues({
          'rss_flutter_modular_lang': 'en',
        });
        final prefs = await SharedPreferences.getInstance();
        final i18n = I18nController(
          prefs: prefs,
          initialUri: Uri.parse('https://example.com/'),
        );
        expect(i18n.lang, AppLang.en);
        expect(i18n.isPt, isFalse);
        expect(i18n.strings.copyBtn, 'Copy');

        await i18n.setLang(AppLang.en); // no-op
        await i18n.toggleLang();
        expect(i18n.lang, AppLang.pt);
        expect(i18n.strings.copyBtn, 'Copiar');
        expect(prefs.getString('rss_flutter_modular_lang'), 'pt');
      },
    );

    test('AppTheme, AppConfig, ModularTransitions, and URL stub initialize cleanly', () {
      final dark = AppTheme.dark();
      final light = AppTheme.light();
      expect(dark.brightness, Brightness.dark);
      expect(light.brightness, Brightness.light);
      expect(AppConfig.appVersion, isNotEmpty);

      final slidePage = ModularTransitions.slideFromRight.buildPage(
        const ValueKey('s'),
        const SizedBox(),
      );
      final scalePage = ModularTransitions.scaleFade.buildPage(
        const ValueKey('sc'),
        const SizedBox(),
      );
      expect(slidePage, isNotNull);
      expect(scalePage, isNotNull);

      openExternalUrl(AppConfig.githubUrl);
    });
  });

  group('Feature services, models & guards', () {
    test('FeatureSessionTracker, EphemeralToken, ScopedCounterViewModel, PageResource', () {
      final session = SandboxSessionService();
      final tracker = FeatureSessionTracker(session);
      expect(tracker.instanceId, startsWith('mod-'));
      expect(tracker.recordAccess(), 1);
      expect(tracker.isDisposed, isFalse);
      tracker.dispose();
      expect(tracker.isDisposed, isTrue);

      final t1 = EphemeralToken();
      final t2 = EphemeralToken();
      expect(t1.tokenId, isNot(equals(t2.tokenId)));

      final vm = ScopedCounterViewModel();
      vm.increment();
      expect(vm.count, 1);
      vm.toggleLabel();
      expect(vm.label, contains('Nota atualizada'));
      vm.toggleLabel();
      expect(vm.label, 'Estado inicial');
      vm.reset();
      expect(vm.count, 0);
      vm.dispose();

      final res = PageResource(session);
      expect(res.disposed, isFalse);
      res.dispose();
      expect(res.disposed, isTrue);
    });

    test(
      'vaultAccessGuard enforces auth and admin role via live Modular graph',
      () {
        bootstrapModule(appModule);
        final session = inject<SandboxSessionService>();
        final state = RouteState(uri: Uri.parse('/vault'));

        session.setVaultAccess(false);
        session.setRole('viewer');
        expect(
          vaultAccessGuard(state),
          '/guide/guards?blocked=true&reason=auth',
        );

        session.setVaultAccess(true);
        expect(
          vaultAccessGuard(state),
          '/guide/guards?blocked=true&reason=role',
        );

        session.setRole('admin');
        expect(vaultAccessGuard(state), isNull);
      },
    );
  });
}
