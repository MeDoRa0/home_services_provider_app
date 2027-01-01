import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../bookings/view_models/booking_providers.dart';
import '../../registration/view_models/service_catalog.dart';
import '../../requests/views/request_texts.dart';
import '../view_models/own_offers.dart';
import 'own_offer_card.dart';

/// Every offer that the provider sent.
class OwnOffersView extends ConsumerWidget {
  const OwnOffersView({super.key});

  /// Where a tap on the offer leads. Null when nothing can be read any more.
  String? _routeOf(OwnOffer offer, List<Booking> bookings) =>
      switch (offer.status) {
        OfferStatus.active => AppRoutes.request(offer.requestId),
        // A provider has one booking of a request at most.
        OfferStatus.accepted => switch (bookings
            .where((booking) => booking.requestId == offer.requestId)
            .firstOrNull) {
          final booking? => AppRoutes.booking(booking.id),
          null => null,
        },
        OfferStatus.withdrawn || OfferStatus.closed => null,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    // The names and the bookings are details here, so the list does not wait
    // for them.
    final catalog = ref.watch(serviceCatalogProvider).value;
    final bookings = ref.watch(ownBookingsProvider).value ?? const [];
    return AsyncView(
      value: ref.watch(ownOffersProvider),
      onRetry: () => ref.invalidate(ownOffersProvider),
      builder: (offers) => RefreshableList(
        onRefresh: () {
          ref
            ..invalidate(serviceCatalogProvider)
            ..invalidate(ownBookingsProvider);
          return ref.refresh(ownOffersProvider.future);
        },
        empty: EmptyView(
          icon: Icons.local_offer_outlined,
          title: l10n.offersEmpty,
          message: l10n.offersEmptyHint,
        ),
        children: [
          for (final sent in offers)
            Padding(
              key: ValueKey(sent.offer.id),
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
              child: OwnOfferCard(
                sent: sent,
                title:
                    catalogName(
                      catalog?.categories,
                      sent.offer.categoryId,
                      locale,
                    ) ??
                    l10n.requestUnknownCategory,
                areaName: catalogName(
                  catalog?.areas,
                  sent.offer.areaId,
                  locale,
                ),
                onTap: switch (_routeOf(sent.offer, bookings)) {
                  final route? => () => context.push(route),
                  null => null,
                },
              ),
            ),
        ],
      ),
    );
  }
}
