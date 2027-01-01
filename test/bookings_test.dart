import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

const _address = 'المعادي، شارع 9، عمارة 12، الدور 3، شقة 7، بجوار المترو';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  BookingStatus status() => app.bookings.bookings.single.status;

  /// Tall enough for the page of a booking to build all of its items.
  void useTallScreen(WidgetTester tester) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(600, 2400);
    addTearDown(tester.view.reset);
  }

  /// The countdown never settles. What the page shows loads in a few steps.
  Future<void> pumpBooking(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> openBookings(WidgetTester tester) async {
    await app.pump(tester);
    await tester.pumpAndSettle();
    await openTab(tester, ar.tabBookings);
  }

  Future<void> openBooking(
    WidgetTester tester,
    BookingStatus status, {
    DateTime? completionRequestedAt,
    bool? customerSaidDone,
  }) async {
    useTallScreen(tester);
    addRequest(app, 'a', status: RequestStatus.booked);
    setBooking(
      app,
      status,
      completionRequestedAt: completionRequestedAt,
      customerSaidDone: customerSaidDone,
    );
    await openBookings(tester);
    await tester.tap(
      find.text(switch (status) {
        BookingStatus.confirmed => ar.bookingsUpcoming,
        BookingStatus.completed || BookingStatus.cancelled => ar.bookingsPast,
        _ => ar.bookingsCurrent,
      }),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('سباكة'));
    await pumpBooking(tester);
    expect(find.widgetWithText(AppBar, ar.bookingTitle), findsOneWidget);
  }

  testWidgets('the list separates upcoming, current, and past', (tester) async {
    for (final (status, tab) in [
      (BookingStatus.confirmed, ar.bookingsUpcoming),
      (BookingStatus.inProgress, ar.bookingsCurrent),
      (BookingStatus.completed, ar.bookingsPast),
    ]) {
      setBooking(app, status);
      await openBookings(tester);
      for (final other in [
        ar.bookingsUpcoming,
        ar.bookingsCurrent,
        ar.bookingsPast,
      ]) {
        await tester.tap(find.text(other));
        await tester.pumpAndSettle();
        expect(
          find.text('سباكة'),
          other == tab ? findsOneWidget : findsNothing,
        );
      }
    }
  });

  group('the main button', () {
    for (final (from, label, to) in [
      (BookingStatus.confirmed, ar.stepStartTrip, BookingStatus.onTheWay),
      (BookingStatus.arrived, ar.stepStartWork, BookingStatus.inProgress),
      (
        BookingStatus.inProgress,
        ar.stepFinishWork,
        BookingStatus.awaitingConfirmation,
      ),
      (
        BookingStatus.awaitingConfirmation,
        ar.stepResumeWork,
        BookingStatus.inProgress,
      ),
    ]) {
      testWidgets('goes from ${from.name} to ${to.name}', (tester) async {
        await openBooking(tester, from);
        await tester.tap(find.text(label));
        await pumpBooking(tester);
        expect(status(), to);
        expect(find.text(label), findsNothing);
      });
    }

    testWidgets('is sent once, and a failure is explained', (tester) async {
      await openBooking(tester, BookingStatus.confirmed);
      app.bookings.pending = Completer();
      final button = find.widgetWithText(FilledButton, ar.stepStartTrip);
      await tester.tap(button);
      await tester.pump();
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      app.bookings
        ..failure = const DataFailure.noConnection()
        ..pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
      expect(status(), BookingStatus.confirmed);
    });
  });

  group('waiting for the customer', () {
    testWidgets('shows the time left', (tester) async {
      app.now = DateTime.utc(2026, 3, 1, 14, 10);
      await openBooking(
        tester,
        BookingStatus.awaitingConfirmation,
        completionRequestedAt: DateTime.utc(2026, 3, 1, 14),
      );
      expect(find.text(ar.completionTimeLeft('50:00')), findsOneWidget);
      expect(find.text(ar.completionNotDone), findsNothing);

      app.now = DateTime.utc(2026, 3, 1, 15, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(ar.completionClosing), findsOneWidget);
    });

    testWidgets('shows the answer that it is not done', (tester) async {
      await openBooking(tester, BookingStatus.awaitingConfirmation);
      setBooking(
        app,
        BookingStatus.awaitingConfirmation,
        customerSaidDone: false,
      );
      await tester.pumpAndSettle();
      expect(find.text(ar.completionNotDone), findsOneWidget);
      expect(find.text(ar.stepResumeWork), findsOneWidget);
    });
  });

  group('the arrival', () {
    Future<void> openArrival(WidgetTester tester) async {
      await openBooking(tester, BookingStatus.onTheWay);
      await tester.tap(find.text(ar.stepScanCode));
      await tester.pumpAndSettle();
    }

    testWidgets('a scanned code confirms it', (tester) async {
      await openArrival(tester);
      // Codes of other things are ignored.
      app.scanner
        ..scan('https://example.com')
        ..scan('12345678');
      await tester.pumpAndSettle();
      expect(status(), BookingStatus.arrived);
      expect(find.text(ar.stepStartWork), findsOneWidget);
    });

    testWidgets('a wrong scanned code is sent only once', (tester) async {
      await openArrival(tester);
      app.scanner.scan('87654321');
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorCodeInvalid), findsOneWidget);

      // The server would count a second attempt, and now accept it.
      app.bookings.arrivalCode = ArrivalCode(
        code: '87654321',
        expiresAt: DateTime.utc(2026, 3, 1, 14),
      );
      app.scanner.scan('87654321');
      await tester.pumpAndSettle();
      expect(status(), BookingStatus.onTheWay);
    });

    testWidgets('a code can be typed, with spaces and Arabic digits', (
      tester,
    ) async {
      await openArrival(tester);
      await tester.enterText(field(ar.arrivalCode), '1234');
      await tapInForm(tester, find.text(ar.arrivalConfirm));
      expect(find.text(ar.arrivalCodeIncomplete), findsOneWidget);

      await tester.enterText(field(ar.arrivalCode), '١٢٣٤ ٥٦٧٨');
      await tapInForm(tester, find.text(ar.arrivalConfirm));
      expect(status(), BookingStatus.arrived);
    });

    testWidgets('an expired code is explained', (tester) async {
      await openArrival(tester);
      app.bookings.failure = const DataFailure('CODE_EXPIRED');
      app.scanner.scan('12345678');
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorCodeExpired), findsOneWidget);
    });

    testWidgets('without the camera the field is ready to type in', (
      tester,
    ) async {
      app.scanner.isAvailable = false;
      await openArrival(tester);
      expect(find.text(ar.arrivalNoCamera), findsOneWidget);
      final code = tester.widget<TextField>(field(ar.arrivalCode));
      expect(code.autofocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.enterText(field(ar.arrivalCode), '12345678');
      await tapInForm(tester, find.text(ar.arrivalConfirm));
      expect(status(), BookingStatus.arrived);
    });
  });

  group('cancelling', () {
    for (final status in BookingStatus.values) {
      final canCancel = {
        BookingStatus.confirmed,
        BookingStatus.onTheWay,
        BookingStatus.arrived,
      }.contains(status);
      testWidgets('is ${canCancel ? '' : 'not '}possible when '
          '${status.name}', (tester) async {
        await openBooking(tester, status);
        expect(
          find.text(ar.bookingCancel),
          canCancel ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('needs a reason, and only another one has a note', (
      tester,
    ) async {
      await openBooking(tester, BookingStatus.confirmed);
      await tapInForm(tester, find.text(ar.bookingCancel));
      final confirm = find.widgetWithText(
        FilledButton,
        ar.bookingCancelConfirm,
      );
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await tapInForm(tester, find.text(ar.cancelReasonHealth));
      expect(field(ar.bookingCancelNote), findsNothing);
      await tapInForm(tester, find.text(ar.cancelReasonOther));
      await tester.enterText(field(ar.bookingCancelNote), 'سافرت');
      await tapInForm(tester, confirm);

      final booking = app.bookings.bookings.single;
      expect(booking.status, BookingStatus.cancelled);
      expect(booking.cancelReason, ProviderCancelReason.other.code);
      expect(app.bookings.cancelNote, 'سافرت');
      expect(find.text(ar.bookingCancelledByMe), findsOneWidget);
      expect(find.text(ar.bookingCancel), findsNothing);
    });

    // The appointment is at 13:00 in UTC.
    for (final (status, minute, isShown) in [
      (BookingStatus.onTheWay, 14, false),
      (BookingStatus.onTheWay, 15, true),
      (BookingStatus.confirmed, 30, false),
      (BookingStatus.arrived, 30, false),
    ]) {
      testWidgets('the customer ${isShown ? 'can' : 'cannot'} be absent when '
          '${status.name}, $minute minutes late', (tester) async {
        app.now = DateTime.utc(2026, 3, 1, 13, minute);
        await openBooking(tester, status);
        await tapInForm(tester, find.text(ar.bookingCancel));
        expect(
          find.text(ar.cancelReasonCustomerAbsent),
          isShown ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('by the customer is explained', (tester) async {
      await openBooking(tester, BookingStatus.confirmed);
      setBooking(
        app,
        BookingStatus.cancelled,
        cancelledBy: BookingSide.customer,
      );
      await tester.pumpAndSettle();
      expect(find.text(ar.bookingCancelledByCustomer), findsOneWidget);
    });
  });

  testWidgets('the address and the chat are gone once it is completed', (
    tester,
  ) async {
    await openBooking(tester, BookingStatus.awaitingConfirmation);
    expect(find.text(_address), findsOneWidget);
    await tester.tap(find.text(ar.bookingChat));
    await tester.pumpAndSettle();
    expect(find.byType(ChatView), findsOneWidget);

    // The customer confirms while the chat is open.
    setBooking(app, BookingStatus.completed);
    await tester.pumpAndSettle();
    expect(find.byType(ChatView), findsNothing);
    await tester.tap(find.text(ar.keep));
    await tester.pumpAndSettle();
    expect(find.text(_address), findsNothing);
    expect(find.text(ar.bookingChat), findsNothing);
    final appointment = formatCairoDateTime(
      offerTerms.arrivalAt,
      const Locale('ar'),
    );
    expect(find.text(ar.bookingAppointment(appointment)), findsOneWidget);
    expect(find.text(ar.bookingCompleted), findsWidgets);
  });

  testWidgets('a booked request leads to its booking', (tester) async {
    useTallScreen(tester);
    addRequest(app, 'a', status: RequestStatus.booked);
    setBooking(app, BookingStatus.confirmed);
    await app.pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('وصف a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.bookingOpen));
    await tester.pumpAndSettle();
    expect(find.text(ar.stepStartTrip), findsOneWidget);
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('the screens fit a small phone in $locale', (tester) async {
      useSmallPhone(tester);
      final l10n = lookupProviderLocalizations(locale);
      app.now = DateTime.utc(2026, 3, 1, 13, 30);
      addRequest(
        app,
        'a',
        status: RequestStatus.booked,
        pin: (lat: 29.96, lng: 31.25),
      );
      setBooking(app, BookingStatus.onTheWay);
      await app.pump(tester, locale: locale);
      await tester.pumpAndSettle();
      await openTab(tester, l10n.tabBookings);
      await tester.tap(find.text(l10n.bookingsCurrent));
      await tester.pumpAndSettle();
      await tester.tap(find.text('منى'));
      await tester.pumpAndSettle();
      await tapInForm(tester, find.text(l10n.stepScanCode));
      await tapInForm(tester, find.text(l10n.arrivalConfirm));
      expect(find.text(l10n.arrivalCodeIncomplete), findsOneWidget);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(l10n.bookingCancel),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tapInForm(tester, find.text(l10n.bookingCancel));
      await tapInForm(tester, find.text(l10n.cancelReasonCustomerAbsent));
      await tapInForm(tester, find.text(l10n.bookingCancelConfirm));
      expect(
        app.bookings.bookings.single.cancelReason,
        ProviderCancelReason.customerAbsent.code,
      );
    });
  }
}
