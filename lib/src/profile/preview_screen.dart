import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../account/own_account.dart';
import '../l10n/l10n.dart';
import '../reviews/own_reviews.dart';
import '../reviews/review_card.dart';
import '../widgets/async_view.dart';

final _publicProfileProvider = FutureProvider.autoDispose<ProviderDetails>((
  ref,
) async {
  final account = await ref.watch(ownAccountProvider.future);
  // Only a verified provider can open this screen.
  return ref
      .watch(providerDirectoryRepositoryProvider)
      .getProvider(account.provider!.id);
}, retry: (_, _) => null);

/// The provider's own public page, with the same content as in the customer
/// app.
class PreviewScreen extends ConsumerWidget {
  const PreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.previewTitle)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(_publicProfileProvider),
          onRetry: () => ref.invalidate(_publicProfileProvider),
          builder: (details) => _PreviewBody(details: details),
        ),
      ),
    );
  }
}

class _PreviewBody extends ConsumerWidget {
  const _PreviewBody({required this.details});

  final ProviderDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final locale = Localizations.localeOf(context);
    final directory = ref.watch(providerDirectoryRepositoryProvider);
    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      children: [
        Text(
          l10n.previewHint,
          style: textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(details.fullName, style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _Reputation(provider: details),
        ),
        section(
          l10n.providerAbout,
          Text(details.bio, textDirection: directionOf(details.bio)),
        ),
        section(
          l10n.categoriesLabel,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final item in sortedByName(details.categories, locale))
                StatusBadge(
                  label: item.nameIn(locale),
                  tone: StatusTone.neutral,
                ),
            ],
          ),
        ),
        section(
          l10n.areasLabel,
          Text(
            sortedByName(
              details.areas,
              locale,
            ).map((area) => area.nameIn(locale)).join(l10n.listSeparator),
          ),
        ),
        section(
          l10n.portfolioTitle,
          details.portfolio.isEmpty
              ? Text(l10n.portfolioEmpty)
              : PhotoGrid(
                  urls: [
                    for (final image in details.portfolio)
                      directory.imageUrl(image),
                  ],
                ),
        ),
        section(l10n.reviewsTitle, const _Reviews()),
      ],
    );
  }
}

/// The rating and the number of completed requests, or a badge for a provider
/// who has neither yet.
class _Reputation extends StatelessWidget {
  const _Reputation({required this.provider});

  final ProviderSummary provider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (provider.isNew) {
      return StatusBadge(label: l10n.providerNew, tone: StatusTone.warning);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            if (provider.rating case final rating?) ...[
              StarRating(value: rating),
              // The stars already say it to a screen reader.
              ExcludeSemantics(child: Text(rating.toStringAsFixed(1))),
            ],
            Text(l10n.providerReviews(provider.reviewsCount)),
          ],
        ),
        Text(l10n.providerCompleted(provider.completedCount)),
      ],
    );
  }
}

class _Reviews extends ConsumerWidget {
  const _Reviews();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(ownReviewsProvider),
      onRetry: () => ref.invalidate(ownReviewsProvider),
      builder: (reviews) => reviews.isEmpty
          ? Text(context.l10n.providerReviews(0))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (final review in reviews) ReviewCard(review: review),
              ],
            ),
    );
  }
}
