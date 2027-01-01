import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

/// [profile] is null until the user saves a name in either app. [provider] is
/// null until the user registers as a provider.
typedef OwnAccount = ({Profile? profile, ProviderProfile? provider});

/// The signed-in user's account. Disposed at sign-out, so the next account
/// never sees it.
final ownAccountProvider =
    AsyncNotifierProvider.autoDispose<OwnAccountController, OwnAccount>(
      OwnAccountController.new,
      // The error view has its own retry button.
      retry: (_, _) => null,
    );

class OwnAccountController extends AsyncNotifier<OwnAccount> {
  @override
  Future<OwnAccount> build() async {
    final profile = ref.watch(profileRepositoryProvider).getOwnProfile();
    final provider = ref
        .watch(providerAccountRepositoryProvider)
        .getOwnProfile();
    // Fails with the first error itself, which has a message for the user.
    await Future.wait([profile, provider]);
    return (profile: await profile, provider: await provider);
  }

  /// Sends the registration for review, and reads the new status. Throws
  /// `DataFailure` when either fails. It is safe to call again then.
  Future<void> register({
    required String fullName,
    required String bio,
    required List<String> categoryIds,
    required List<String> areaIds,
    required Uint8List idFront,
    required Uint8List idBack,
  }) async {
    try {
      await ref
          .read(providerAccountRepositoryProvider)
          .submit(
            fullName: fullName,
            bio: bio,
            categoryIds: categoryIds,
            areaIds: areaIds,
            idFront: idFront,
            idBack: idBack,
          );
    } on DataFailure catch (failure) {
      // An earlier try arrived although its answer was lost, so only the
      // status is out of date.
      if (failure.code != 'INVALID_TRANSITION') rethrow;
    }
    await _reload();
  }

  /// Changes the profile of a verified provider. Throws like [register].
  Future<void> updateProfile({
    required String bio,
    required List<String> categoryIds,
    required List<String> areaIds,
  }) async {
    await ref
        .read(providerAccountRepositoryProvider)
        .update(bio: bio, categoryIds: categoryIds, areaIds: areaIds);
    await _reload();
  }

  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();

  Future<void> _reload() async {
    if (!ref.mounted) return;
    ref.invalidateSelf();
    await future;
  }
}
