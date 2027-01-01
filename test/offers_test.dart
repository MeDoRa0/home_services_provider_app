import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:provider_app/domain/use_cases/arrival_times.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

/// 3 PM in Cairo, inside the window of `addRequest`.
final _arrival = DateTime.utc(2026, 3, 1, 13);

const _blocked = Wallet(
  debtPiasters: 5200,
  limitPiasters: 5000,
  isBlocked: true,
);

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  final send = find.widgetWithText(FilledButton, ar.offerSend);
  final arrivalField = find.byType(DropdownButtonFormField<DateTime>);

  Future<void> openRequest(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) async {
    await app.pump(tester, locale: locale);
    await tester.pumpAndSettle();
    await tester.tap(find.text('وصف a'));
    await tester.pumpAndSettle();
  }

  Future<void> openForm(WidgetTester tester) async {
    await openRequest(tester);
    await tapInForm(tester, send);
    expect(find.widgetWithText(AppBar, ar.offerSend), findsOneWidget);
  }

  Future<void> chooseArrival(
    WidgetTester tester,
    DateTime time, {
    Locale locale = const Locale('ar'),
  }) async {
    await tapInForm(tester, arrivalField);
    await tester.tap(find.text(formatCairoTime(time, locale)).last);
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(WidgetTester tester) async {
    await tester.enterText(field(ar.offerPrice), '450');
    await tester.enterText(field(ar.offerFee), '50');
    await chooseArrival(tester, _arrival);
  }

  test('the arrival times are later than now, and before the end', () {
    final request = addRequest(app, 'a').request;
    final all = arrivalTimes(request, app.now);
    expect(all.first, request.windowStart);
    expect(all.last, DateTime.utc(2026, 3, 1, 14, 45));
    expect(arrivalTimes(request, DateTime.utc(2026, 3, 1, 14, 30)), [
      DateTime.utc(2026, 3, 1, 14, 45),
    ]);
    expect(arrivalTimes(request, request.windowEnd), isEmpty);
  });

  group('sending', () {
    testWidgets('an offer shows it on the request', (tester) async {
      addRequest(app, 'a');
      await openForm(tester);
      await fillForm(tester);
      await tester.enterText(field(ar.offerDeposit), '١٠٠.٥');
      await tapInForm(tester, send);

      final offer = app.offers.own.single;
      expect(offer.requestId, 'a');
      expect(offer.terms.pricePiasters, 45000);
      expect(offer.terms.arrivalAt, _arrival);
      expect(offer.terms.depositPiasters, 10050);
      expect(offer.cancellationFeePiasters, 5000);
      expect(find.text(ar.offerSent), findsOneWidget);
      expect(find.text(ar.requestDetailsTitle), findsOneWidget);
      expect(find.text(ar.offerMine), findsOneWidget);
      expect(send, findsNothing);
    });

    testWidgets('no deposit and no fee are zero', (tester) async {
      addRequest(app, 'a');
      await openForm(tester);
      await fillForm(tester);
      await tester.enterText(field(ar.offerFee), '0');
      await tapInForm(tester, send);
      expect(app.offers.own.single.terms.depositPiasters, 0);
      expect(app.offers.own.single.cancellationFeePiasters, 0);
    });

    testWidgets('needs a price, an arrival time, and a fee', (tester) async {
      addRequest(app, 'a');
      await openForm(tester);
      await tapInForm(tester, send);
      expect(find.text(ar.offerPriceInvalid), findsOneWidget);
      expect(find.text(ar.offerArrivalRequired), findsOneWidget);
      expect(find.text(ar.offerFeeInvalid), findsOneWidget);

      await tester.enterText(field(ar.offerPrice), '0');
      await tester.pump();
      expect(find.text(ar.offerPriceInvalid), findsOneWidget);
      await fillForm(tester);
      expect(find.text(ar.offerPriceInvalid), findsNothing);
      expect(find.text(ar.offerArrivalRequired), findsNothing);
      expect(find.text(ar.offerFeeInvalid), findsNothing);
      expect(app.offers.own, isEmpty);
    });

    testWidgets('the fee and the deposit are at most the price', (
      tester,
    ) async {
      addRequest(app, 'a');
      await openForm(tester);
      await fillForm(tester);
      await tester.enterText(field(ar.offerFee), '450.01');
      await tester.enterText(field(ar.offerDeposit), '451');
      await tapInForm(tester, send);
      expect(find.text(ar.offerFeeAbovePrice), findsOneWidget);
      expect(find.text(ar.offerDepositAbovePrice), findsOneWidget);
      expect(app.offers.own, isEmpty);

      await tester.enterText(field(ar.offerFee), '450');
      await tester.enterText(field(ar.offerDeposit), '450');
      await tapInForm(tester, send);
      expect(app.offers.own, hasLength(1));
    });

    testWidgets('is sent once, and a failure keeps the form', (tester) async {
      addRequest(app, 'a');
      await openForm(tester);
      await fillForm(tester);
      app.offers.pending = Completer();
      await tester.ensureVisible(send);
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pump();
      expect(tester.widget<FilledButton>(send).onPressed, isNull);

      app.offers
        ..submitFailure = const DataFailure.noConnection()
        ..pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      expect(find.text('450'), findsOneWidget);

      app.offers.submitFailure = null;
      await tapInForm(tester, send);
      expect(app.offers.own.single.terms.arrivalAt, _arrival);
    });

    for (final (code, message) in [
      ('PROVIDER_TIME_CONFLICT', ar.offerTimeConflict),
      ('OUTSIDE_WINDOW', sharedAr.errorOutsideWindow),
      ('ARRIVAL_PASSED', ar.offerArrivalPassed),
    ]) {
      testWidgets('$code is explained until another time is chosen', (
        tester,
      ) async {
        addRequest(app, 'a');
        await openForm(tester);
        await fillForm(tester);
        app.offers.submitFailure = DataFailure(code);
        await tapInForm(tester, send);
        expect(find.text(message), findsOneWidget);

        app.offers.submitFailure = null;
        final later = _arrival.add(const Duration(hours: 1));
        await chooseArrival(tester, later);
        expect(find.text(message), findsNothing);
        await tapInForm(tester, send);
        expect(app.offers.own.single.terms.arrivalAt, later);
      });
    }

    testWidgets('a time that passed on the open form can no longer be chosen', (
      tester,
    ) async {
      addRequest(app, 'a');
      await openForm(tester);
      await fillForm(tester);
      app
        ..now = _arrival
        ..offers.submitFailure = const DataFailure('ARRIVAL_PASSED');
      await tapInForm(tester, send);
      expect(find.text(ar.offerArrivalPassed), findsOneWidget);
      await tapInForm(tester, arrivalField);
      final passed = formatCairoTime(_arrival, const Locale('ar'));
      expect(find.text(passed), findsNothing);
    });

    testWidgets('a request booked meanwhile is explained', (tester) async {
      addRequest(app, 'a');
      await openForm(tester);
      await fillForm(tester);
      removeRequest(app, 'a');
      app.offers.submitFailure = const DataFailure('REQUEST_NOT_OPEN');
      await tapInForm(tester, send);
      expect(find.text(ar.requestGone), findsOneWidget);
      await tester.tap(find.text(ar.requestGoneBack));
      await tester.pumpAndSettle();
      expect(find.text(ar.requestsEmpty), findsOneWidget);
    });

    testWidgets('an offer whose answer was lost is shown on the request', (
      tester,
    ) async {
      addRequest(app, 'a');
      await openForm(tester);
      await fillForm(tester);
      await app.offers.submit(
        'a',
        Terms(pricePiasters: 45000, arrivalAt: _arrival),
        cancellationFeePiasters: 5000,
      );
      await tapInForm(tester, send);
      expect(find.text(ar.offerMine), findsOneWidget);
      expect(app.offers.own, hasLength(1));
    });

    testWidgets('a window that is over has no times', (tester) async {
      addRequest(app, 'a');
      app.now = DateTime.utc(2026, 3, 1, 15);
      await openForm(tester);
      expect(find.text(ar.offerNoTimes), findsOneWidget);
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
    });
  });

  group('a debt at the limit', () {
    testWidgets('replaces the button with the reason and the wallet', (
      tester,
    ) async {
      addRequest(app, 'a');
      app.wallet.wallet = _blocked;
      await openRequest(tester);
      expect(find.text('وصف a'), findsOneWidget);
      expect(send, findsNothing);
      expect(
        find.text(ar.offerBlockedReason('52 ج.م', '50 ج.م')),
        findsOneWidget,
      );
      await tapInForm(tester, find.text(ar.offerBlockedWallet));
      expect(find.widgetWithText(AppBar, ar.tabWallet), findsOneWidget);
    });

    testWidgets('that was reached meanwhile closes the form', (tester) async {
      addRequest(app, 'a');
      await openForm(tester);
      await fillForm(tester);
      app.wallet.wallet = _blocked;
      app.offers.submitFailure = const DataFailure('PROVIDER_BLOCKED');
      await tapInForm(tester, send);
      expect(find.text(ar.offerBlockedTitle), findsOneWidget);
      expect(send, findsNothing);
    });
  });

  testWidgets('a withdrawn offer can be replaced', (tester) async {
    addRequest(app, 'a');
    await app.offers.submit(
      'a',
      Terms(pricePiasters: 45000, arrivalAt: _arrival),
      cancellationFeePiasters: 0,
    );
    await openRequest(tester);
    expect(find.text(ar.offerMine), findsOneWidget);

    await app.offers.withdraw('offer-1');
    app.offers.notifyChange();
    await tester.pumpAndSettle();
    expect(find.text(ar.offerMine), findsNothing);
    expect(send, findsOneWidget);
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('the form fits a small phone in $locale', (tester) async {
      useSmallPhone(tester);
      final l10n = lookupProviderLocalizations(locale);
      final send = find.widgetWithText(FilledButton, l10n.offerSend);
      addRequest(app, 'a');
      await openRequest(tester, locale: locale);
      await tester.scrollUntilVisible(
        send,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tapInForm(tester, send);
      // With every error on the screen.
      await tapInForm(tester, send);
      await tester.enterText(field(l10n.offerPrice), '450');
      await tester.enterText(field(l10n.offerFee), '50');
      await chooseArrival(tester, _arrival, locale: locale);
      await tapInForm(tester, send);
      expect(app.offers.own, hasLength(1));
    });
  }
}
