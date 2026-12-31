import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../account/own_account.dart';
import '../l10n/l10n.dart';
import '../widgets/async_view.dart';
import 'catalog_chips.dart';
import 'identity_photos.dart';
import 'service_catalog.dart';

/// The longest texts the database accepts.
const _maxNameLength = 80;
const _maxBioLength = 1000;

/// Registers a provider in three steps. It starts with what the account
/// already has: the name of a customer, or everything that was sent before a
/// rejection except the ID photos, which only the admin can read.
class RegistrationForm extends ConsumerWidget {
  const RegistrationForm({super.key, required this.account, this.onCancel});

  final OwnAccount account;

  /// Leaves the form from its first step. Null when there is nowhere to go.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(serviceCatalogProvider),
      onRetry: () => ref.invalidate(serviceCatalogProvider),
      builder: (catalog) =>
          _Steps(account: account, catalog: catalog, onCancel: onCancel),
    );
  }
}

enum _Step { details, services, identity }

class _Steps extends ConsumerStatefulWidget {
  const _Steps({
    required this.account,
    required this.catalog,
    required this.onCancel,
  });

  final OwnAccount account;
  final ServiceCatalog catalog;
  final VoidCallback? onCancel;

  @override
  ConsumerState<_Steps> createState() => _StepsState();
}

class _StepsState extends ConsumerState<_Steps> {
  late final _name = TextEditingController(
    text: widget.account.profile?.fullName,
  );
  late final _bio = TextEditingController(text: widget.account.provider?.bio);
  late Set<String> _categoryIds = _stillActive(
    widget.account.provider?.categoryIds,
    widget.catalog.categories,
  );
  late Set<String> _areaIds = _stillActive(
    widget.account.provider?.areaIds,
    widget.catalog.areas,
  );
  IdentityPhotos _photos = (front: null, back: null);
  _Step _step = _Step.details;
  bool _showErrors = false;
  bool _isSending = false;
  DataFailure? _failure;

  /// The database refuses a category or an area that was closed since.
  static Set<String> _stillActive(
    List<String>? ids,
    List<CatalogItem> active,
  ) => {
    for (final item in active)
      if (ids != null && ids.contains(item.id)) item.id,
  };

  static bool _isBlank(TextEditingController field) =>
      field.text.trim().isEmpty;

  bool get _isStepComplete => switch (_step) {
    _Step.details => !_isBlank(_name) && !_isBlank(_bio),
    _Step.services => _categoryIds.isNotEmpty && _areaIds.isNotEmpty,
    _Step.identity => _photos.front != null && _photos.back != null,
  };

  /// What stopped the last try, shown next to the button. The text fields of
  /// the first step show their own errors.
  String? _problem() {
    if (_failure case final failure?) {
      return failureMessage(SharedLocalizations.of(context), failure);
    }
    if (!_showErrors || _isStepComplete) return null;
    final l10n = context.l10n;
    return switch (_step) {
      _Step.details => null,
      _Step.services =>
        _categoryIds.isEmpty ? l10n.categoriesRequired : l10n.areasRequired,
      _Step.identity => l10n.identityRequired,
    };
  }

  /// An error goes away as soon as it is corrected.
  void _onTyped() {
    if (_showErrors) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _name.addListener(_onTyped);
    _bio.addListener(_onTyped);
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _goTo(_Step step) => setState(() {
    _step = step;
    _showErrors = false;
    _failure = null;
  });

  void _back() {
    if (_isSending) return;
    if (_step == _Step.details) {
      widget.onCancel?.call();
    } else {
      _goTo(_Step.values[_step.index - 1]);
    }
  }

  void _next() {
    if (!_isStepComplete) {
      setState(() {
        _showErrors = true;
        _failure = null;
      });
    } else if (_step == _Step.identity) {
      _send();
    } else {
      _goTo(_Step.values[_step.index + 1]);
    }
  }

  Future<void> _send() async {
    setState(() {
      _isSending = true;
      _failure = null;
    });
    DataFailure? failure;
    try {
      await ref
          .read(ownAccountProvider.notifier)
          .register(
            fullName: _name.text.trim(),
            bio: _bio.text.trim(),
            categoryIds: _categoryIds.toList(),
            areaIds: _areaIds.toList(),
            idFront: _photos.front!,
            idBack: _photos.back!,
          );
    } on DataFailure catch (error) {
      failure = error;
    }
    // After success, the waiting screen has replaced this one.
    if (!mounted) return;
    setState(() {
      _isSending = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canGoBack = _step != _Step.details || widget.onCancel != null;
    return PopScope(
      canPop: !canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: SingleChildScrollView(
        // Every step starts at its top.
        key: ValueKey(_step),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StepHeader(step: _step),
            const SizedBox(height: AppSpacing.xl),
            switch (_step) {
              _Step.details => _buildDetails(),
              _Step.services => _buildServices(),
              _Step.identity => IdentityPhotosField(
                photos: _photos,
                onChanged: _isSending
                    ? null
                    : (photos) => setState(() => _photos = photos),
              ),
            },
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
              label: _step == _Step.identity
                  ? l10n.registrationSend
                  : l10n.registrationNext,
              isLoading: _isSending,
              onPressed: _next,
            ),
            if (canGoBack) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.registrationBack,
                variant: AppButtonVariant.secondary,
                onPressed: _isSending ? null : _back,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetails() {
    final l10n = context.l10n;
    String? errorIfBlank(TextEditingController field, String message) =>
        _showErrors && _isBlank(field) ? message : null;
    return Column(
      children: [
        AppTextField(
          label: l10n.nameLabel,
          controller: _name,
          keyboardType: TextInputType.name,
          autofillHints: const [AutofillHints.name],
          inputFormatters: [LengthLimitingTextInputFormatter(_maxNameLength)],
          errorText: errorIfBlank(_name, l10n.nameRequired),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: l10n.bioLabel,
          hint: l10n.bioHint,
          controller: _bio,
          maxLines: 5,
          inputFormatters: [LengthLimitingTextInputFormatter(_maxBioLength)],
          errorText: errorIfBlank(_bio, l10n.bioRequired),
        ),
      ],
    );
  }

  Widget _buildServices() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogChips(
          label: l10n.categoriesLabel,
          items: widget.catalog.categories,
          selectedIds: _categoryIds,
          onChanged: (ids) => setState(() => _categoryIds = ids),
        ),
        const SizedBox(height: AppSpacing.xl),
        CatalogChips(
          label: l10n.areasLabel,
          items: widget.catalog.areas,
          selectedIds: _areaIds,
          onChanged: (ids) => setState(() => _areaIds = ids),
        ),
      ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.step});

  final _Step step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final number = step.index + 1;
    final total = _Step.values.length;
    final (title, hint) = switch (step) {
      _Step.details => (l10n.detailsTitle, l10n.detailsHint),
      _Step.services => (l10n.servicesTitle, l10n.servicesHint),
      _Step.identity => (l10n.identityTitle, l10n.identityHint),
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
