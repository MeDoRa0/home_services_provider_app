import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../data/server_changes.dart';

/// The provider's debt, and whether it stops new offers.
final ownWalletProvider = FutureProvider.autoDispose<Wallet>((ref) {
  ref.watch(notificationChangesProvider);
  return ref.watch(walletRepositoryProvider).getWallet();
}, retry: (_, _) => null);
