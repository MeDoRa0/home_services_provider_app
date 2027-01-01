import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Chooses any number of categories or areas.
class CatalogChips extends StatelessWidget {
  const CatalogChips({
    super.key,
    required this.label,
    required this.items,
    required this.selectedIds,
    required this.onChanged,
  });

  final String label;
  final List<CatalogItem> items;
  final Set<String> selectedIds;

  /// Null disables the chips.
  final ValueChanged<Set<String>>? onChanged;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final onChanged = this.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final item in sortedByName(items, locale))
              FilterChip(
                label: Text(item.nameIn(locale)),
                selected: selectedIds.contains(item.id),
                onSelected: onChanged == null
                    ? null
                    : (isSelected) => onChanged(
                        isSelected
                            ? {...selectedIds, item.id}
                            : selectedIds.difference({item.id}),
                      ),
              ),
          ],
        ),
      ],
    );
  }
}
