import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../l10n/l10n.dart';
import '../router/app_router.dart';
import '../wallet/own_wallet.dart';
import '../widgets/async_view.dart';
import 'own_offers.dart';

/// The provider's offer on an open request, or the way to send one.
class OfferSection extends ConsumerWidget {
  const OfferSection({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(ownOffersProvider),
      onRetry: () => ref.invalidate(ownOffersProvider),
      builder: (offers) {
        final offer = offers
            .where(
              (offer) =>
                  offer.requestId == requestId &&
                  offer.status == OfferStatus.active,
            )
            .firstOrNull;
        return offer == null
            ? _NewOffer(requestId: requestId)
            : _SentOffer(offer: offer);
      },
    );
  }
}

class _SentOffer extends StatelessWidget {
  const _SentOffer({required this.offer});

  final OwnOffer offer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.offerMine,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          TermsSummary(
            terms: offer.terms,
            cancellationFeePiasters: offer.cancellationFeePiasters,
          ),
        ],
      ),
    );
  }
}

class _NewOffer extends ConsumerWidget {
  const _NewOffer({required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(ownWalletProvider),
      onRetry: () => ref.invalidate(ownWalletProvider),
      builder: (wallet) => wallet.isBlocked
          ? _BlockedByDebt(wallet: wallet)
          : AppButton(
              label: context.l10n.offerSend,
              icon: Icons.local_offer_outlined,
              onPressed: () => context.push(AppRoutes.sendOffer(requestId)),
            ),
    );
  }
}

class _BlockedByDebt extends StatelessWidget {
  const _BlockedByDebt({required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.offerBlockedTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            l10n.offerBlockedReason(
              formatPiasters(wallet.debtPiasters, locale),
              formatPiasters(wallet.limitPiasters, locale),
            ),
          ),
          AppButton(
            label: l10n.offerBlockedWallet,
            icon: Icons.account_balance_wallet_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.go(AppRoutes.wallet),
          ),
        ],
      ),
    );
  }
}
