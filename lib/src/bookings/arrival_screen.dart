import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../l10n/l10n.dart';
import '../widgets/async_view.dart';
import 'booking_providers.dart';
import 'booking_texts.dart';
import 'code_scanner.dart';

final _spaces = RegExp(r'\s');
final _arrivalCode = RegExp(r'^\d{8}$');

/// Proves the arrival with the code on the customer's phone, scanned or typed.
class ArrivalScreen extends ConsumerWidget {
  const ArrivalScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = bookingProvider(bookingId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.stepScanCode)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          builder: (booking) => booking.status == BookingStatus.onTheWay
              ? _ArrivalForm(bookingId: bookingId)
              : EmptyView(
                  icon: booking.status == BookingStatus.cancelled
                      ? Icons.cancel_outlined
                      : Icons.check_circle_outline,
                  title: bookingStatusText(l10n, booking.status),
                  actionLabel: l10n.keep,
                  onAction: () => context.pop(),
                ),
        ),
      ),
    );
  }
}

class _ArrivalForm extends ConsumerStatefulWidget {
  const _ArrivalForm({required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<_ArrivalForm> createState() => _ArrivalFormState();
}

class _ArrivalFormState extends ConsumerState<_ArrivalForm> {
  final _typed = TextEditingController();
  bool _hasCamera = true;
  bool _isSending = false;
  bool _isIncomplete = false;
  DataFailure? _failure;

  /// The last code that the camera sent. Sending it again and again would use
  /// up the attempts that the server allows.
  String? _lastScanned;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _onScanned(String code) {
    if (_isSending || code == _lastScanned || !_arrivalCode.hasMatch(code)) {
      return;
    }
    _lastScanned = code;
    _confirm(code);
  }

  void _onUnavailable() {
    if (mounted && _hasCamera) setState(() => _hasCamera = false);
  }

  void _confirmTyped() {
    // The customer's phone shows the code in two halves.
    final code = toLatinDigits(_typed.text).replaceAll(_spaces, '');
    if (_arrivalCode.hasMatch(code)) {
      _confirm(code);
    } else {
      setState(() {
        _isIncomplete = true;
        _failure = null;
      });
    }
  }

  Future<void> _confirm(String code) async {
    setState(() {
      _isSending = true;
      _isIncomplete = false;
      _failure = null;
    });
    DataFailure? failure;
    try {
      await ref
          .read(bookingProvider(widget.bookingId).notifier)
          .confirmArrival(code);
    } on DataFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    if (failure == null) {
      context.pop();
      return;
    }
    // The connection failed, so the same code may still be right.
    if (failure.isNoConnection) _lastScanned = null;
    setState(() {
      _isSending = false;
      _failure = failure;
    });
  }

  String? _error() {
    if (_isIncomplete) return context.l10n.arrivalCodeIncomplete;
    return switch (_failure) {
      final failure? => failureMessage(
        SharedLocalizations.of(context),
        failure,
      ),
      null => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          Text(_hasCamera ? l10n.arrivalHint : l10n.arrivalNoCamera),
          if (_hasCamera)
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.lg),
              child: AspectRatio(
                aspectRatio: 1,
                child: ref.watch(codeScannerProvider)(
                  onScanned: _onScanned,
                  onUnavailable: _onUnavailable,
                ),
              ),
            ),
          AppTextField(
            // A new field, so that it takes the focus without a camera.
            key: ValueKey(_hasCamera),
            label: l10n.arrivalCode,
            controller: _typed,
            autofocus: !_hasCamera,
            enabled: !_isSending,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            errorText: _error(),
            onSubmitted: (_) => _confirmTyped(),
          ),
          AppButton(
            label: l10n.arrivalConfirm,
            isLoading: _isSending,
            onPressed: _confirmTyped,
          ),
        ],
      ),
    );
  }
}
