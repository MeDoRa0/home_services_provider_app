import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../requests/request_view.dart';
import 'own_offers.dart';
import 'terms_form.dart';

/// Sends an offer on a request, from the page of that request.
class OfferScreen extends ConsumerWidget {
  const OfferScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.offerSend)),
      body: SafeArea(
        child: RequestView(
          requestId: requestId,
          builder: (details) => TermsForm(
            request: details.request,
            sendLabel: l10n.offerSend,
            sentMessage: l10n.offerSent,
            // The page of the request shows what happened: it is gone, already
            // has an offer, or the debt stops new ones.
            finalFailures: const {
              'NOT_FOUND',
              'REQUEST_NOT_OPEN',
              'OFFER_EXISTS',
              'PROVIDER_BLOCKED',
            },
            onSend: (terms, cancellationFeePiasters) => ref
                .read(ownOffersProvider.notifier)
                .submit(
                  requestId,
                  terms,
                  cancellationFeePiasters: cancellationFeePiasters,
                ),
          ),
        ),
      ),
    );
  }
}
