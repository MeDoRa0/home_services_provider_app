import 'package:flutter_test/flutter_test.dart';
import 'package:provider_app/domain/use_cases/customer_absence.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

void main() {
  const wait = Duration(minutes: 15);
  final deadline = offerTerms.arrivalAt.add(wait);

  bool canReport(BookingStatus status, DateTime now) {
    final app = TestApp();
    setBooking(app, status);
    return canReportAbsence(app.bookings.bookings.single, wait: wait, now: now);
  }

  test('starts once the wait after the appointment is over', () {
    final before = deadline.subtract(const Duration(seconds: 1));
    expect(canReport(BookingStatus.onTheWay, before), isFalse);
    expect(canReport(BookingStatus.onTheWay, deadline), isTrue);
  });

  test('is only possible on the way', () {
    for (final status in BookingStatus.values) {
      expect(
        canReport(status, deadline),
        status == BookingStatus.onTheWay,
        reason: status.name,
      );
    }
  });
}
