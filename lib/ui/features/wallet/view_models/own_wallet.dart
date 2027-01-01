import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../../../data/repositories/server_changes.dart';

/// The provider's debt, and whether it stops new offers.
final ownWalletProvider =
    AsyncNotifierProvider.autoDispose<OwnWalletController, Wallet>(
      OwnWalletController.new,
      // The error view has its own retry button.
      retry: (_, _) => null,
    );

/// Every change of the debt, newest first.
final walletEntriesProvider = FutureProvider.autoDispose<List<WalletEntry>>((
  ref,
) {
  _watchDebtChanges(ref);
  return ref.watch(walletRepositoryProvider).getEntries();
}, retry: (_, _) => null);

/// A completed booking adds its commission to the debt. The notifications tell
/// about the limit.
void _watchDebtChanges(Ref ref) => ref
  ..watch(ownBookingChangesProvider)
  ..watch(notificationChangesProvider);

class OwnWalletController extends AsyncNotifier<Wallet> {
  @override
  Future<Wallet> build() {
    _watchDebtChanges(ref);
    return ref.watch(walletRepositoryProvider).getWallet();
  }

  /// Clears the debt without a payment. Throws `DataFailure` when it does not.
  Future<void> settleDemo() async {
    try {
      await ref.read(walletRepositoryProvider).settleDebtDemo();
    } finally {
      // Also after a failure: only the answer may have been lost.
      if (ref.mounted) {
        ref
          ..invalidateSelf()
          ..invalidate(walletEntriesProvider);
      }
    }
  }
}
