import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../../../data/repositories/server_changes.dart';
import '../../account/view_models/own_account.dart';

/// The open requests that suit the provider, newest first. The old list stays
/// while it is read again.
final availableRequestsProvider =
    FutureProvider.autoDispose<List<AvailableRequest>>((ref) {
      ref
        ..watch(notificationChangesProvider)
        ..watch(ownOfferChangesProvider)
        // A booking takes time that other requests need.
        ..watch(ownBookingChangesProvider)
        // The services and the areas in the profile decide what suits them.
        ..watch(
          ownAccountProvider.select((account) => account.value?.provider),
        );
      return ref.watch(requestRepositoryProvider).getAvailableRequests();
    }, retry: (_, _) => null);

/// Fails with `NOT_FOUND` once the request is no longer open to the provider.
final requestDetailsProvider = FutureProvider.autoDispose
    .family<RequestDetails, String>((ref, id) {
      ref
        ..watch(notificationChangesProvider)
        // The end of a booking closes its request, without a notification.
        ..watch(ownBookingChangesProvider);
      return ref.watch(requestRepositoryProvider).getRequest(id);
    }, retry: (_, _) => null);

/// Links to the photos of a request. The photos never change, so the links are
/// not made again each time the request is read.
final requestPhotosProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, id) async {
      final repository = ref.watch(requestRepositoryProvider);
      final details = await ref.read(requestDetailsProvider(id).future);
      return repository.getMediaUrls(details.mediaPaths);
    }, retry: (_, _) => null);
