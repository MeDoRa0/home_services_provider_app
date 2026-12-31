import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../l10n/l10n.dart';
import '../notifications/notifications_button.dart';

/// Stands in for a tab until its own screen is built.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.icon, required this.title});

  final IconData icon;
  final String Function(BuildContext context) title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title(context)),
        actions: const [NotificationsButton()],
      ),
      body: EmptyView(icon: icon, title: context.l10n.comingSoon),
    );
  }
}
