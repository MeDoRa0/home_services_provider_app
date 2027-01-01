import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../account/view_models/own_account.dart';
import '../../registration/view_models/service_catalog.dart';
import '../../registration/views/bio_field.dart';
import '../../registration/views/catalog_chips.dart';
import '../view_models/profile_form_controller.dart';

/// Changes the bio, the services, and the areas, without a new review.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoaded = ref.watch(ownAccountProvider).value?.provider != null;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileEdit)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(serviceCatalogProvider),
          onRetry: () => ref.invalidate(serviceCatalogProvider),
          builder: (catalog) =>
              isLoaded ? _ProfileForm(catalog: catalog) : const LoadingView(),
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.catalog});

  final ServiceCatalog catalog;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final _bio = TextEditingController(
    text: ref.read(profileFormProvider).bio,
  );

  ProfileFormController get _controller =>
      ref.read(profileFormProvider.notifier);

  /// What stopped the last try, shown next to the button.
  String? _problemText(ProfileFormState form) {
    if (form.failure case final failure?) {
      return failureMessage(SharedLocalizations.of(context), failure);
    }
    if (!form.showErrors) return null;
    final l10n = context.l10n;
    return switch (form.problem) {
      ProfileProblem.bio => l10n.bioRequired,
      ProfileProblem.categories => l10n.categoriesRequired,
      ProfileProblem.areas => l10n.areasRequired,
      null => null,
    };
  }

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final isSaved = await _controller.save();
    if (!isSaved || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.profileSaved)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final form = ref.watch(profileFormProvider);
    final isSaving = form.isSaving;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BioField(
            controller: _bio,
            onChanged: _controller.setBio,
            // The message is next to the button.
            showError: false,
            enabled: !isSaving,
          ),
          const SizedBox(height: AppSpacing.xl),
          CatalogChips(
            label: l10n.categoriesLabel,
            items: widget.catalog.categories,
            selectedIds: form.categoryIds,
            onChanged: isSaving ? null : _controller.setCategories,
          ),
          const SizedBox(height: AppSpacing.xl),
          CatalogChips(
            label: l10n.areasLabel,
            items: widget.catalog.areas,
            selectedIds: form.areaIds,
            onChanged: isSaving ? null : _controller.setAreas,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.servicesHint),
          const SizedBox(height: AppSpacing.xl),
          if (_problemText(form) case final problem?) ...[
            Text(
              problem,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(
            label: l10n.profileSave,
            isLoading: isSaving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
