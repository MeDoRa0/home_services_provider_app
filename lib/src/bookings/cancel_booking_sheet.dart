import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../data/clock.dart';
import '../l10n/l10n.dart';
import 'booking_providers.dart';
import 'booking_texts.dart';

/// The longest note that the database accepts.
const _maxNoteLength = 500;

/// Asks why the provider cancels [booking], and cancels it. Returns whether it
/// is cancelled.
Future<bool> showCancelBookingSheet(
  BuildContext context,
  Booking booking,
) async {
  final isCancelled = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _CancelSheet(booking: booking),
  );
  return isCancelled ?? false;
}

class _CancelSheet extends ConsumerStatefulWidget {
  const _CancelSheet({required this.booking});

  final Booking booking;

  @override
  ConsumerState<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends ConsumerState<_CancelSheet> {
  final _note = TextEditingController();
  ProviderCancelReason? _reason;
  DataFailure? _failure;
  bool _isSending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// Only on the way, and a while after the appointment.
  bool _canBeAbsent() {
    final wait = ref.watch(bookingRulesProvider).value?.absentWait;
    final Booking(:status, :terms) = widget.booking;
    return wait != null &&
        status == BookingStatus.onTheWay &&
        !ref.watch(clockProvider)().isBefore(terms.arrivalAt.add(wait));
  }

  Future<void> _cancel(ProviderCancelReason reason) async {
    setState(() {
      _isSending = true;
      _failure = null;
    });
    DataFailure? failure;
    try {
      await ref
          .read(bookingProvider(widget.booking.id).notifier)
          .cancel(
            reason,
            note: reason == ProviderCancelReason.other ? _note.text : null,
          );
    } on DataFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    if (failure == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _isSending = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reason = _reason;
    final canBeAbsent = _canBeAbsent();
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.lg,
        end: AppSpacing.lg,
        // Above the keyboard, or above the system bar without one.
        bottom:
            AppSpacing.lg +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.bookingCancelQuestion, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            reason == ProviderCancelReason.customerAbsent
                ? l10n.bookingCancelAbsentHint
                : l10n.bookingCancelHint,
          ),
          RadioGroup<ProviderCancelReason>(
            groupValue: reason,
            onChanged: (value) => setState(() => _reason = value),
            child: Column(
              children: [
                for (final value in ProviderCancelReason.values)
                  if (value != ProviderCancelReason.customerAbsent ||
                      canBeAbsent)
                    RadioListTile(
                      value: value,
                      enabled: !_isSending,
                      contentPadding: EdgeInsetsDirectional.zero,
                      title: Text(cancelReasonText(l10n, value)),
                    ),
              ],
            ),
          ),
          if (reason == ProviderCancelReason.other) ...[
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.bookingCancelNote,
              controller: _note,
              maxLines: 3,
              enabled: !_isSending,
              inputFormatters: [
                LengthLimitingTextInputFormatter(_maxNoteLength),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (_failure case final failure?) ...[
            Text(
              failureMessage(SharedLocalizations.of(context), failure),
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(
            label: l10n.bookingCancelConfirm,
            isLoading: _isSending,
            onPressed: reason == null ? null : () => _cancel(reason),
          ),
        ],
      ),
    );
  }
}
