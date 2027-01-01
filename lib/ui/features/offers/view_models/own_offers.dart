import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../../../data/repositories/server_changes.dart';
import '../../requests/view_models/request_providers.dart';
import '../../wallet/view_models/own_wallet.dart';

/// An offer of the provider, and the open negotiation about it.
typedef SentOffer = ({OwnOffer offer, Negotiation? negotiation});

/// Every offer of the provider, newest first. The old ones stay while they are
/// read again.
final ownOffersProvider =
    AsyncNotifierProvider.autoDispose<OwnOffersController, List<SentOffer>>(
      OwnOffersController.new,
      // The error view has its own retry button.
      retry: (_, _) => null,
    );

class OwnOffersController extends AsyncNotifier<List<SentOffer>> {
  @override
  Future<List<SentOffer>> build() async {
    ref
      ..watch(ownOfferChangesProvider)
      ..watch(ownNegotiationChangesProvider);
    final offers = ref.watch(offerRepositoryProvider).getOwnOffers();
    final negotiations = ref
        .watch(negotiationRepositoryProvider)
        .getOpenAsProvider();
    // Fails with the first error itself, which has a message for the user.
    await Future.wait([offers, negotiations]);
    final byOffer = {for (final item in await negotiations) item.offerId: item};
    return [
      for (final offer in await offers)
        (offer: offer, negotiation: byOffer[offer.id]),
    ];
  }

  /// Throws `DataFailure` when the offer is not sent.
  Future<void> submit(
    String requestId,
    Terms terms, {
    required int cancellationFeePiasters,
  }) => _change(
    (repository) => repository.submit(
      requestId,
      terms,
      cancellationFeePiasters: cancellationFeePiasters,
    ),
  );

  /// Throws `DataFailure` when the offer is not withdrawn.
  Future<void> withdraw(String offerId) =>
      _change((repository) => repository.withdraw(offerId));

  Future<void> _change(
    Future<void> Function(OfferRepository repository) change,
  ) async {
    try {
      await change(ref.read(offerRepositoryProvider));
    } finally {
      // Also after a failure: the request or the wallet may have changed, or
      // only the answer was lost.
      if (ref.mounted) {
        ref
          ..invalidateSelf()
          ..invalidate(availableRequestsProvider)
          ..invalidate(requestDetailsProvider)
          ..invalidate(ownWalletProvider);
      }
    }
  }
}
