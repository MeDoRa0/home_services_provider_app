import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../l10n/l10n.dart';
import '../photos/pick_photo.dart';

/// The two sides of the ID card. Null until chosen.
typedef IdentityPhotos = ({Uint8List? front, Uint8List? back});

class IdentityPhotosField extends ConsumerStatefulWidget {
  const IdentityPhotosField({
    super.key,
    required this.photos,
    required this.onChanged,
  });

  final IdentityPhotos photos;

  /// Null disables the buttons.
  final ValueChanged<IdentityPhotos>? onChanged;

  @override
  ConsumerState<IdentityPhotosField> createState() =>
      _IdentityPhotosFieldState();
}

class _IdentityPhotosFieldState extends ConsumerState<IdentityPhotosField> {
  bool _isPicking = false;

  /// Changes the photos to what [pick] returns, unless that is null.
  Future<void> _change(Future<IdentityPhotos?> Function() pick) async {
    setState(() => _isPicking = true);
    final photos = await pick();
    if (!mounted) return;
    setState(() => _isPicking = false);
    if (photos != null) widget.onChanged?.call(photos);
  }

  Future<IdentityPhotos?> _pickFront() async {
    final photo = await pickPhoto(context, ref);
    return photo == null ? null : (front: photo, back: widget.photos.back);
  }

  Future<IdentityPhotos?> _pickBack() async {
    final photo = await pickPhoto(context, ref);
    return photo == null ? null : (front: widget.photos.front, back: photo);
  }

  Future<IdentityPhotos?> _loadSample() async => (
    front: Uint8List.sublistView(
      await rootBundle.load('assets/sample_id/front.jpg'),
    ),
    back: Uint8List.sublistView(
      await rootBundle.load('assets/sample_id/back.jpg'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (:front, :back) = widget.photos;
    final isEnabled = widget.onChanged != null && !_isPicking;
    VoidCallback? change(Future<IdentityPhotos?> Function() pick) =>
        isEnabled ? () => _change(pick) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _DemoWarning(),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.identityUseSample,
          icon: Icons.badge_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: change(_loadSample),
        ),
        const SizedBox(height: AppSpacing.lg),
        _CardSide(
          title: l10n.identityFront,
          photo: front,
          buttonLabel: front == null
              ? l10n.identityAddFront
              : l10n.identityChangeFront,
          onPressed: change(_pickFront),
        ),
        const SizedBox(height: AppSpacing.md),
        _CardSide(
          title: l10n.identityBack,
          photo: back,
          buttonLabel: back == null
              ? l10n.identityAddBack
              : l10n.identityChangeBack,
          onPressed: change(_pickBack),
        ),
      ],
    );
  }
}

class _DemoWarning extends StatelessWidget {
  const _DemoWarning();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: colors.onSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              context.l10n.identityWarning,
              style: TextStyle(
                color: colors.onSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardSide extends StatelessWidget {
  const _CardSide({
    required this.title,
    required this.photo,
    required this.buttonLabel,
    required this.onPressed,
  });

  /// The shape of an ID card.
  static const _aspectRatio = 1.586;

  final String title;
  final Uint8List? photo;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (photo case final photo?) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: _aspectRatio,
                child: Image.memory(
                  photo,
                  fit: BoxFit.cover,
                  semanticLabel: title,
                  errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: buttonLabel,
            icon: Icons.add_a_photo_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
