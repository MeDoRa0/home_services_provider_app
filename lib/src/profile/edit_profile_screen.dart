import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../account/own_account.dart';
import '../l10n/l10n.dart';
import '../registration/bio_field.dart';
import '../registration/catalog_chips.dart';
import '../registration/service_catalog.dart';
import '../widgets/async_view.dart';

/// Changes the bio, the services, and the areas, without a new review.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(ownAccountProvider).value?.provider;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileEdit)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(serviceCatalogProvider),
          onRetry: () => ref.invalidate(serviceCatalogProvider),
          builder: (catalog) => provider == null
              ? const LoadingView()
              : _ProfileForm(provider: provider, catalog: catalog),
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.provider, required this.catalog});

  final ProviderProfile provider;
  final ServiceCatalog catalog;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final _bio = TextEditingController(text: widget.provider.bio);
  late Set<String> _categoryIds = stillActive(
    widget.provider.categoryIds,
    widget.catalog.categories,
  );
  late Set<String> _areaIds = stillActive(
    widget.provider.areaIds,
    widget.catalog.areas,
  );
  bool _showErrors = false;
  bool _isSaving = false;
  DataFailure? _failure;

  bool get _isBioMissing => _bio.text.trim().isEmpty;

  /// What stopped the last try, shown next to the button.
  String? _problem() {
    if (_failure case final failure?) {
      return failureMessage(SharedLocalizations.of(context), failure);
    }
    if (!_showErrors) return null;
    final l10n = context.l10n;
    if (_isBioMissing) return l10n.bioRequired;
    if (_categoryIds.isEmpty) return l10n.categoriesRequired;
    if (_areaIds.isEmpty) return l10n.areasRequired;
    return null;
  }

  /// An error goes away as soon as it is corrected.
  void _onTyped() {
    if (_showErrors) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _bio.addListener(_onTyped);
  }

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final isComplete =
        !_isBioMissing && _categoryIds.isNotEmpty && _areaIds.isNotEmpty;
    setState(() {
      _showErrors = !isComplete;
      _isSaving = isComplete;
      _failure = null;
    });
    if (!isComplete) return;

    DataFailure? failure;
    try {
      await ref
          .read(ownAccountProvider.notifier)
          .updateProfile(
            bio: _bio.text.trim(),
            categoryIds: _categoryIds.toList(),
            areaIds: _areaIds.toList(),
          );
    } on DataFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _failure = failure;
    });
    if (failure != null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.profileSaved)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BioField(
            controller: _bio,
            // The message is next to the button.
            showError: false,
            enabled: !_isSaving,
          ),
          const SizedBox(height: AppSpacing.xl),
          CatalogChips(
            label: l10n.categoriesLabel,
            items: widget.catalog.categories,
            selectedIds: _categoryIds,
            onChanged: _isSaving
                ? null
                : (ids) => setState(() => _categoryIds = ids),
          ),
          const SizedBox(height: AppSpacing.xl),
          CatalogChips(
            label: l10n.areasLabel,
            items: widget.catalog.areas,
            selectedIds: _areaIds,
            onChanged: _isSaving
                ? null
                : (ids) => setState(() => _areaIds = ids),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.servicesHint),
          const SizedBox(height: AppSpacing.xl),
          if (_problem() case final problem?) ...[
            Text(
              problem,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(
            label: l10n.profileSave,
            isLoading: _isSaving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
