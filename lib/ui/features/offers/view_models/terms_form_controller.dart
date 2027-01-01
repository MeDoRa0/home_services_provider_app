import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../../../data/services/clock.dart';
import '../../../../domain/models/terms_draft.dart';
import '../../../../domain/use_cases/arrival_times.dart';
import '../../negotiations/view_models/negotiation_provider.dart';
import '../../requests/view_models/request_providers.dart';
import 'own_offers.dart';

/// What the terms are for: a new offer on a request, or a proposal in the
/// negotiation about it.
typedef TermsTarget = ({String requestId, String? negotiationId});

enum TermsOutcome {
  sent,

  /// No change to the form helps any more.
  refused,

  /// The form says what to correct, or why it was not sent.
  kept,
}

/// The form reads the request and the negotiation once they have loaded.
final termsFormProvider = NotifierProvider.autoDispose
    .family<TermsFormController, TermsFormState, TermsTarget>(
      TermsFormController.new,
    );

class TermsFormState {
  const TermsFormState({
    required this.draft,
    required this.times,
    this.showErrors = false,
    this.isSending = false,
    this.failure,
  });

  final TermsDraft draft;

  /// The arrival times to choose from.
  final List<DateTime> times;
  final bool showErrors;
  final bool isSending;

  /// Why the last try was not sent.
  final DataFailure? failure;

  TermsFormState copyWith({
    TermsDraft? draft,
    List<DateTime>? times,
    bool? showErrors,
    bool? isSending,
    DataFailure? Function()? failure,
  }) => TermsFormState(
    draft: draft ?? this.draft,
    times: times ?? this.times,
    showErrors: showErrors ?? this.showErrors,
    isSending: isSending ?? this.isSending,
    failure: failure == null ? this.failure : failure(),
  );
}

class TermsFormController extends Notifier<TermsFormState> {
  TermsFormController(this._target);

  /// The page of the request shows what happened: it is gone, already has an
  /// offer, or the debt stops new ones.
  static const _finalForOffer = {
    'NOT_FOUND',
    'REQUEST_NOT_OPEN',
    'OFFER_EXISTS',
    'PROVIDER_BLOCKED',
  };

  /// It ended or was booked, which the negotiation shows.
  static const _finalForProposal = {'NOT_FOUND', 'INVALID_TRANSITION'};

  final TermsTarget _target;

  @override
  TermsFormState build() {
    // The customer can choose a new time after a provider cancelled.
    ref.listen(
      requestDetailsProvider(_target.requestId).select(
        (details) => switch (details.value?.request) {
          final request? => (request.windowStart, request.windowEnd),
          null => null,
        },
      ),
      (_, window) {
        if (window != null) state = _withCurrentTimes(state);
      },
    );
    final negotiation = _negotiation();
    return _withCurrentTimes(
      TermsFormState(
        draft: negotiation == null
            ? const TermsDraft()
            : TermsDraft.from(
                negotiation.latest.terms,
                agreedFeePiasters: negotiation.cancellationFeePiasters,
              ),
        times: const [],
      ),
    );
  }

  Negotiation? _negotiation() => switch (_target.negotiationId) {
    final id? => ref.read(negotiationProvider(id)).requireValue,
    null => null,
  };

  /// Drops the times that passed, also when one of them was chosen.
  TermsFormState _withCurrentTimes(TermsFormState form) {
    final times = arrivalTimes(
      ref.read(requestDetailsProvider(_target.requestId)).requireValue.request,
      ref.read(clockProvider)(),
      proposed: _negotiation()?.latest.terms.arrivalAt,
    );
    return form.copyWith(
      times: times,
      draft: times.contains(form.draft.arrival)
          ? null
          : form.draft.copyWith(arrival: () => null),
    );
  }

  void setPrice(String price) => _edit(state.draft.copyWith(price: price));

  void setFee(String fee) => _edit(state.draft.copyWith(fee: fee));

  void setDeposit(String deposit) =>
      _edit(state.draft.copyWith(deposit: deposit));

  void setArrival(DateTime? arrival) =>
      _edit(state.draft.copyWith(arrival: () => arrival));

  /// An error goes away as soon as it is corrected.
  void _edit(TermsDraft draft) =>
      state = state.copyWith(draft: draft, failure: () => null);

  Future<TermsOutcome> send() async {
    if (state.isSending) return TermsOutcome.kept;
    final values = state.draft.complete;
    if (values == null) {
      state = state.copyWith(showErrors: true);
      return TermsOutcome.kept;
    }
    state = state.copyWith(isSending: true, failure: () => null);
    DataFailure? failure;
    try {
      await _submit(values.terms, values.cancellationFeePiasters);
    } on DataFailure catch (error) {
      failure = error;
    }
    final outcome = _outcomeOf(failure);
    if (ref.mounted) {
      state = state.copyWith(isSending: false);
      if (outcome == TermsOutcome.kept) {
        // The chosen time may have passed.
        state = _withCurrentTimes(state.copyWith(failure: () => failure));
      }
    }
    return outcome;
  }

  Future<void> _submit(Terms terms, int cancellationFeePiasters) =>
      switch (_target.negotiationId) {
        final id? => ref.read(negotiationProvider(id).notifier).propose(terms),
        null =>
          ref
              .read(ownOffersProvider.notifier)
              .submit(
                _target.requestId,
                terms,
                cancellationFeePiasters: cancellationFeePiasters,
              ),
      };

  TermsOutcome _outcomeOf(DataFailure? failure) {
    if (failure == null) return TermsOutcome.sent;
    final finalCodes = _target.negotiationId == null
        ? _finalForOffer
        : _finalForProposal;
    return finalCodes.contains(failure.code)
        ? TermsOutcome.refused
        : TermsOutcome.kept;
  }
}
