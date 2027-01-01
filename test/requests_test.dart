import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  Future<void> openApp(WidgetTester tester) async {
    await app.pump(tester);
    await tester.pumpAndSettle();
  }

  Future<void> openRequest(WidgetTester tester, String id) async {
    await openApp(tester);
    await tester.tap(find.text('وصف $id'));
    await tester.pumpAndSettle();
    expect(find.text(ar.requestDetailsTitle), findsOneWidget);
  }

  final windowValue = ar.requestWindowValue(
    formatCairoDate(DateTime.utc(2026, 3, 1, 12), const Locale('ar')),
    formatCairoTime(DateTime.utc(2026, 3, 1, 12), const Locale('ar')),
    formatCairoTime(DateTime.utc(2026, 3, 1, 15), const Locale('ar')),
  );

  group('the list', () {
    testWidgets('shows the service, the area, and the time', (tester) async {
      addRequest(app, 'a');
      await openApp(tester);
      expect(find.text('سباكة'), findsOneWidget);
      expect(find.text('المعادي'), findsOneWidget);
      expect(find.text(windowValue), findsOneWidget);
      expect(find.text(ar.requestHasMyOffer), findsNothing);
    });

    testWidgets('marks a request that has my offer', (tester) async {
      app.requests.available = [
        AvailableRequest(
          id: 'a',
          customerName: 'منى',
          categoryId: plumbing.id,
          areaId: maadi.id,
          description: 'وصف a',
          windowStart: DateTime.utc(2026, 3, 1, 12),
          windowEnd: DateTime.utc(2026, 3, 1, 15),
          createdAt: DateTime.utc(2026, 3, 1, 8),
          hasMyOffer: true,
        ),
      ];
      await openApp(tester);
      expect(find.text(ar.requestHasMyOffer), findsOneWidget);
    });

    testWidgets('a new request appears with its notification', (tester) async {
      await openApp(tester);
      expect(find.text(ar.requestsEmpty), findsOneWidget);

      addRequest(app, 'a');
      app.notifications.receive(
        notificationOf(NotificationType.requestAvailable),
      );
      await tester.pumpAndSettle();
      expect(find.text('وصف a'), findsOneWidget);
    });

    testWidgets('is read again after the services change', (tester) async {
      await openApp(tester);
      await openTab(tester, ar.tabAccount);
      await tapInForm(tester, find.text(ar.profileEdit));
      addRequest(app, 'a', categoryId: painting.id);
      await tapInForm(tester, find.widgetWithText(FilterChip, 'نقاشة'));
      await tapInForm(tester, find.text(ar.profileSave));
      await openTab(tester, ar.tabRequests);
      expect(find.text('وصف a'), findsOneWidget);
    });

    testWidgets('can be retried, and pulled down to refresh', (tester) async {
      app.requests.failure = const DataFailure.noConnection();
      addRequest(app, 'a');
      await openApp(tester);
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      app.requests
        ..failure = null
        ..pending = Completer();
      await tester.tap(find.text(sharedAr.retry));
      await tester.pump();
      expect(find.byType(LoadingView), findsOneWidget);
      app.requests.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text('وصف a'), findsOneWidget);

      addRequest(app, 'b');
      await tester.fling(find.text('وصف a'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(find.text('وصف b'), findsOneWidget);
    });
  });

  group('the details', () {
    testWidgets('show the full address and the photos', (tester) async {
      addRequest(app, 'a', mediaPaths: ['user-9/1.jpg']);
      await openRequest(tester, 'a');
      expect(find.text('وصف a'), findsOneWidget);
      expect(find.text('منى'), findsOneWidget);
      expect(find.text(windowValue), findsOneWidget);
      expect(
        find.text('المعادي، شارع 9، عمارة 12، الدور 3، شقة 7، بجوار المترو'),
        findsOneWidget,
      );
      expect(tester.widget<PhotoGrid>(find.byType(PhotoGrid)).urls, [
        'https://example.com/user-9/1.jpg',
      ]);
      // This customer did not choose a point on the map.
      expect(find.text(ar.mapOpen), findsNothing);
    });

    testWidgets('open the pin in Google Maps', (tester) async {
      addRequest(app, 'a', pin: (lat: 29.96, lng: 31.25));
      await openRequest(tester, 'a');
      await tapInForm(tester, find.text(ar.mapOpen));
      final link = app.openedLinks.single;
      expect(
        '${link.origin}${link.path}',
        'https://www.google.com/maps/search/',
      );
      expect(link.queryParameters, {'api': '1', 'query': '29.96,31.25'});
      expect(find.text(ar.mapFailed), findsNothing);

      app.canOpenLinks = false;
      await tapInForm(tester, find.text(ar.mapOpen));
      expect(find.text(ar.mapFailed), findsOneWidget);
    });

    testWidgets('a request booked with another provider is explained, and '
        'leaves the list', (tester) async {
      addRequest(app, 'a');
      await openApp(tester);
      removeRequest(app, 'a');
      await tester.tap(find.text('وصف a'));
      await tester.pumpAndSettle();
      expect(find.text(ar.requestGone), findsOneWidget);
      expect(find.byType(ErrorView), findsNothing);

      await tester.tap(find.text(ar.requestGoneBack));
      await tester.pumpAndSettle();
      expect(find.text(ar.requestsEmpty), findsOneWidget);
    });

    testWidgets('a request that is booked while it is open is explained', (
      tester,
    ) async {
      addRequest(app, 'a');
      await openRequest(tester, 'a');
      removeRequest(app, 'a');
      app.notifications.receive(notificationOf(NotificationType.offerClosed));
      await tester.pumpAndSettle();
      expect(find.text(ar.requestGone), findsOneWidget);
      expect(find.text(ar.offerSend), findsNothing);
    });

    testWidgets('a request booked with me takes no more offers', (
      tester,
    ) async {
      addRequest(app, 'a', status: RequestStatus.booked);
      await openRequest(tester, 'a');
      expect(find.text(ar.requestBookedWithMe), findsOneWidget);
      expect(find.text(ar.offerSend), findsNothing);
    });

    testWidgets('a failed load can be retried', (tester) async {
      addRequest(app, 'a');
      await openApp(tester);
      app.requests.failure = const DataFailure.noConnection();
      await tester.tap(find.text('وصف a'));
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      app.requests.failure = null;
      await tester.tap(find.text(sharedAr.retry));
      await tester.pumpAndSettle();
      expect(find.text('منى'), findsOneWidget);
    });
  });

  group('the notifications', () {
    Future<void> openNotification(
      WidgetTester tester,
      AppNotification item,
      String text,
    ) async {
      app.notifications.receive(item);
      await openApp(tester);
      await tester.tap(find.byTooltip(ar.notificationsTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('every tab has the button with the unread count', (
      tester,
    ) async {
      app.notifications.receive(
        notificationOf(NotificationType.requestAvailable),
      );
      await openApp(tester);
      for (final tab in [
        ar.tabBookings,
        ar.tabWallet,
        ar.tabAccount,
        ar.tabRequests,
      ]) {
        await openTab(tester, tab);
        final button = find.byTooltip(ar.notificationsTitle);
        expect(button, findsOneWidget);
        expect(
          find.descendant(of: button, matching: find.text('1')),
          findsOneWidget,
        );
      }
    });

    testWidgets('a new request opens, and is no longer unread', (tester) async {
      addRequest(app, 'a');
      await openNotification(
        tester,
        notificationOf(
          NotificationType.requestAvailable,
          data: const {'request_id': 'a'},
        ),
        sharedAr.notificationRequestAvailable,
      );
      expect(find.text(ar.requestDetailsTitle), findsOneWidget);
      expect(find.text('وصف a'), findsOneWidget);
      expect(app.notifications.notifications.single.isRead, isTrue);
    });

    testWidgets('a closed offer leads to the list', (tester) async {
      await openNotification(
        tester,
        notificationOf(
          NotificationType.offerClosed,
          data: const {'request_id': 'a'},
        ),
        sharedAr.notificationOfferClosed,
      );
      await tester.tap(find.text(ar.requestGoneBack));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, ar.tabRequests), findsOneWidget);
    });

    testWidgets('the debt limit opens the wallet', (tester) async {
      await openNotification(
        tester,
        notificationOf(NotificationType.debtLimitReached),
        sharedAr.notificationDebtLimitReached,
      );
      expect(find.widgetWithText(AppBar, ar.tabWallet), findsOneWidget);
    });
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('the screens fit a small phone in $locale', (tester) async {
      useSmallPhone(tester);
      final l10n = lookupProviderLocalizations(locale);
      addRequest(
        app,
        'a',
        pin: (lat: 29.96, lng: 31.25),
        mediaPaths: ['user-9/1.jpg'],
      );
      app.wallet.wallet = const Wallet(
        debtPiasters: 5000,
        limitPiasters: 5000,
        isBlocked: true,
      );
      await app.pump(tester, locale: locale);
      await tester.pumpAndSettle();
      await tester.tap(find.text('وصف a'));
      await tester.pumpAndSettle();
      // The last items are only built once they are near the screen.
      await tester.scrollUntilVisible(
        find.text(l10n.offerBlockedWallet),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tapInForm(tester, find.text(l10n.offerBlockedWallet));
      expect(find.widgetWithText(AppBar, l10n.tabWallet), findsOneWidget);
    });
  }
}
