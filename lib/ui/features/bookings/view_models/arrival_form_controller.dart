import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import 'booking_providers.dart';

final _spaces = RegExp(r'\s');
final _arrivalCode = RegExp(r'^\d{8}$');

/// Confirms the arrival in the booking with this id.
final arrivalFormProvider = NotifierProvider.autoDispose
    .family<ArrivalFormController, ArrivalFormState, String>(
      ArrivalFormController.new,
    );

class ArrivalFormState {
  const ArrivalFormState({
    this.isSending = false,
    this.isIncomplete = false,
    this.failure,
  });

  final bool isSending;

  /// The typed code does not have eight digits.
  final bool isIncomplete;

  /// Why the last code was not accepted.
  final DataFailure? failure;
}

/// The methods return whether the arrival is confirmed.
class ArrivalFormController extends Notifier<ArrivalFormState> {
  ArrivalFormController(this._bookingId);

  final String _bookingId;

  /// The last code that the camera sent. Sending it again and again would use
  /// up the attempts that the server allows.
  String? _lastScanned;

  @override
  ArrivalFormState build() => const ArrivalFormState();

  /// Ignores anything else that the camera reads.
  Future<bool> confirmScanned(String code) async {
    if (state.isSending ||
        code == _lastScanned ||
        !_arrivalCode.hasMatch(code)) {
      return false;
    }
    _lastScanned = code;
    return _confirm(code);
  }

  Future<bool> confirmTyped(String text) async {
    if (state.isSending) return false;
    // The customer's phone shows the code in two halves.
    final code = toLatinDigits(text).replaceAll(_spaces, '');
    if (_arrivalCode.hasMatch(code)) return _confirm(code);
    state = const ArrivalFormState(isIncomplete: true);
    return false;
  }

  Future<bool> _confirm(String code) async {
    state = const ArrivalFormState(isSending: true);
    try {
      await ref.read(bookingProvider(_bookingId).notifier).confirmArrival(code);
      // The screen closes, so nothing more is sent from it.
      return true;
    } on DataFailure catch (failure) {
      // The connection failed, so the same code may still be right.
      if (failure.isNoConnection) _lastScanned = null;
      if (ref.mounted) state = ArrivalFormState(failure: failure);
      return false;
    }
  }
}
