import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import 'src/account/account_gate.dart';
import 'src/router/app_router.dart';

const appName = 'بيتك تمام - فني';

Future<void> main() => runBytkTamamApp(
  config: AppConfig.fromEnvironment,
  app: const ProviderApp(config: AppConfig.fromEnvironment),
);

class ProviderApp extends StatelessWidget {
  const ProviderApp({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return BytkTamamApp(
      brand: AppBrand.provider,
      title: appName,
      config: config,
      home: AuthGate(
        appName: appName,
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
