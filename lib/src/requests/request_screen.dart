import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../bookings/booking_link.dart';
import '../l10n/l10n.dart';
import '../offers/offer_section.dart';
import '../offers/own_offers.dart';
import '../registration/service_catalog.dart';
import '../wallet/own_wallet.dart';
import '../widgets/refreshable_list.dart';
import 'request_details_card.dart';
import 'request_providers.dart';
import 'request_texts.dart';
import 'request_view.dart';

class RequestScreen extends StatelessWidget {
  const RequestScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.requestDetailsTitle)),
      body: SafeArea(
        child: RequestView(
          requestId: requestId,
          builder: (details) => _RequestBody(details: details),
        ),
      ),
    );
  }
}

class _RequestBody extends ConsumerWidget {
  const _RequestBody({required this.details});

  final RequestDetails details;

  Future<void> _refresh(WidgetRef ref) {
    final id = details.request.id;
    ref
      ..invalidate(serviceCatalogProvider)
      ..invalidate(requestPhotosProvider(id))
      ..invalidate(ownOffersProvider)
      ..invalidate(ownWalletProvider);
    return ref.refresh(requestDetailsProvider(id).future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final request = details.request;
    // The name is a detail here, so the page does not wait for it.
    final categories = ref.watch(serviceCatalogProvider).value?.categories;
    return RefreshableList(
      onRefresh: () => _refresh(ref),
      children: [
        Text(
          catalogName(
                categories,
                request.categoryId,
                Localizations.localeOf(context),
              ) ??
              l10n.requestUnknownCategory,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        RequestDetailsCard(details: details),
        if (details.mediaPaths.isNotEmpty) RequestPhotos(requestId: request.id),
        const SizedBox(height: AppSpacing.xl),
        if (request.status == RequestStatus.open)
          OfferSection(requestId: request.id)
        else
          // The others can no longer read a request that is booked.
          BookingLink(requestId: request.id),
      ],
    );
  }
}
