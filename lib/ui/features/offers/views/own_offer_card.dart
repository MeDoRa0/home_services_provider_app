import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../view_models/own_offers.dart';

/// An offer of the provider with its status, and what can be done about it.
class OwnOfferCard extends StatelessWidget {
  const OwnOfferCard({
    super.key,
    required this.sent,
    required this.title,
    this.areaName,
    this.onTap,
  });

  final SentOffer sent;
  final String title;

  /// Null where the area is already on the screen, or while its name loads.
  final String? areaName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (:offer, :negotiation) = sent;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              _StatusBadge(sent: sent),
            ],
          ),
          if (areaName case final areaName?) Text(areaName),
          const SizedBox(height: AppSpacing.sm),
          TermsSummary(
            terms: negotiation?.latest.terms ?? offer.terms,
            cancellationFeePiasters: offer.cancellationFeePiasters,
          ),
          if (negotiation != null)
            _NegotiationLink(negotiation: negotiation)
          else if (offer.status == OfferStatus.active)
            _WithdrawButton(offerId: offer.id),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.sent});

  final SentOffer sent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone) = switch (sent) {
      (:final negotiation?, offer: _) =>
        negotiation.status == NegotiationStatus.agreed
            ? (l10n.offerStatusAgreed, StatusTone.success)
            : (l10n.offerStatusNegotiating, StatusTone.warning),
      (:final offer, negotiation: _) => switch (offer.status) {
        OfferStatus.active => (l10n.offerStatusActive, StatusTone.info),
        OfferStatus.accepted => (l10n.offerStatusAccepted, StatusTone.success),
        OfferStatus.withdrawn => (
          l10n.offerStatusWithdrawn,
          StatusTone.neutral,
        ),
        OfferStatus.closed => (l10n.offerStatusClosed, StatusTone.neutral),
      },
    };
    return StatusBadge(label: label, tone: tone);
  }
}

class _NegotiationLink extends StatelessWidget {
  const _NegotiationLink({required this.negotiation});

  final Negotiation negotiation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isMyTurn =
        negotiation.status == NegotiationStatus.active &&
        !negotiation.latest.isMine;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.md),
      child: AppButton(
        label: isMyTurn ? l10n.negotiationAnswer : l10n.negotiationOpen,
        icon: Icons.handshake_outlined,
        variant: isMyTurn
            ? AppButtonVariant.primary
            : AppButtonVariant.secondary,
        onPressed: () => context.push(AppRoutes.negotiation(negotiation.id)),
      ),
    );
  }
}

class _WithdrawButton extends ConsumerStatefulWidget {
  const _WithdrawButton({required this.offerId});

  final String offerId;

  @override
  ConsumerState<_WithdrawButton> createState() => _WithdrawButtonState();
}

class _WithdrawButtonState extends ConsumerState<_WithdrawButton> {
  bool _isSending = false;

  Future<void> _withdraw() async {
    final l10n = context.l10n;
    final isSure = await confirmInDialog(
      context,
      title: l10n.offerWithdrawQuestion,
      message: l10n.offerWithdrawHint,
      confirmLabel: l10n.offerWithdraw,
    );
    if (!isSure || !mounted) return;
    setState(() => _isSending = true);
    await runOrShowFailure(
      context,
      () => ref.read(ownOffersProvider.notifier).withdraw(widget.offerId),
    );
    if (mounted) setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: AppSpacing.md),
    child: AppButton(
      label: context.l10n.offerWithdraw,
      icon: Icons.undo,
      variant: AppButtonVariant.secondary,
      isLoading: _isSending,
      onPressed: _withdraw,
    ),
  );
}
