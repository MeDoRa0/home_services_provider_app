import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';

/// A review and the provider's reply. It does not say who wrote it.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review, this.onReply});

  final Review review;

  /// Null when the provider cannot reply, or already did.
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final Review(:ratings, :comment, :reply, :createdAt) = review;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            children: [
              StarRating(value: ratings.overall.toDouble()),
              Text(
                formatCairoDate(createdAt, Localizations.localeOf(context)),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.md,
            children: [
              for (final (label, stars) in [
                (l10n.reviewQuality, ratings.quality),
                (l10n.reviewPunctuality, ratings.punctuality),
                (l10n.reviewProfessionalism, ratings.professionalism),
              ])
                Text(
                  l10n.reviewStars(label, stars),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          if (comment != null)
            Text(comment, textDirection: directionOf(comment)),
          if (reply != null) _Reply(text: reply),
          if (onReply != null)
            TextButton.icon(
              onPressed: onReply,
              icon: const Icon(Icons.reply),
              label: Text(l10n.replyWrite),
            ),
        ],
      ),
    );
  }
}

class _Reply extends StatelessWidget {
  const _Reply({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.reviewReply, style: theme.textTheme.labelLarge),
          Text(text, textDirection: directionOf(text)),
        ],
      ),
    );
  }
}
