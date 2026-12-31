import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../data/clock.dart';
import '../l10n/l10n.dart';
import '../requests/request_texts.dart';
import '../requests/request_view.dart';
import 'arrival_times.dart';
import 'own_offers.dart';

/// The most that the database accepts: a million pounds.
const _maxPricePiasters = 100000000;

/// After these no change to the form helps. The page of the request shows what
/// happened: it is gone, already has an offer, or the debt stops new ones.
const _finalFailures = {
  'NOT_FOUND',
  'REQUEST_NOT_OPEN',
  'OFFER_EXISTS',
  'PROVIDER_BLOCKED',
};

/// Sends an offer on a request, from the page of that request.
class OfferScreen extends StatelessWidget {
  const OfferScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.offerSend)),
      body: SafeArea(
        child: RequestView(
          requestId: requestId,
          builder: (details) => _OfferForm(request: details.request),
        ),
      ),
    );
  }
}

class _OfferForm extends ConsumerStatefulWidget {
  const _OfferForm({required this.request});

  final ServiceRequest request;

  @override
  ConsumerState<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends ConsumerState<_OfferForm> {
  final _price = TextEditingController();
  final _fee = TextEditingController();
  final _deposit = TextEditingController();
  late List<DateTime> _times;
  DateTime? _arrival;
  bool _showErrors = false;
  bool _isSending = false;
  DataFailure? _failure;

  @override
  void initState() {
    super.initState();
    _updateTimes();
  }

  @override
  void didUpdateWidget(_OfferForm oldWidget) {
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
    _fee.dispose();
    _deposit.dispose();
    super.dispose();
  }

  void _updateTimes() {
    _times = arrivalTimes(widget.request, ref.read(clockProvider)());
    if (!_times.contains(_arrival)) _arrival = null;
  }

  int? get _depositPiasters =>
      _deposit.text.trim().isEmpty ? 0 : tryParsePounds(_deposit.text);

  String? _priceError() => switch (tryParsePounds(_price.text)) {
    final price? when price > 0 && price <= _maxPricePiasters => null,
    _ => context.l10n.offerPriceInvalid,
  };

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
    tryParsePounds(_fee.text),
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
          .showSnackBar(SnackBar(content: Text(context.l10n.offerSent)));
    }
    if (failure == null || _finalFailures.contains(failure.code)) {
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

  /// Sends the values, which are valid. Returns why the offer was not sent.
  Future<DataFailure?> _submit(DateTime arrival) async {
    try {
      await ref
          .read(ownOffersProvider.notifier)
          .submit(
            widget.request.id,
            Terms(
              pricePiasters: tryParsePounds(_price.text)!,
              arrivalAt: arrival,
              depositPiasters: _depositPiasters!,
            ),
            cancellationFeePiasters: tryParsePounds(_fee.text)!,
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
          Column(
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
          ),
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
            label: l10n.offerSend,
            isLoading: _isSending,
            onPressed: _times.isEmpty ? null : _send,
          ),
        ],
      ),
    );
  }
}
