import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';

/// Opens the notifications, with the number of unread ones. For the app bar of
/// every tab.
class NotificationsButton extends ConsumerWidget {
  const NotificationsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread =
        ref
            .watch(
              unreadNotificationCountProvider(NotificationAudience.provider),
            )
            .value ??
        0;
    return IconButton(
      onPressed: () => context.push(AppRoutes.notifications),
      tooltip: context.l10n.notificationsTitle,
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}
