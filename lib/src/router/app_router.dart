import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_screen.dart';
import '../l10n/l10n.dart';
import 'app_shell.dart';
import 'coming_soon_screen.dart';

abstract final class AppRoutes {
  static const requests = '/';
  static const bookings = '/bookings';
  static const wallet = '/wallet';
  static const account = '/account';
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
                builder: (_, _) => ComingSoonScreen(
                  icon: Icons.home_repair_service_outlined,
                  title: (context) => context.l10n.tabRequests,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bookings,
                builder: (_, _) => ComingSoonScreen(
                  icon: Icons.event_note_outlined,
                  title: (context) => context.l10n.tabBookings,
                ),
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
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
