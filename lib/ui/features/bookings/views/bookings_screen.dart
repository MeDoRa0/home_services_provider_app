import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../notifications/views/notifications_button.dart';
import '../../registration/view_models/service_catalog.dart';
import '../../requests/views/request_texts.dart';
import '../view_models/booking_providers.dart';
import 'booking_texts.dart';

/// The provider's bookings: upcoming, current, and past.
class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.tabBookings),
          actions: const [NotificationsButton()],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.bookingsUpcoming),
              Tab(text: l10n.bookingsCurrent),
              Tab(text: l10n.bookingsPast),
            ],
          ),
        ),
        body: AsyncView(
          value: ref.watch(ownBookingsProvider),
          onRetry: () => ref.invalidate(ownBookingsProvider),
          builder: (bookings) {
            bool isUpcoming(Booking booking) =>
                booking.status == BookingStatus.confirmed;
            return TabBarView(
              children: [
                _BookingList(
                  // The next appointment comes first.
                  bookings: bookings.reversed.where(isUpcoming).toList(),
                  emptyTitle: l10n.bookingsUpcomingEmpty,
                ),
                _BookingList(
                  bookings: [
                    for (final booking in bookings)
                      if (!isUpcoming(booking) && !booking.isEnded) booking,
                  ],
                  emptyTitle: l10n.bookingsCurrentEmpty,
                ),
                _BookingList(
                  bookings: [
                    for (final booking in bookings)
                      if (booking.isEnded) booking,
                  ],
                  emptyTitle: l10n.bookingsPastEmpty,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BookingList extends ConsumerWidget {
  const _BookingList({required this.bookings, required this.emptyTitle});

  final List<Booking> bookings;
  final String emptyTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The names are a detail here, so the list does not wait for them.
    final catalog = ref.watch(serviceCatalogProvider).value;
    return RefreshableList(
      onRefresh: () {
        ref.invalidate(serviceCatalogProvider);
        return ref.refresh(ownBookingsProvider.future);
      },
      empty: EmptyView(icon: Icons.event_note_outlined, title: emptyTitle),
      children: [
        for (final booking in bookings)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
            child: _BookingCard(booking: booking, catalog: catalog),
          ),
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.catalog});

  final Booking booking;

  /// Null while the names load.
  final ServiceCatalog? catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final areaName = catalogName(catalog?.areas, booking.areaId, locale);
    return AppCard(
      onTap: () => context.push(AppRoutes.booking(booking.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                catalogName(catalog?.categories, booking.categoryId, locale) ??
                    l10n.requestUnknownCategory,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              BookingStatusBadge(status: booking.status),
            ],
          ),
          IconLine(icon: Icons.person_outline, text: booking.customerName),
          if (areaName != null)
            IconLine(icon: Icons.location_on_outlined, text: areaName),
          IconLine(
            icon: Icons.schedule,
            text: formatCairoDateTime(booking.terms.arrivalAt, locale),
          ),
          IconLine(
            icon: Icons.payments_outlined,
            text: formatPiasters(booking.terms.pricePiasters, locale),
          ),
        ],
      ),
    );
  }
}
