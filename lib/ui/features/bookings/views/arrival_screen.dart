import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../view_models/arrival_form_controller.dart';
import '../view_models/booking_providers.dart';
import 'booking_texts.dart';
import 'code_scanner.dart';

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

  ArrivalFormController get _controller =>
      ref.read(arrivalFormProvider(widget.bookingId).notifier);

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _onUnavailable() {
    if (mounted && _hasCamera) setState(() => _hasCamera = false);
  }

  void _onScanned(String code) =>
      _closeOnceConfirmed(_controller.confirmScanned(code));

  void _confirmTyped() =>
      _closeOnceConfirmed(_controller.confirmTyped(_typed.text));

  Future<void> _closeOnceConfirmed(Future<bool> confirmation) async {
    if (await confirmation && mounted) context.pop();
  }

  String? _error(ArrivalFormState form) {
    if (form.isIncomplete) return context.l10n.arrivalCodeIncomplete;
    return switch (form.failure) {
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
    final form = ref.watch(arrivalFormProvider(widget.bookingId));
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
            enabled: !form.isSending,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            errorText: _error(form),
            onSubmitted: (_) => _confirmTyped(),
          ),
          AppButton(
            label: l10n.arrivalConfirm,
            isLoading: form.isSending,
            onPressed: _confirmTyped,
          ),
        ],
      ),
    );
  }
}
