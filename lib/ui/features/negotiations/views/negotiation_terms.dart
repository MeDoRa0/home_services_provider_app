import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../view_models/negotiation_provider.dart';

enum _Step { accept, end }

/// The proposals of an open negotiation, newest first, and what the provider
/// can do about them.
class NegotiationTerms extends ConsumerStatefulWidget {
  const NegotiationTerms({super.key, required this.negotiation});

  final Negotiation negotiation;

  @override
  ConsumerState<NegotiationTerms> createState() => _NegotiationTermsState();
}

class _NegotiationTermsState extends ConsumerState<NegotiationTerms> {
  _Step? _running;

  Future<void> _run(
    _Step step,
    Future<void> Function(NegotiationController controller) action,
  ) async {
    final controller = ref.read(
      negotiationProvider(widget.negotiation.id).notifier,
    );
    setState(() => _running = step);
    try {
      await action(controller);
    } on DataFailure catch (failure) {
      if (mounted) _showFailure(failure);
    }
    if (mounted) setState(() => _running = null);
  }

  void _showFailure(DataFailure failure) {
    // The shared text speaks about the provider as someone else.
    final text = failure.code == 'PROVIDER_TIME_CONFLICT'
        ? context.l10n.offerTimeConflict
        : failureMessage(SharedLocalizations.of(context), failure);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _end() async {
    final l10n = context.l10n;
    final isSure = await confirmInDialog(
      context,
      title: l10n.negotiationEndQuestion,
      message: l10n.negotiationEndHint,
      confirmLabel: l10n.negotiationEnd,
    );
    if (isSure && mounted) {
      await _run(_Step.end, (controller) => controller.end());
    }
  }

  /// What the provider can do with the latest proposal.
  Widget _latestActions() {
    final l10n = context.l10n;
    final Negotiation(:status, :latest) = widget.negotiation;
    if (status == NegotiationStatus.agreed) return Text(l10n.negotiationAgreed);
    if (latest.isMine) return Text(l10n.negotiationWaiting);
    return AppButton(
      label: l10n.negotiationAccept,
      isLoading: _running == _Step.accept,
      onPressed: _running == null
          ? () => _run(
              _Step.accept,
              (controller) => controller.accept(latest.version),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final negotiation = widget.negotiation;
    final isIdle = _running == null;
    return RefreshableList(
      onRefresh: () => ref.refresh(negotiationProvider(negotiation.id).future),
      children: [
        Text(
          negotiation.customerName,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.negotiationFee(
            formatPiasters(
              negotiation.cancellationFeePiasters,
              Localizations.localeOf(context),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final proposal in negotiation.proposals.reversed)
          Padding(
            key: ValueKey(proposal.version),
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
            child: ProposalCard(
              proposal: proposal,
              otherSideName: negotiation.customerName,
              isLatest: proposal == negotiation.latest,
              actions: proposal == negotiation.latest ? _latestActions() : null,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.proposeOther,
          icon: Icons.edit_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: isIdle
              ? () => context.push(AppRoutes.propose(negotiation.id))
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.negotiationEnd,
          icon: Icons.close,
          variant: AppButtonVariant.secondary,
          isLoading: _running == _Step.end,
          onPressed: isIdle ? _end : null,
        ),
      ],
    );
  }
}
