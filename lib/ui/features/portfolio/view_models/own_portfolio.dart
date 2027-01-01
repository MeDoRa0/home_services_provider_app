import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

typedef PortfolioPhoto = ({PortfolioImage image, String url});

/// The photos, oldest first, and how many are allowed.
typedef Portfolio = ({List<PortfolioPhoto> photos, int limit});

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
    final directory = ref.watch(providerDirectoryRepositoryProvider);
    final images = repository.getPortfolio();
    final limit = repository.getPortfolioLimit();
    // Fails with the first error itself, which has a message for the user.
    await Future.wait([images, limit]);
    return (
      photos: [
        for (final image in await images)
          (image: image, url: directory.imageUrl(image)),
      ],
      limit: await limit,
    );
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
