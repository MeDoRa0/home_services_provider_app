import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../domain/models/terms_draft.dart';
import '../../../core/l10n/l10n.dart';
import '../../requests/views/request_texts.dart';
import '../view_models/terms_form_controller.dart';

/// The price, the arrival time, and the deposit of an offer or a proposal. It
/// closes its screen once they are sent.
class TermsForm extends ConsumerStatefulWidget {
  const TermsForm({
    super.key,
    required this.request,
    required this.sendLabel,
    required this.sentMessage,
    this.negotiationId,
  });

  final ServiceRequest request;
  final String sendLabel;
  final String sentMessage;

  /// The negotiation to propose the terms in. Null sends a new offer.
  final String? negotiationId;

  @override
  ConsumerState<TermsForm> createState() => _TermsFormState();
}

class _TermsFormState extends ConsumerState<TermsForm> {
  late final _provider = termsFormProvider((
    requestId: widget.request.id,
    negotiationId: widget.negotiationId,
  ));
  late final _price = TextEditingController(
    text: ref.read(_provider).draft.price,
  );
  late final _deposit = TextEditingController(
    text: ref.read(_provider).draft.deposit,
  );
  final _fee = TextEditingController();

  TermsFormController get _controller => ref.read(_provider.notifier);

  @override
  void dispose() {
    _price.dispose();
    _deposit.dispose();
    _fee.dispose();
    super.dispose();
  }

  String? _priceError(TermsDraft draft) => switch (draft.priceProblem) {
    null => null,
    AmountProblem.belowFee => context.l10n.proposePriceBelowFee(
      formatPiasters(draft.agreedFeePiasters!, Localizations.localeOf(context)),
    ),
    _ => context.l10n.offerPriceInvalid,
  };

  String? _feeError(TermsDraft draft) => switch (draft.feeProblem) {
    null => null,
    AmountProblem.abovePrice => context.l10n.offerFeeAbovePrice,
    _ => context.l10n.offerFeeInvalid,
  };

  String? _depositError(TermsDraft draft) => switch (draft.depositProblem) {
    null => null,
    AmountProblem.abovePrice => context.l10n.offerDepositAbovePrice,
    _ => context.l10n.offerDepositInvalid,
  };

  /// The shared texts for these two speak about a negotiation, or about the
  /// provider as someone else.
  String _failureText(DataFailure failure) => switch (failure.code) {
    'PROVIDER_TIME_CONFLICT' => context.l10n.offerTimeConflict,
    'ARRIVAL_PASSED' => context.l10n.offerArrivalPassed,
    _ => failureMessage(SharedLocalizations.of(context), failure),
  };

  Future<void> _send() async {
    final outcome = await _controller.send();
    if (!mounted || outcome == TermsOutcome.kept) return;
    if (outcome == TermsOutcome.sent) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(widget.sentMessage)));
    }
    // After a refusal, the screen below shows what happened.
    context.pop();
  }

  Widget _amountField(
    TermsFormState form, {
    required String label,
    required TextEditingController controller,
    required String? error,
    required ValueChanged<String> onChanged,
  }) => AppTextField(
    label: label,
    controller: controller,
    enabled: !form.isSending,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    errorText: form.showErrors ? error : null,
    onChanged: onChanged,
  );

  Widget _arrivalField(TermsFormState form) {
    final TermsFormState(:times, :draft, :showErrors, :isSending) = form;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final ServiceRequest(:windowStart, :windowEnd) = widget.request;
    return DropdownButtonFormField<DateTime>(
      // The field reads its value only once.
      key: ObjectKey(times),
      initialValue: draft.arrival,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: SharedLocalizations.of(context).arrivalLabel,
        helperText: l10n.offerWindow(
          windowText(context, windowStart, windowEnd),
        ),
        helperMaxLines: 3,
        errorMaxLines: 3,
        errorText: times.isEmpty
            ? l10n.offerNoTimes
            : showErrors && draft.arrival == null
            ? l10n.offerArrivalRequired
            : null,
      ),
      items: [
        for (final time in times)
          DropdownMenuItem(
            value: time,
            child: Text(formatCairoTime(time, locale)),
          ),
      ],
      onChanged: isSending ? null : _controller.setArrival,
    );
  }

  Widget _feeField(TermsFormState form) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        _amountField(
          form,
          label: l10n.offerFee,
          controller: _fee,
          error: _feeError(form.draft),
          onChanged: _controller.setFee,
        ),
        Padding(
          // In line with the texts below the fields.
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
          ),
          child: Text(
            l10n.offerFeeHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final form = ref.watch(_provider);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          _amountField(
            form,
            label: l10n.offerPrice,
            controller: _price,
            error: _priceError(form.draft),
            onChanged: _controller.setPrice,
          ),
          _arrivalField(form),
          if (form.draft.agreedFeePiasters == null) _feeField(form),
          _amountField(
            form,
            label: l10n.offerDeposit,
            controller: _deposit,
            error: _depositError(form.draft),
            onChanged: _controller.setDeposit,
          ),
          if (form.failure case final failure?)
            Text(
              _failureText(failure),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          AppButton(
            label: widget.sendLabel,
            isLoading: form.isSending,
            onPressed: form.times.isEmpty ? null : _send,
          ),
        ],
      ),
    );
  }
}
