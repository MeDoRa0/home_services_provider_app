import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../../../data/repositories/server_changes.dart';
import '../../account/view_models/own_account.dart';

/// The reviews of the signed-in provider, newest first.
final ownReviewsProvider =
    AsyncNotifierProvider.autoDispose<OwnReviewsController, List<Review>>(
      OwnReviewsController.new,
      // The error view has its own retry button.
      retry: (_, _) => null,
    );

class OwnReviewsController extends AsyncNotifier<List<Review>> {
  @override
  Future<List<Review>> build() async {
    ref.watch(notificationChangesProvider);
    final account = await ref.watch(ownAccountProvider.future);
    // Only a verified provider can open the screens that show reviews.
    return ref
        .watch(reviewRepositoryProvider)
        .getForProvider(account.provider!.id);
  }

  /// Publishes the only reply to a review. Throws `DataFailure` when it does
  /// not.
  Future<void> reply(String reviewId, String body) async {
    try {
      await ref.read(reviewRepositoryProvider).reply(reviewId, body);
    } finally {
      // Also after a failure: only the answer may have been lost.
      if (ref.mounted) ref.invalidateSelf();
    }
  }
}
