import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  final accept = find.widgetWithText(FilledButton, ar.negotiationAccept);

  Future<void> openOffers(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) async {
    await app.pump(tester, locale: locale);
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(lookupProviderLocalizations(locale).offersTitle),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the negotiation of an offer on the request `a`.
  Future<void> openNegotiation(
    WidgetTester tester,
    List<Proposal> proposals, {
    NegotiationStatus status = NegotiationStatus.active,
  }) async {
    addRequest(app, 'a');
    addOffer(app);
    setNegotiation(app, status: status, proposals: proposals);
    await openOffers(tester);
    final isMyTurn =
        status == NegotiationStatus.active && !proposals.last.isMine;
    await tapInForm(
      tester,
      find.text(isMyTurn ? ar.negotiationAnswer : ar.negotiationOpen),
    );
    expect(find.widgetWithText(AppBar, ar.negotiationTitle), findsOneWidget);
  }

  group('my offers', () {
    testWidgets('are empty at first', (tester) async {
      await openOffers(tester);
      expect(find.text(ar.offersEmpty), findsOneWidget);
    });

    for (final (status, label) in [
      (OfferStatus.active, ar.offerStatusActive),
      (OfferStatus.accepted, ar.offerStatusAccepted),
      (OfferStatus.withdrawn, ar.offerStatusWithdrawn),
      (OfferStatus.closed, ar.offerStatusClosed),
    ]) {
      final isActive = status == OfferStatus.active;
      testWidgets('one that is ${status.name} '
          '${isActive ? 'can' : 'cannot'} be withdrawn', (tester) async {
        addOffer(app, status: status);
        await openOffers(tester);
        expect(find.text(label), findsOneWidget);
        expect(
          find.text(ar.offerWithdraw),
          isActive ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('are withdrawn after a confirmation', (tester) async {
      addOffer(app);
      await openOffers(tester);
      await tapInForm(tester, find.text(ar.offerWithdraw));
      await tester.tap(find.text(ar.keep));
      await tester.pumpAndSettle();
      expect(app.offers.own.single.status, OfferStatus.active);

      await tapInForm(tester, find.text(ar.offerWithdraw));
      await tester.tap(find.text(ar.offerWithdraw).last);
      await tester.pumpAndSettle();
      expect(app.offers.own.single.status, OfferStatus.withdrawn);
      expect(find.text(ar.offerStatusWithdrawn), findsOneWidget);
    });

    testWidgets('one in a negotiation cannot be withdrawn', (tester) async {
      addOffer(app);
      setNegotiation(app, proposals: [proposalOf(1, isMine: true)]);
      await openOffers(tester);
      expect(find.text(ar.offerStatusNegotiating), findsOneWidget);
      expect(find.text(ar.offerWithdraw), findsNothing);
    });

    testWidgets('one that is booked opens its booking', (tester) async {
      addRequest(app, 'a', status: RequestStatus.booked);
      addOffer(app, status: OfferStatus.accepted);
      setBooking(app, BookingStatus.confirmed);
      await openOffers(tester);
      await tester.tap(find.text(ar.offerStatusAccepted));
      await tester.pumpAndSettle();
      expect(find.text(ar.stepStartTrip), findsOneWidget);
    });

    testWidgets('can be retried after an error', (tester) async {
      addOffer(app);
      app.negotiations.failure = const DataFailure.noConnection();
      await openOffers(tester);
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      app.negotiations.failure = null;
      await tester.tap(find.text(sharedAr.retry));
      await tester.pumpAndSettle();
      expect(find.text(ar.offerStatusActive), findsOneWidget);
    });
  });

  group('the terms', () {
    testWidgets('my own proposal cannot be accepted', (tester) async {
      await openNegotiation(tester, [proposalOf(1, isMine: true)]);
      expect(find.text(sharedAr.proposalMine), findsOneWidget);
      expect(find.text(ar.negotiationWaiting), findsOneWidget);
      expect(accept, findsNothing);
    });

    testWidgets('a new proposal of the customer appears at once, and can be '
        'accepted', (tester) async {
      final offer = proposalOf(1, isMine: true);
      await openNegotiation(tester, [offer]);
      setNegotiation(
        app,
        proposals: [offer, proposalOf(2, isMine: false, price: 40000)],
      );
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.proposalFrom('منى')), findsOneWidget);
      expect(find.text('400 ج.م'), findsOneWidget);

      await tapInForm(tester, accept);
      expect(
        app.negotiations.negotiations.single.status,
        NegotiationStatus.agreed,
      );
      expect(find.text(ar.negotiationAgreed), findsOneWidget);
      expect(accept, findsNothing);
    });

    testWidgets('accepting is sent once, and changed terms are explained', (
      tester,
    ) async {
      await openNegotiation(tester, [proposalOf(1, isMine: false)]);
      app.negotiations.pending = Completer();
      await tester.tap(accept);
      await tester.pump();
      expect(tester.widget<FilledButton>(accept).onPressed, isNull);

      // The customer proposed again meanwhile.
      setNegotiation(
        app,
        proposals: [
          proposalOf(1, isMine: false),
          proposalOf(2, isMine: false, price: 30000),
        ],
      );
      app.negotiations.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorTermsChanged), findsOneWidget);
      expect(find.text('300 ج.م'), findsOneWidget);
      expect(tester.widget<FilledButton>(accept).onPressed, isNotNull);
    });

    testWidgets('a conflict with another booking speaks to the provider', (
      tester,
    ) async {
      await openNegotiation(tester, [proposalOf(1, isMine: false)]);
      app.negotiations.failure = const DataFailure('PROVIDER_TIME_CONFLICT');
      await tapInForm(tester, accept);
      expect(find.text(ar.offerTimeConflict), findsOneWidget);
    });

    testWidgets('other terms start from the latest', (tester) async {
      await openNegotiation(tester, [proposalOf(1, isMine: false)]);
      await tapInForm(tester, find.text(ar.proposeOther));
      expect(find.text('450'), findsOneWidget);
      // The fee of the offer does not change.
      expect(field(ar.offerFee), findsNothing);

      final send = find.text(ar.proposeSend);
      await tester.enterText(field(ar.offerPrice), '49.99');
      await tapInForm(tester, send);
      expect(find.text(ar.proposePriceBelowFee('50 ج.م')), findsOneWidget);

      await tester.enterText(field(ar.offerPrice), '420.5');
      await tester.enterText(field(ar.offerDeposit), '100');
      await tapInForm(tester, send);
      final latest = app.negotiations.negotiations.single.latest;
      expect(latest.version, 2);
      expect(latest.terms.pricePiasters, 42050);
      expect(latest.terms.arrivalAt, offerTerms.arrivalAt);
      expect(latest.terms.depositPiasters, 10000);
      expect(find.text(ar.proposeSent), findsOneWidget);
      expect(find.text(ar.negotiationWaiting), findsOneWidget);
    });

    testWidgets('ending asks first, and leaves the offer', (tester) async {
      await openNegotiation(tester, [proposalOf(1, isMine: true)]);
      await tapInForm(tester, find.text(ar.negotiationEnd));
      expect(find.text(ar.negotiationEndHint), findsOneWidget);
      await tester.tap(find.text(ar.negotiationEnd).last);
      await tester.pumpAndSettle();
      expect(find.text(ar.negotiationEnded), findsOneWidget);

      await tester.tap(find.text(ar.keep));
      await tester.pumpAndSettle();
      expect(find.text(ar.offerStatusActive), findsOneWidget);
      expect(find.text(ar.offerWithdraw), findsOneWidget);
    });
  });

  group('the chat', () {
    testWidgets('sends texts and photos, and keeps a draft', (tester) async {
      app.photos.gallery = image.encodeJpg(image.Image(width: 4, height: 4));
      await openNegotiation(tester, [proposalOf(1, isMine: true)]);
      await tester.tap(find.text(ar.chatTitle));
      await tester.pumpAndSettle();
      app.chat.receive('أهلًا');
      await tester.pumpAndSettle();
      expect(find.text('أهلًا'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'مسودة');
      await tester.tap(find.text(ar.negotiationTerms));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.chatTitle));
      await tester.pumpAndSettle();
      expect(find.text('مسودة'), findsOneWidget);
      await tester.tap(find.byTooltip(sharedAr.chatSend));
      await tester.pumpAndSettle();
      expect(app.chat.messages.first.body, 'مسودة');

      await tester.tap(find.byTooltip(sharedAr.chatAddImage));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.photoFromGallery));
      await tester.pumpAndSettle();
      expect(app.chat.sentImage, app.photos.gallery);
    });
  });

  group('a confirmed booking', () {
    final confirmed = [proposalOf(1, isMine: false)];

    void confirm() {
      setBooking(app, BookingStatus.confirmed);
      setNegotiation(
        app,
        status: NegotiationStatus.confirmed,
        proposals: confirmed,
      );
    }

    testWidgets('replaces the open negotiation', (tester) async {
      await openNegotiation(
        tester,
        confirmed,
        status: NegotiationStatus.agreed,
      );
      expect(find.text(ar.negotiationAgreed), findsOneWidget);
      confirm();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, ar.bookingTitle), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(ar.offersTitle), findsOneWidget);
    });

    testWidgets('a message about it opens its chat, above the booking', (
      tester,
    ) async {
      addRequest(app, 'a', status: RequestStatus.booked);
      confirm();
      app.notifications.receive(
        notificationOf(
          NotificationType.messageReceived,
          data: const {'request_id': 'a', 'negotiation_id': 'n'},
        ),
      );
      await app.pump(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(ar.notificationsTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(sharedAr.notificationMessageReceived));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, ar.chatTitle), findsOneWidget);
      expect(find.byType(ChatView), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, ar.bookingTitle), findsOneWidget);
    });
  });

  testWidgets('the notification of a proposal opens the negotiation', (
    tester,
  ) async {
    setNegotiation(app, proposals: [proposalOf(1, isMine: false)]);
    app.notifications.receive(
      notificationOf(
        NotificationType.proposalReceived,
        data: const {'request_id': 'a', 'negotiation_id': 'n'},
      ),
    );
    await app.pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(ar.notificationsTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(sharedAr.notificationProposalReceived));
    await tester.pumpAndSettle();
    expect(accept, findsOneWidget);
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('the screens fit a small phone in $locale', (tester) async {
      useSmallPhone(tester);
      final l10n = lookupProviderLocalizations(locale);
      addRequest(app, 'a');
      addOffer(app);
      setNegotiation(
        app,
        proposals: [proposalOf(1, isMine: true), proposalOf(2, isMine: false)],
      );
      await openOffers(tester, locale: locale);
      await tapInForm(tester, find.text(l10n.negotiationAnswer));
      await tapInForm(tester, find.text(l10n.negotiationAccept));
      await tester.scrollUntilVisible(
        find.text(l10n.proposeOther),
        200,
        scrollable: find
            .descendant(
              of: find.byType(RefreshIndicator).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tapInForm(tester, find.text(l10n.proposeOther));
      await tapInForm(tester, find.text(l10n.proposeSend));
      expect(app.negotiations.negotiations.single.latest.version, 3);
    });
  }
}
