import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('a provider goes from a request to the reply to its review', (
    tester,
  ) async {
    // Tall enough for a list to build all of its items.
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(600, 2400);
    addTearDown(tester.view.reset);
    final app = TestApp();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await app.pump(tester);
    await tester.pumpAndSettle();

    // The request
    addRequest(app, 'a');
    app.notifications.receive(
      notificationOf(NotificationType.requestAvailable),
    );
    await tester.pumpAndSettle();
    await tap(find.text('وصف a'));

    // The offer
    await tap(find.text(ar.offerSend));
    await tester.enterText(field(ar.offerPrice), '450');
    await tester.enterText(field(ar.offerFee), '50');
    await tap(find.byType(DropdownButtonFormField<DateTime>));
    final arrival = formatCairoTime(offerTerms.arrivalAt, const Locale('ar'));
    await tap(find.text(arrival).last);
    await tap(find.widgetWithText(FilledButton, ar.offerSend));
    expect(find.text(ar.offerStatusActive), findsOneWidget);

    // The negotiation
    final proposals = [
      proposalOf(1, isMine: true),
      proposalOf(2, isMine: false, price: 40000),
    ];
    setNegotiation(app, proposals: proposals);
    await tester.pumpAndSettle();
    await tap(find.text(ar.negotiationAnswer));
    await tap(find.text(ar.negotiationAccept));
    expect(find.text(ar.negotiationAgreed), findsOneWidget);

    // The booking
    removeRequest(app, 'a');
    addRequest(app, 'a', status: RequestStatus.booked);
    setBooking(app, BookingStatus.confirmed);
    setNegotiation(
      app,
      status: NegotiationStatus.confirmed,
      proposals: proposals,
    );
    await tester.pumpAndSettle();
    await tap(find.text(ar.stepStartTrip));
    await tap(find.text(ar.stepScanCode));
    app.scanner.scan('12345678');
    await tester.pumpAndSettle();
    await tap(find.text(ar.stepStartWork));
    await tester.tap(find.text(ar.stepFinishWork));
    // The countdown never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(ar.completionWaiting), findsOneWidget);

    // The end
    removeRequest(app, 'a');
    app.wallet
      ..wallet = const Wallet(
        debtPiasters: 800,
        limitPiasters: 5000,
        isBlocked: false,
      )
      ..entries = [
        WalletEntry(
          id: 'entry-1',
          kind: WalletEntryKind.commission,
          amountPiasters: 800,
          createdAt: app.now,
        ),
      ];
    setBooking(app, BookingStatus.completed);
    await tester.pumpAndSettle();
    expect(find.text(ar.stepResumeWork), findsNothing);
    expect(find.text(ar.bookingChat), findsNothing);

    // Back over the request, which is closed.
    await tap(find.byType(BackButton));
    await tap(find.text(ar.requestGoneBack));
    await openTab(tester, ar.tabWallet);
    expect(find.text(ar.walletCommission), findsOneWidget);

    // The review
    app.reviews.reviews.add(
      Review(
        id: 'review-1',
        bookingId: 'b',
        providerId: 'user-1',
        ratings: const ReviewRatings(
          overall: 5,
          quality: 5,
          punctuality: 5,
          professionalism: 5,
        ),
        comment: 'شغل ممتاز',
        createdAt: app.now,
      ),
    );
    app.notifications.receive(notificationOf(NotificationType.reviewReceived));
    await tester.pumpAndSettle();
    await tap(find.byTooltip(ar.notificationsTitle));
    await tap(find.text(sharedAr.notificationReviewReceived));
    await tap(find.text(ar.replyWrite));
    await tester.enterText(field(ar.replyLabel), 'شكرًا لك');
    await tester.pump();
    await tap(find.widgetWithText(FilledButton, ar.replyPublish));
    await tap(find.widgetWithText(TextButton, ar.replyPublish));
    expect(app.reviews.reviews.single.reply, 'شكرًا لك');
  });
}
