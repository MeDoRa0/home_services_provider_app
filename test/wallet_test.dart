import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

const _blocked = Wallet(
  debtPiasters: 5200,
  limitPiasters: 5000,
  isBlocked: true,
);

final _commission = WalletEntry(
  id: 'entry-1',
  kind: WalletEntryKind.commission,
  amountPiasters: 5200,
  createdAt: DateTime.utc(2026, 3, 1, 8),
);

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  final settle = find.widgetWithText(FilledButton, ar.walletSettle);

  Future<void> openWallet(WidgetTester tester) async {
    await app.pump(tester);
    await tester.pumpAndSettle();
    await openTab(tester, ar.tabWallet);
  }

  double? bar(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
      .value;

  testWidgets('shows the debt within its limit, and the history', (
    tester,
  ) async {
    app.wallet
      ..wallet = const Wallet(
        debtPiasters: 3300,
        limitPiasters: 5000,
        isBlocked: false,
      )
      ..entries = [_commission];
    await openWallet(tester);
    expect(find.text('33 ج.م'), findsOneWidget);
    expect(find.text(ar.walletLimit('50 ج.م')), findsOneWidget);
    expect(bar(tester), closeTo(0.66, 0.001));
    expect(find.text(ar.walletBlocked), findsNothing);
    expect(find.text(ar.walletCommission), findsOneWidget);
  });

  testWidgets('no debt needs no settlement', (tester) async {
    await openWallet(tester);
    expect(bar(tester), 0);
    expect(tester.widget<FilledButton>(settle).onPressed, isNull);
    expect(find.text(ar.walletEntriesEmpty), findsOneWidget);
  });

  testWidgets('a commission appears once a booking is completed', (
    tester,
  ) async {
    await openWallet(tester);
    app.wallet
      ..wallet = _blocked
      ..entries = [_commission];
    setBooking(app, BookingStatus.completed);
    await tester.pumpAndSettle();
    expect(find.text(ar.walletCommission), findsOneWidget);
    expect(find.text(ar.walletBlocked), findsOneWidget);
    expect(bar(tester), 1);
  });

  testWidgets('the settlement brings the offer button back', (tester) async {
    addRequest(app, 'a');
    app.wallet
      ..wallet = _blocked
      ..entries = [_commission];
    await app.pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('وصف a'));
    await tester.pumpAndSettle();
    expect(find.text(ar.offerSend), findsNothing);
    await tapInForm(tester, find.text(ar.offerBlockedWallet));

    app.wallet.pending = Completer();
    await tester.tap(settle);
    await tester.pump();
    expect(tester.widget<FilledButton>(settle).onPressed, isNull);
    app.wallet.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.text(ar.walletSettled), findsOneWidget);
    expect(find.text(ar.walletBlocked), findsNothing);
    // The button, and the new entry.
    expect(find.text(ar.walletSettlement), findsNWidgets(2));

    await openTab(tester, ar.tabRequests);
    await tester.tap(find.text('وصف a'));
    await tester.pumpAndSettle();
    expect(find.text(ar.offerSend), findsOneWidget);
  });

  testWidgets('errors are explained', (tester) async {
    app.wallet.failure = const DataFailure.noConnection();
    await openWallet(tester);
    expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
    app.wallet
      ..failure = null
      ..wallet = _blocked;
    await tester.tap(find.text(sharedAr.retry));
    await tester.pumpAndSettle();
    app.wallet.failure = const DataFailure.noConnection();
    await tester.tap(settle);
    await tester.pumpAndSettle();
    expect(find.text(sharedAr.errorNoConnection), findsWidgets);
    expect(find.text(ar.walletSettled), findsNothing);
    expect(find.text(ar.walletBlocked), findsOneWidget);
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('fits a small phone in $locale', (tester) async {
      useSmallPhone(tester);
      final l10n = lookupProviderLocalizations(locale);
      app.wallet
        ..wallet = _blocked
        ..entries = [_commission];
      await app.pump(tester, locale: locale);
      await tester.pumpAndSettle();
      await openTab(tester, l10n.tabWallet);
      await tester.scrollUntilVisible(
        find.text(l10n.walletCommission),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(l10n.walletCommission), findsOneWidget);
    });
  }
}
