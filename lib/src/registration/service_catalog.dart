import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

typedef ServiceCatalog = ({
  List<ServiceCategory> categories,
  List<ServiceArea> areas,
});

/// What a provider can choose from.
final serviceCatalogProvider = FutureProvider.autoDispose<ServiceCatalog>((
  ref,
) async {
  final repository = ref.watch(catalogRepositoryProvider);
  final categories = repository.getCategories();
  final areas = repository.getAreas();
  // Fails with the first error itself, which has a message for the user.
  await Future.wait([categories, areas]);
  return (categories: await categories, areas: await areas);
  // The error view has its own retry button.
}, retry: (_, _) => null);

/// The [ids] that are still in [active]. The database refuses a category or an
/// area that was closed since the provider chose it.
Set<String> stillActive(List<String> ids, List<CatalogItem> active) => {
  for (final item in active)
    if (ids.contains(item.id)) item.id,
};
