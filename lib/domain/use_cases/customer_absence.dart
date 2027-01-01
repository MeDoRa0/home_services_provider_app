import 'package:shared/shared.dart';

/// Whether the provider can cancel because the customer is absent: only on the
/// way, and [wait] after the appointment.
bool canReportAbsence(
  Booking booking, {
  required Duration wait,
  required DateTime now,
}) =>
    booking.status == BookingStatus.onTheWay &&
    !now.isBefore(booking.terms.arrivalAt.add(wait));
