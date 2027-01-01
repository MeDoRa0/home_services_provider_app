import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../account/view_models/own_account.dart';

/// The provider's public page, and the addresses of the photos in it.
typedef PublicProfile = ({ProviderDetails details, List<String> photoUrls});

final publicProfileProvider = FutureProvider.autoDispose<PublicProfile>((
  ref,
) async {
  final directory = ref.watch(providerDirectoryRepositoryProvider);
  final account = await ref.watch(ownAccountProvider.future);
  // Only a verified provider can open this screen.
  final details = await directory.getProvider(account.provider!.id);
  return (
    details: details,
    photoUrls: [
      for (final image in details.portfolio) directory.imageUrl(image),
    ],
  );
}, retry: (_, _) => null);
