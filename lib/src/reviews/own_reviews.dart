import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../account/own_account.dart';

/// The reviews of the signed-in provider, newest first.
final ownReviewsProvider = FutureProvider.autoDispose<List<Review>>((
  ref,
) async {
  final account = await ref.watch(ownAccountProvider.future);
  // Only a verified provider can open the screens that show reviews.
  return ref
      .watch(reviewRepositoryProvider)
      .getForProvider(account.provider!.id);
}, retry: (_, _) => null);
