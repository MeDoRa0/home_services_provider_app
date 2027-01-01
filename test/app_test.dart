import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/main.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  group('login', () {
    testWidgets('the demo account opens the tabs, also after signing out', (
      tester,
    ) async {
      app.auth.isSignedIn = false;
      await app.pump(tester);
      final name = find.text(ar.appName);
      expect(name, findsOneWidget);
      expect(Directionality.of(tester.element(name)), TextDirection.rtl);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.text(sharedAr.tryDemo));
      await tester.pumpAndSettle();
      await openTab(tester, ar.tabAccount);
      expect(find.text('حسن'), findsOneWidget);
      expect(find.text('+201000000002'), findsOneWidget);

      await tester.tap(find.text(sharedAr.signOut));
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // The next account must not see the previous one or its tab.
      app.profiles.profile = const Profile(id: 'user-2', fullName: 'علي');
      app.account.profile = null;
      await tester.tap(find.text(sharedAr.tryDemo));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text(ar.detailsTitle), findsOneWidget);
      expect(find.text('علي'), findsOneWidget);
    });

    for (final language in ['ar', 'en']) {
      testWidgets('the app is called bytktmam pro in $language', (
        tester,
      ) async {
        app.auth.isSignedIn = false;
        await app.pump(tester, locale: Locale(language));
        expect(find.text('bytktmam pro'), findsOneWidget);
        expect(tester.widget<Title>(find.byType(Title)).title, 'bytktmam pro');
      });
    }
  });

  group('the status of the account decides the screen', () {
    testWidgets('no provider account: registration', (tester) async {
      app.account.profile = null;
      await app.pump(tester);
      await tester.pumpAndSettle();
      expect(find.text(ar.detailsTitle), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(SignOutButton), findsOneWidget);
    });

    testWidgets('pending: waiting, until a refresh after the approval', (
      tester,
    ) async {
      app.account.profile = providerWith(ProviderStatus.pending);
      await app.pump(tester);
      await tester.pumpAndSettle();
      expect(find.text(ar.pendingTitle), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      final refresh = find.text(ar.pendingRefresh);
      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(find.text(ar.pendingStill), findsOneWidget);
      ScaffoldMessenger.of(tester.element(refresh)).removeCurrentSnackBar();

      app.account
        ..profile = providerWith(ProviderStatus.verified)
        ..pending = Completer();
      await tester.tap(refresh);
      await tester.pump();
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);

      app.account.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text(ar.pendingStill), findsNothing);
    });

    testWidgets('pending: a failed refresh is explained, and stays', (
      tester,
    ) async {
      app.account.profile = providerWith(ProviderStatus.pending);
      await app.pump(tester);
      await tester.pumpAndSettle();
      app.account.failure = const DataFailure.noConnection();
      await tester.tap(find.text(ar.pendingRefresh));
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      expect(find.text(ar.pendingStill), findsNothing);
      expect(find.text(ar.pendingTitle), findsOneWidget);
    });

    testWidgets('rejected: the reason', (tester) async {
      app.account.profile = providerWith(
        ProviderStatus.rejected,
        rejectionReason: 'صورة البطاقة غير واضحة',
      );
      await app.pump(tester);
      await tester.pumpAndSettle();
      expect(find.text('صورة البطاقة غير واضحة'), findsOneWidget);
      expect(find.text(ar.rejectedEdit), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('verified: the four tabs', (tester) async {
      await app.pump(tester);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationDestination), findsNWidgets(4));
      for (final tab in [ar.tabBookings, ar.tabWallet, ar.tabRequests]) {
        await openTab(tester, tab);
        expect(find.widgetWithText(AppBar, tab), findsOneWidget);
      }
    });

    testWidgets('a failed load can be retried or signed out of', (
      tester,
    ) async {
      app.account.failure = const DataFailure.noConnection();
      await app.pump(tester);
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      expect(find.byType(SignOutButton), findsOneWidget);

      app.account
        ..failure = null
        ..pending = Completer();
      await tester.tap(find.text(sharedAr.retry));
      await tester.pump();
      expect(find.byType(LoadingView), findsOneWidget);
      app.account.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('every tab fits a small phone with large text in $locale', (
      tester,
    ) async {
      useSmallPhone(tester);
      final l10n = lookupProviderLocalizations(locale);
      await app.pump(tester, locale: locale);
      await tester.pumpAndSettle();
      for (final tab in [
        l10n.tabRequests,
        l10n.tabBookings,
        l10n.tabWallet,
        l10n.tabAccount,
      ]) {
        await openTab(tester, tab);
        expect(find.widgetWithText(AppBar, tab), findsOneWidget);
      }
    });
  }

  testWidgets('names the missing configuration values', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ProviderApp(
          config: AppConfig(supabaseUrl: '', supabasePublishableKey: ''),
        ),
      ),
    );

    expect(find.text('SUPABASE_URL'), findsOneWidget);
    expect(find.text('SUPABASE_PUBLISHABLE_KEY'), findsOneWidget);
  });
}
