import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_screen.dart';
import '../bookings/arrival_screen.dart';
import '../bookings/booking_chat_screen.dart';
import '../bookings/booking_screen.dart';
import '../bookings/bookings_screen.dart';
import '../l10n/l10n.dart';
import '../negotiations/negotiation_screen.dart';
import '../negotiations/propose_screen.dart';
import '../notifications/notifications_screen.dart';
import '../offers/offer_screen.dart';
import '../portfolio/portfolio_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../profile/preview_screen.dart';
import '../requests/request_screen.dart';
import '../requests/requests_screen.dart';
import 'app_shell.dart';
import 'coming_soon_screen.dart';

abstract final class AppRoutes {
  static const requests = '/';
  static const bookings = '/bookings';
  static const wallet = '/wallet';
  static const account = '/account';

  // Outside the shell, so these cover the tabs.
  static const notifications = '/notifications';
  static const editProfile = '/edit-profile';
  static const portfolio = '/portfolio';
  static const preview = '/preview';

  static String request(String id) => '/request/$id';

  static String sendOffer(String requestId) => '/request/$requestId/offer';

  static String negotiation(String id) => '/negotiation/$id';

  /// The negotiation, starting at its chat.
  static String negotiationChat(String id) => '/negotiation/$id?tab=chat';

  static String propose(String negotiationId) =>
      '/negotiation/$negotiationId/propose';

  static String booking(String id) => '/booking/$id';

  static String arrival(String bookingId) => '/booking/$bookingId/arrival';

  static String bookingChat(String bookingId) => '/booking/$bookingId/chat';
}

/// Lives as long as one signed-in session, so every login starts at the
/// requests.
final appRouterProvider = Provider.autoDispose<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.requests,
                builder: (_, _) => const RequestsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bookings,
                builder: (_, _) => const BookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.wallet,
                builder: (_, _) => ComingSoonScreen(
                  icon: Icons.account_balance_wallet_outlined,
                  title: (context) => context.l10n.tabWallet,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (_, _) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.request(':id'),
        builder: (_, state) =>
            RequestScreen(requestId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.sendOffer(':id'),
        builder: (_, state) =>
            OfferScreen(requestId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.negotiation(':id'),
        builder: (_, state) => NegotiationScreen(
          negotiationId: state.pathParameters['id']!,
          startsAtChat: state.uri.queryParameters['tab'] == 'chat',
        ),
      ),
      GoRoute(
        path: AppRoutes.propose(':id'),
        builder: (_, state) =>
            ProposeScreen(negotiationId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.booking(':id'),
        builder: (_, state) =>
            BookingScreen(bookingId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.arrival(':id'),
        builder: (_, state) =>
            ArrivalScreen(bookingId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.bookingChat(':id'),
        builder: (_, state) =>
            BookingChatScreen(bookingId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.portfolio,
        builder: (_, _) => const PortfolioScreen(),
      ),
      GoRoute(
        path: AppRoutes.preview,
        builder: (_, _) => const PreviewScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
