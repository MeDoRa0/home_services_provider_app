import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

/// Counts the changes in this app's notifications. The server sends one for
/// everything that others change and the provider should see, such as a new
/// request that suits them.
final notificationChangesProvider =
    NotifierProvider.autoDispose<ChangeCounter, int>(
      () => ChangeCounter(
        (ref) => ref
            .watch(notificationRepositoryProvider)
            .changes(NotificationAudience.provider),
      ),
    );

/// Counts the changes in the provider's own offers.
final ownOfferChangesProvider =
    NotifierProvider.autoDispose<ChangeCounter, int>(
      () => ChangeCounter(
        (ref) => ref.watch(offerRepositoryProvider).ownOfferChanges,
      ),
    );

/// Counts the changes in the provider's negotiations, also for a proposal.
final ownNegotiationChangesProvider =
    NotifierProvider.autoDispose<ChangeCounter, int>(
      () => ChangeCounter(
        (ref) =>
            ref.watch(negotiationRepositoryProvider).providerNegotiationChanges,
      ),
    );

/// Counts the changes in the provider's bookings.
final ownBookingChangesProvider =
    NotifierProvider.autoDispose<ChangeCounter, int>(
      () => ChangeCounter(
        (ref) => ref.watch(bookingRepositoryProvider).providerBookingChanges,
      ),
    );
