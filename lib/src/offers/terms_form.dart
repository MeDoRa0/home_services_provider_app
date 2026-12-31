import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../data/clock.dart';
import '../l10n/l10n.dart';
import '../requests/request_texts.dart';
import 'arrival_times.dart';

/// The most that the database accepts: a million pounds.
const _maxPricePiasters = 100000000;

/// The price, the arrival time, and the deposit of an offer or a proposal. It
/// closes its screen once they are sent.
class TermsForm extends ConsumerStatefulWidget {
  const TermsForm({
    super.key,
    required this.request,
    required this.sendLabel,
    required this.sentMessage,
    required this.finalFailures,
    required this.onSend,
    this.initialTerms,
    this.agreedFeePiasters,
  });

  final ServiceRequest request;
  final String sendLabel;
  final String sentMessage;

  /// The error codes after which no change to the form helps. They close the
  /// screen, and the one below it shows what happened.
  final Set<String> finalFailures;

  /// Throws `DataFailure` when the terms are not sent.
  final Future<void> Function(Terms terms, int cancellationFeePiasters) onSend;

  /// What the form starts with.
  final Terms? initialTerms;

  /// The call-out fee when it can no longer change. Null asks for it.
  final int? agreedFeePiasters;

  @override
  ConsumerState<TermsForm> createState() => _TermsFormState();
}

class _TermsFormState extends ConsumerState<TermsForm> {
  late final _price = TextEditingController(
    text: _pounds(widget.initialTerms?.pricePiasters),
  );
  late final _deposit = TextEditingController(
    text: _pounds(widget.initialTerms?.depositPiasters),
  );
  final _fee = TextEditingController();
  late List<DateTime> _times;
  late DateTime? _arrival = widget.initialTerms?.arrivalAt;
  bool _showErrors = false;
  bool _isSending = false;
  DataFailure? _failure;

  /// The amount as the user would type it. Nothing for zero.
  static String _pounds(int? piasters) {
    if (piasters == null || piasters == 0) return '';
    final pounds = '${piasters ~/ 100}';
    final remainder = piasters % 100;
    return remainder == 0 ? pounds : '$pounds.${'$remainder'.padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _updateTimes();
  }

  @override
  void didUpdateWidget(TermsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (old, request) = (oldWidget.request, widget.request);
    // The customer can choose a new time after a provider cancelled.
    if (old.windowStart != request.windowStart ||
        old.windowEnd != request.windowEnd) {
      _updateTimes();
    }
  }

  @override
  void dispose() {
    _price.dispose();
    _deposit.dispose();
    _fee.dispose();
    super.dispose();
  }

  void _updateTimes() {
    _times = arrivalTimes(
      widget.request,
      ref.read(clockProvider)(),
      proposed: widget.initialTerms?.arrivalAt,
    );
    if (!_times.contains(_arrival)) _arrival = null;
  }

  int? get _depositPiasters =>
      _deposit.text.trim().isEmpty ? 0 : tryParsePounds(_deposit.text);

  int? get _feePiasters =>
      widget.agreedFeePiasters ?? tryParsePounds(_fee.text);

  String? _priceError() {
    final l10n = context.l10n;
    final price = tryParsePounds(_price.text);
    if (price == null || price == 0 || price > _maxPricePiasters) {
      return l10n.offerPriceInvalid;
    }
    final agreedFee = widget.agreedFeePiasters;
    return agreedFee != null && price < agreedFee
        ? l10n.proposePriceBelowFee(
            formatPiasters(agreedFee, Localizations.localeOf(context)),
          )
        : null;
  }

  /// Neither the fee nor the deposit can be more than the price.
  String? _partError(
    int? piasters, {
    required String invalid,
    required String abovePrice,
  }) {
    if (piasters == null) return invalid;
    final price = tryParsePounds(_price.text);
    return price != null && piasters > price ? abovePrice : null;
  }

  String? _feeError() => _partError(
    _feePiasters,
    invalid: context.l10n.offerFeeInvalid,
    abovePrice: context.l10n.offerFeeAbovePrice,
  );

  String? _depositError() => _partError(
    _depositPiasters,
    invalid: context.l10n.offerDepositInvalid,
    abovePrice: context.l10n.offerDepositAbovePrice,
  );

  /// The shared texts for these two speak about a negotiation, or about the
  /// provider as someone else.
  String _failureText(DataFailure failure) => switch (failure.code) {
    'PROVIDER_TIME_CONFLICT' => context.l10n.offerTimeConflict,
    'ARRIVAL_PASSED' => context.l10n.offerArrivalPassed,
    _ => failureMessage(SharedLocalizations.of(context), failure),
  };

  /// An error goes away as soon as it is corrected.
  void _onTyped(String _) {
    if (_showErrors || _failure != null) setState(() => _failure = null);
  }

  Future<void> _send() async {
    final arrival = _arrival;
    if (arrival == null ||
        _priceError() != null ||
        _feeError() != null ||
        _depositError() != null) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() {
      _isSending = true;
      _failure = null;
    });
    final failure = await _submit(arrival);
    if (!mounted) return;
    if (failure == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(widget.sentMessage)));
    }
    if (failure == null || widget.finalFailures.contains(failure.code)) {
      context.pop();
      return;
    }
    setState(() {
      _isSending = false;
      _failure = failure;
      // The chosen time may have passed.
      _updateTimes();
    });
  }

  /// Sends the values, which are valid. Returns why they were not sent.
  Future<DataFailure?> _submit(DateTime arrival) async {
    try {
      await widget.onSend(
        Terms(
          pricePiasters: tryParsePounds(_price.text)!,
          arrivalAt: arrival,
          depositPiasters: _depositPiasters!,
        ),
        _feePiasters!,
      );
      return null;
    } on DataFailure catch (failure) {
      return failure;
    }
  }

  Widget _amountField({
    required String label,
    required TextEditingController controller,
    required String? error,
  }) => AppTextField(
    label: label,
    controller: controller,
    enabled: !_isSending,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    errorText: _showErrors ? error : null,
    onChanged: _onTyped,
  );

  Widget _arrivalField() {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final ServiceRequest(:windowStart, :windowEnd) = widget.request;
    return DropdownButtonFormField<DateTime>(
      // The field reads its value only once.
      key: ObjectKey(_times),
      initialValue: _arrival,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: SharedLocalizations.of(context).arrivalLabel,
        helperText: l10n.offerWindow(
          windowText(context, windowStart, windowEnd),
        ),
        helperMaxLines: 3,
        errorMaxLines: 3,
        errorText: _times.isEmpty
            ? l10n.offerNoTimes
            : _showErrors && _arrival == null
            ? l10n.offerArrivalRequired
            : null,
      ),
      items: [
        for (final time in _times)
          DropdownMenuItem(
            value: time,
            child: Text(formatCairoTime(time, locale)),
          ),
      ],
      onChanged: _isSending
          ? null
          : (time) => setState(() {
              _arrival = time;
              _failure = null;
            }),
    );
  }

  Widget _feeField() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        _amountField(
          label: l10n.offerFee,
          controller: _fee,
          error: _feeError(),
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
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          _amountField(
            label: l10n.offerPrice,
            controller: _price,
            error: _priceError(),
          ),
          _arrivalField(),
          if (widget.agreedFeePiasters == null) _feeField(),
          _amountField(
            label: l10n.offerDeposit,
            controller: _deposit,
            error: _depositError(),
          ),
          if (_failure case final failure?)
            Text(
              _failureText(failure),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          AppButton(
            label: widget.sendLabel,
            isLoading: _isSending,
            onPressed: _times.isEmpty ? null : _send,
          ),
        ],
      ),
    );
  }
}
