import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../../../data/repositories/server_changes.dart';
import '../../requests/view_models/request_providers.dart';
import '../../wallet/view_models/own_wallet.dart';

/// Every booking of the provider, the latest appointment first.
final ownBookingsProvider = FutureProvider.autoDispose<List<Booking>>((ref) {
  ref.watch(ownBookingChangesProvider);
  return ref.watch(bookingRepositoryProvider).getOwnAsProvider();
}, retry: (_, _) => null);

/// The id of the provider's booking of a request, or null without one.
final requestBookingIdProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, requestId) async {
      ref.watch(ownBookingChangesProvider);
      final booking = await ref
          .watch(bookingRepositoryProvider)
          .getLatestForRequest(requestId);
      return booking?.id;
    }, retry: (_, _) => null);

final bookingRulesProvider = FutureProvider.autoDispose<BookingRules>(
  (ref) => ref.watch(bookingRepositoryProvider).getRules(),
  retry: (_, _) => null,
);

/// The old booking stays while it is read again.
final bookingProvider = AsyncNotifierProvider.autoDispose
    .family<BookingController, Booking, String>(
      BookingController.new,
      retry: (_, _) => null,
    );

/// The steps throw `DataFailure` when they are not done.
class BookingController extends AsyncNotifier<Booking> {
  BookingController(this._id);

  final String _id;

  @override
  Future<Booking> build() {
    ref.watch(ownBookingChangesProvider);
    return ref.watch(bookingRepositoryProvider).getBooking(_id);
  }

  Future<void> startTrip() => _step((repository) => repository.startTrip(_id));

  Future<void> confirmArrival(String code) =>
      _step((repository) => repository.confirmArrival(_id, code));

  Future<void> startWork() => _step((repository) => repository.startWork(_id));

  Future<void> requestCompletion() =>
      _step((repository) => repository.requestCompletion(_id));

  Future<void> resumeWork() =>
      _step((repository) => repository.resumeWork(_id));

  Future<void> cancel(ProviderCancelReason reason, {String? note}) => _step(
    (repository) => repository.cancelAsProvider(_id, reason, note: note),
  );

  Future<void> _step(
    Future<void> Function(BookingRepository repository) step,
  ) async {
    try {
      await step(ref.read(bookingRepositoryProvider));
    } finally {
      // Also after a failure: the customer may have changed it. A cancelled
      // booking also closes its request to the provider, and frees the time
      // for others.
      if (ref.mounted) {
        ref
          ..invalidateSelf()
          ..invalidate(ownBookingsProvider)
          ..invalidate(requestDetailsProvider)
          ..invalidate(availableRequestsProvider)
          ..invalidate(ownWalletProvider);
      }
    }
  }
}
