import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/provider_localizations.dart';

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: bookingStatusText(context.l10n, status),
    tone: switch (status) {
      BookingStatus.confirmed => StatusTone.info,
      BookingStatus.onTheWay ||
      BookingStatus.arrived ||
      BookingStatus.inProgress ||
      BookingStatus.awaitingConfirmation => StatusTone.warning,
      BookingStatus.completed => StatusTone.success,
      BookingStatus.cancelled => StatusTone.danger,
    },
  );
}

String bookingStatusText(ProviderLocalizations l10n, BookingStatus status) =>
    switch (status) {
      BookingStatus.confirmed => l10n.bookingConfirmed,
      BookingStatus.onTheWay => l10n.bookingOnTheWay,
      BookingStatus.arrived => l10n.bookingArrived,
      BookingStatus.inProgress => l10n.bookingInProgress,
      BookingStatus.awaitingConfirmation => l10n.bookingAwaitingConfirmation,
      BookingStatus.completed => l10n.bookingCompleted,
      BookingStatus.cancelled => l10n.bookingCancelled,
    };

String paymentMethodText(ProviderLocalizations l10n, PaymentMethod method) =>
    switch (method) {
      PaymentMethod.cash => l10n.paymentCash,
      PaymentMethod.instapay => l10n.paymentInstapay,
    };

String cancelReasonText(
  ProviderLocalizations l10n,
  ProviderCancelReason reason,
) => switch (reason) {
  ProviderCancelReason.emergency => l10n.cancelReasonEmergency,
  ProviderCancelReason.health => l10n.cancelReasonHealth,
  ProviderCancelReason.cannotReach => l10n.cancelReasonCannotReach,
  ProviderCancelReason.timeMisjudged => l10n.cancelReasonTimeMisjudged,
  ProviderCancelReason.customerAbsent => l10n.cancelReasonCustomerAbsent,
  ProviderCancelReason.other => l10n.cancelReasonOther,
};
