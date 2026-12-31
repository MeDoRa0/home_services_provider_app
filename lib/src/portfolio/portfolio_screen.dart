import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../l10n/l10n.dart';
import '../photos/pick_photo.dart';
import '../widgets/async_view.dart';
import 'own_portfolio.dart';

/// The photos of work that customers see. They can be added and deleted.
class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.portfolioTitle)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(ownPortfolioProvider),
          onRetry: () => ref.invalidate(ownPortfolioProvider),
          builder: (portfolio) => _PortfolioBody(portfolio: portfolio),
        ),
      ),
    );
  }
}

class _PortfolioBody extends ConsumerStatefulWidget {
  const _PortfolioBody({required this.portfolio});

  final Portfolio portfolio;

  @override
  ConsumerState<_PortfolioBody> createState() => _PortfolioBodyState();
}

class _PortfolioBodyState extends ConsumerState<_PortfolioBody> {
  /// True from the first tap until the change is done or cancelled.
  bool _isBusy = false;
  bool _isUploading = false;

  Future<void> _add() async {
    setState(() => _isBusy = true);
    final photo = await pickPhoto(context, ref);
    if (!mounted) return;
    if (photo != null) {
      setState(() => _isUploading = true);
      await runOrShowFailure(
        context,
        () => ref.read(ownPortfolioProvider.notifier).add(photo),
      );
    }
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _isUploading = false;
    });
  }

  Future<void> _delete(PortfolioImage image) async {
    if (!await _confirmDelete() || !mounted) return;
    setState(() => _isBusy = true);
    await runOrShowFailure(
      context,
      () => ref.read(ownPortfolioProvider.notifier).delete(image),
    );
    if (mounted) setState(() => _isBusy = false);
  }

  Future<bool> _confirmDelete() async {
    final l10n = context.l10n;
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.portfolioDeleteQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.portfolioDeleteConfirm),
          ),
        ],
      ),
    );
    return isConfirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (:images, :limit) = widget.portfolio;
    final isFull = images.length >= limit;
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.portfolioCount(images.length, limit),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          if (images.isEmpty)
            EmptyView(
              icon: Icons.photo_library_outlined,
              title: l10n.portfolioEmpty,
              message: l10n.portfolioEmptyHint,
            )
          else
            _ImageGrid(images: images, onDelete: _isBusy ? null : _delete),
          const SizedBox(height: AppSpacing.xl),
          if (isFull) ...[
            Text(l10n.portfolioFull, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(
            label: l10n.portfolioAdd,
            icon: Icons.add_a_photo_outlined,
            isLoading: _isUploading,
            onPressed: isFull || _isBusy ? null : _add,
          ),
        ],
      ),
    );
  }
}

class _ImageGrid extends ConsumerWidget {
  const _ImageGrid({required this.images, required this.onDelete});

  static const _columns = 2;
  static const _gap = AppSpacing.md;

  final List<PortfolioImage> images;

  /// Null disables the buttons.
  final ValueChanged<PortfolioImage>? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directory = ref.watch(providerDirectoryRepositoryProvider);
    final onDelete = this.onDelete;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = ((constraints.maxWidth - _gap * (_columns - 1)) / _columns)
            .floorToDouble();
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final image in images)
              Stack(
                key: ValueKey(image.id),
                children: [
                  PhotoTile(url: directory.imageUrl(image), size: size),
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: IconButton.filledTonal(
                      onPressed: onDelete == null
                          ? null
                          : () => onDelete(image),
                      icon: const Icon(Icons.delete_outline),
                      tooltip: context.l10n.portfolioDelete,
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
