import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../data/server_changes.dart';
import '../requests/request_providers.dart';
import '../wallet/own_wallet.dart';

/// Every offer of the provider, newest first.
final ownOffersProvider =
    AsyncNotifierProvider.autoDispose<OwnOffersController, List<OwnOffer>>(
      OwnOffersController.new,
      // The error view has its own retry button.
      retry: (_, _) => null,
    );

class OwnOffersController extends AsyncNotifier<List<OwnOffer>> {
  @override
  Future<List<OwnOffer>> build() {
    ref.watch(ownOfferChangesProvider);
    return ref.watch(offerRepositoryProvider).getOwnOffers();
  }

  /// Throws `DataFailure` when the offer is not sent.
  Future<void> submit(
    String requestId,
    Terms terms, {
    required int cancellationFeePiasters,
  }) async {
    try {
      await ref
          .read(offerRepositoryProvider)
          .submit(
            requestId,
            terms,
            cancellationFeePiasters: cancellationFeePiasters,
          );
    } finally {
      // Also after a failure: the request or the wallet may have changed, or
      // only the answer was lost.
      if (ref.mounted) {
        ref
          ..invalidateSelf()
          ..invalidate(availableRequestsProvider)
          ..invalidate(requestDetailsProvider(requestId))
          ..invalidate(ownWalletProvider);
      }
    }
  }
}
