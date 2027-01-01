import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

Review _review(String id, {String? reply}) => Review(
  id: id,
  bookingId: 'booking-$id',
  providerId: 'user-1',
  ratings: const ReviewRatings(
    overall: 4,
    quality: 5,
    punctuality: 3,
    professionalism: 4,
  ),
  comment: 'تعليق $id',
  reply: reply,
  createdAt: DateTime.utc(2026, 3, 1),
);

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  final publish = find.widgetWithText(FilledButton, ar.replyPublish);

  Future<void> openReviews(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) async {
    final l10n = lookupProviderLocalizations(locale);
    await app.pump(tester, locale: locale);
    await tester.pumpAndSettle();
    await openTab(tester, l10n.tabAccount);
    await tapInForm(tester, find.text(l10n.reviewsTitle));
  }

  testWidgets('a reply is published once, after a confirmation', (
    tester,
  ) async {
    app.reviews.reviews.add(_review('a'));
    await openReviews(tester);
    await tapInForm(tester, find.text(ar.replyWrite));
    expect(tester.widget<FilledButton>(publish).onPressed, isNull);
    await tester.enterText(field(ar.replyLabel), ' شكرًا ');
    await tapInForm(tester, publish);
    await tester.tap(find.text(ar.keep));
    await tester.pumpAndSettle();
    expect(app.reviews.reviews.single.reply, isNull);

    await tapInForm(tester, publish);
    await tester.tap(find.widgetWithText(TextButton, ar.replyPublish));
    await tester.pumpAndSettle();
    expect(app.reviews.reviews.single.reply, 'شكرًا');
    expect(find.text(ar.replyPublished), findsOneWidget);
    expect(find.text('شكرًا'), findsOneWidget);
    expect(find.text(ar.replyWrite), findsNothing);
  });

  testWidgets('a failure keeps the reply that was written', (tester) async {
    app.reviews.reviews.add(_review('a'));
    await openReviews(tester);
    await tapInForm(tester, find.text(ar.replyWrite));
    await tester.enterText(field(ar.replyLabel), 'شكرًا');
    app.reviews.failure = const DataFailure.noConnection();
    await tapInForm(tester, publish);
    await tester.tap(find.widgetWithText(TextButton, ar.replyPublish));
    await tester.pumpAndSettle();
    expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
    expect(find.text('شكرًا'), findsOneWidget);
  });

  testWidgets('a review with a reply cannot get another', (tester) async {
    app.reviews.reviews.add(_review('a', reply: 'شكرًا'));
    await openReviews(tester);
    expect(find.text('تعليق a'), findsOneWidget);
    expect(find.text(ar.replyWrite), findsNothing);
  });

  testWidgets('a new review appears with its notification', (tester) async {
    await openReviews(tester);
    expect(find.text(ar.reviewsEmptyHint), findsOneWidget);
    app.reviews.reviews.add(_review('a'));
    app.notifications.receive(notificationOf(NotificationType.reviewReceived));
    await tester.pumpAndSettle();
    expect(find.text('تعليق a'), findsOneWidget);
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('the screens fit a small phone in $locale', (tester) async {
      useSmallPhone(tester);
      final l10n = lookupProviderLocalizations(locale);
      app.reviews.reviews.add(_review('a'));
      await openReviews(tester, locale: locale);
      await tapInForm(tester, find.text(l10n.replyWrite));
      await tester.enterText(field(l10n.replyLabel), 'شكرًا');
      await tapInForm(
        tester,
        find.widgetWithText(FilledButton, l10n.replyPublish),
      );
      await tester.tap(find.widgetWithText(TextButton, l10n.replyPublish));
      await tester.pumpAndSettle();
      expect(app.reviews.reviews.single.reply, 'شكرًا');
    });
  }
}
