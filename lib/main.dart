import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import 'routing/app_router.dart';
import 'ui/core/l10n/provider_localizations.dart';
import 'ui/features/account/views/account_gate.dart';

Future<void> main() => runBytkTamamApp(
  config: AppConfig.fromEnvironment,
  app: const ProviderApp(config: AppConfig.fromEnvironment),
);

class ProviderApp extends ConsumerWidget {
  const ProviderApp({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Above the app there is no localized context yet. The name on the home
    // screen of the phone follows the phone: strings.xml and InfoPlist.strings.
    final l10n = lookupProviderLocalizations(ref.watch(localeProvider));
    return BytkTamamApp(
      brand: AppBrand.provider,
      title: l10n.appName,
      config: config,
      home: AuthGate(
        appName: l10n.appName,
        demoAccount: config.demoProvider,
        child: const AccountGate(child: _SignedInApp()),
      ),
    );
  }
}

/// The router sits below the gates, so no route opens before the account is
/// verified.
class _SignedInApp extends ConsumerWidget {
  const _SignedInApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      Router.withConfig(config: ref.watch(appRouterProvider));
}
