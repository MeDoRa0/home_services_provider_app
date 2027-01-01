import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../offers/view_models/own_offers.dart';

final _changesProvider = NotifierProvider.autoDispose
    .family<ChangeCounter, int, String>(
      (id) => ChangeCounter(
        (ref) =>
            ref.watch(negotiationRepositoryProvider).negotiationChanges(id),
      ),
    );

/// The old proposals stay while they are read again.
final negotiationProvider = AsyncNotifierProvider.autoDispose
    .family<NegotiationController, Negotiation, String>(
      NegotiationController.new,
      retry: (_, _) => null,
    );

/// The steps throw `DataFailure` when they are not done.
class NegotiationController extends AsyncNotifier<Negotiation> {
  NegotiationController(this._id);

  final String _id;

  @override
  Future<Negotiation> build() {
    ref.watch(_changesProvider(_id));
    return ref.watch(negotiationRepositoryProvider).getNegotiation(_id);
  }

  Future<void> propose(Terms terms) =>
      _step((repository) => repository.propose(_id, terms));

  Future<void> accept(int version) =>
      _step((repository) => repository.accept(_id, version));

  Future<void> end() => _step((repository) => repository.end(_id));

  Future<void> _step(
    Future<void> Function(NegotiationRepository repository) step,
  ) async {
    try {
      await step(ref.read(negotiationRepositoryProvider));
    } finally {
      // Also after a failure: the customer may have changed it.
      if (ref.mounted) {
        ref
          ..invalidateSelf()
          ..invalidate(ownOffersProvider);
      }
    }
  }
}
