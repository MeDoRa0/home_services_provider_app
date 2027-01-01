import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../ui/features/account/views/account_screen.dart';
import '../ui/features/bookings/views/arrival_screen.dart';
import '../ui/features/bookings/views/booking_chat_screen.dart';
import '../ui/features/bookings/views/booking_screen.dart';
import '../ui/features/bookings/views/bookings_screen.dart';
import '../ui/features/negotiations/views/negotiation_screen.dart';
import '../ui/features/negotiations/views/propose_screen.dart';
import '../ui/features/notifications/views/notifications_screen.dart';
import '../ui/features/offers/views/offer_screen.dart';
import '../ui/features/portfolio/views/portfolio_screen.dart';
import '../ui/features/profile/views/edit_profile_screen.dart';
import '../ui/features/profile/views/preview_screen.dart';
import '../ui/features/requests/views/request_screen.dart';
import '../ui/features/requests/views/requests_screen.dart';
import '../ui/features/reviews/views/reviews_screen.dart';
import '../ui/features/wallet/views/wallet_screen.dart';
import 'app_shell.dart';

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
  static const reviews = '/reviews';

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
                builder: (_, _) => const WalletScreen(),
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
      GoRoute(
        path: AppRoutes.reviews,
        builder: (_, _) => const ReviewsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
