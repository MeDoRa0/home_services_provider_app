import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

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
        child: Scaffold(
          appBar: AppBar(actions: const [LanguageToggle(), SignOutButton()]),
          body: const Center(child: Text(appName)),
        ),
      ),
    );
  }
}
