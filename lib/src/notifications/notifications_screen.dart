import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../l10n/l10n.dart';
import '../router/app_router.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _open(BuildContext context, AppNotification item) {
    switch (item.type) {
      case NotificationType.requestAvailable ||
          NotificationType.requestReopened ||
          NotificationType.offerClosed:
        if (item.data case {'request_id': final String id}) {
          context.push(AppRoutes.request(id));
        }
      case NotificationType.proposalReceived ||
          NotificationType.proposalAccepted ||
          NotificationType.negotiationEnded:
        if (item.data case {'negotiation_id': final String id}) {
          context.push(AppRoutes.negotiation(id));
        }
      case NotificationType.messageReceived:
        if (item.data case {'negotiation_id': final String id}) {
          context.push(AppRoutes.negotiationChat(id));
        }
      case NotificationType.bookingConfirmed ||
          NotificationType.customerNotDone ||
          NotificationType.bookingCancelled:
        if (item.data case {'booking_id': final String id}) {
          context.push(AppRoutes.booking(id));
        }
      case NotificationType.debtLimitReached:
        context.go(AppRoutes.wallet);
      case NotificationType.reviewReceived:
        // The reviews are a part of the public profile.
        context.push(AppRoutes.preview);
      case NotificationType.accountVerified || NotificationType.accountRejected:
        context.go(AppRoutes.account);
      default:
      // The rest are for customers, or newer than this version of the app.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.notificationsTitle)),
      body: SafeArea(
        child: NotificationCenter(
          audience: NotificationAudience.provider,
          onOpen: (item) => _open(context, item),
        ),
      ),
    );
  }
}
