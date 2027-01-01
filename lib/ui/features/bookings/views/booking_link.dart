import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../view_models/booking_providers.dart';

/// The way from a request to the provider's booking of it.
class BookingLink extends ConsumerWidget {
  const BookingLink({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = requestBookingIdProvider(requestId);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(l10n.requestBookedWithMe),
          AsyncView(
            value: ref.watch(provider),
            onRetry: () => ref.invalidate(provider),
            builder: (id) => AppButton(
              label: l10n.bookingOpen,
              onPressed: id == null
                  ? null
                  : () => context.push(AppRoutes.booking(id)),
            ),
          ),
        ],
      ),
    );
  }
}
