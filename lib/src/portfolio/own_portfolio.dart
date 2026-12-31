import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

/// The images, oldest first, and how many are allowed.
typedef Portfolio = ({List<PortfolioImage> images, int limit});

final ownPortfolioProvider =
    AsyncNotifierProvider.autoDispose<OwnPortfolioController, Portfolio>(
      OwnPortfolioController.new,
      // The error view has its own retry button.
      retry: (_, _) => null,
    );

class OwnPortfolioController extends AsyncNotifier<Portfolio> {
  @override
  Future<Portfolio> build() async {
    final repository = ref.watch(providerAccountRepositoryProvider);
    final images = repository.getPortfolio();
    final limit = repository.getPortfolioLimit();
    // Fails with the first error itself, which has a message for the user.
    await Future.wait([images, limit]);
    return (images: await images, limit: await limit);
  }

  /// Throws `DataFailure` when the image is not added.
  Future<void> add(Uint8List bytes) =>
      _change((repository) => repository.addPortfolioImage(bytes));

  /// Throws `DataFailure` when the image is not deleted.
  Future<void> delete(PortfolioImage image) =>
      _change((repository) => repository.deletePortfolioImage(image));

  Future<void> _change(
    Future<void> Function(ProviderAccountRepository repository) change,
  ) async {
    try {
      await change(ref.read(providerAccountRepositoryProvider));
    } finally {
      // Also after a failure: the list may be old, or only the answer lost.
      if (ref.mounted) ref.invalidateSelf();
    }
  }
}
