import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../view_models/registration_controller.dart';
import '../view_models/service_catalog.dart';
import 'bio_field.dart';
import 'catalog_chips.dart';
import 'identity_photos.dart';

/// The longest name the database accepts.
const _maxNameLength = 80;

/// Registers a provider in three steps. It starts with what the account
/// already has: the name of a customer, or everything that was sent before a
/// rejection except the ID photos, which only the admin can read.
class RegistrationForm extends ConsumerWidget {
  const RegistrationForm({super.key, this.onCancel});

  /// Leaves the form from its first step. Null when there is nowhere to go.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(serviceCatalogProvider),
      onRetry: () => ref.invalidate(serviceCatalogProvider),
      builder: (catalog) => _Steps(catalog: catalog, onCancel: onCancel),
    );
  }
}

class _Steps extends ConsumerStatefulWidget {
  const _Steps({required this.catalog, required this.onCancel});

  final ServiceCatalog catalog;
  final VoidCallback? onCancel;

  @override
  ConsumerState<_Steps> createState() => _StepsState();
}

class _StepsState extends ConsumerState<_Steps> {
  late final _name = TextEditingController(
    text: ref.read(registrationProvider).name,
  );
  late final _bio = TextEditingController(
    text: ref.read(registrationProvider).bio,
  );

  RegistrationController get _controller =>
      ref.read(registrationProvider.notifier);

  /// What stopped the last try, shown next to the button. The text fields of
  /// the first step show their own errors.
  String? _problemText(RegistrationState form) {
    if (form.failure case final failure?) {
      return failureMessage(SharedLocalizations.of(context), failure);
    }
    if (!form.showErrors) return null;
    final l10n = context.l10n;
    return switch (form.problem) {
      RegistrationProblem.categories => l10n.categoriesRequired,
      RegistrationProblem.areas => l10n.areasRequired,
      RegistrationProblem.identity => l10n.identityRequired,
      RegistrationProblem.details || null => null,
    };
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _back() {
    final RegistrationState(:step, :isSending) = ref.read(registrationProvider);
    if (isSending) return;
    if (step == RegistrationStep.details) {
      widget.onCancel?.call();
    } else {
      _controller.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final form = ref.watch(registrationProvider);
    final RegistrationState(:step, :isSending) = form;
    final canGoBack =
        step != RegistrationStep.details || widget.onCancel != null;
    return PopScope(
      canPop: !canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: SingleChildScrollView(
        // Every step starts at its top.
        key: ValueKey(step),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StepHeader(step: step),
            const SizedBox(height: AppSpacing.xl),
            switch (step) {
              RegistrationStep.details => _buildDetails(form),
              RegistrationStep.services => _buildServices(form),
              RegistrationStep.identity => IdentityPhotosField(
                photos: form.photos,
                onChanged: isSending ? null : _controller.setPhotos,
              ),
            },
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
              label: step == RegistrationStep.identity
                  ? l10n.registrationSend
                  : l10n.registrationNext,
              isLoading: isSending,
              onPressed: _controller.next,
            ),
            if (canGoBack) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.registrationBack,
                variant: AppButtonVariant.secondary,
                onPressed: isSending ? null : _back,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(RegistrationState form) {
    final l10n = context.l10n;
    return Column(
      children: [
        AppTextField(
          label: l10n.nameLabel,
          controller: _name,
          keyboardType: TextInputType.name,
          autofillHints: const [AutofillHints.name],
          inputFormatters: [LengthLimitingTextInputFormatter(_maxNameLength)],
          onChanged: _controller.setName,
          errorText: form.showErrors && form.isNameMissing
              ? l10n.nameRequired
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        BioField(
          controller: _bio,
          onChanged: _controller.setBio,
          showError: form.showErrors && form.isBioMissing,
        ),
      ],
    );
  }

  Widget _buildServices(RegistrationState form) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogChips(
          label: l10n.categoriesLabel,
          items: widget.catalog.categories,
          selectedIds: form.categoryIds,
          onChanged: _controller.setCategories,
        ),
        const SizedBox(height: AppSpacing.xl),
        CatalogChips(
          label: l10n.areasLabel,
          items: widget.catalog.areas,
          selectedIds: form.areaIds,
          onChanged: _controller.setAreas,
        ),
      ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.step});

  final RegistrationStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final number = step.index + 1;
    final total = RegistrationStep.values.length;
    final (title, hint) = switch (step) {
      RegistrationStep.details => (l10n.detailsTitle, l10n.detailsHint),
      RegistrationStep.services => (l10n.servicesTitle, l10n.servicesHint),
      RegistrationStep.identity => (l10n.identityTitle, l10n.identityHint),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.registrationStep(number, total),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // The text above says the same to a screen reader.
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: number / total,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(hint),
      ],
    );
  }
}
