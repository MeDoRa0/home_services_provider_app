import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../view_models/own_reviews.dart';
import 'reply_sheet.dart';
import 'review_card.dart';

/// What customers wrote about the provider, who can reply once to each.
class ReviewsScreen extends ConsumerWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewsTitle)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(ownReviewsProvider),
          onRetry: () => ref.invalidate(ownReviewsProvider),
          builder: (reviews) => RefreshableList(
            onRefresh: () => ref.refresh(ownReviewsProvider.future),
            empty: EmptyView(
              icon: Icons.star_outline,
              title: l10n.providerReviews(0),
              message: l10n.reviewsEmptyHint,
            ),
            children: [
              for (final review in reviews)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.md,
                  ),
                  child: ReviewCard(
                    review: review,
                    onReply: review.reply == null
                        ? () => showReplySheet(context, review.id)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
