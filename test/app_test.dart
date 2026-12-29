import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider_app/main.dart';
import 'package:shared/shared.dart';
import 'package:shared/testing.dart';

void main() {
  testWidgets('signs in with the provider demo account and out again', (
    tester,
  ) async {
    final auth = FakeAuthRepository(accounts: {'+201000000002': '123456'});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(auth)],
        child: const ProviderApp(
          config: AppConfig(
            supabaseUrl: 'https://example.supabase.co',
            supabasePublishableKey: 'key',
            demoCustomerPhone: '+201000000001',
            demoProviderPhone: '+201000000002',
            demoOtp: '123456',
          ),
        ),
      ),
    );

    final name = find.text('بيتك تمام - فني');
    expect(name, findsOneWidget);
    expect(Directionality.of(tester.element(name)), TextDirection.rtl);
    expect(find.byType(LanguageToggle), findsOneWidget);
    expect(find.byType(SignOutButton), findsNothing);

    await tester.tap(find.text('جرّب الآن'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsNothing);
    expect(name, findsOneWidget);

    await tester.tap(find.byTooltip('تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
  });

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
