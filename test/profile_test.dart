import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

final _photo = image.encodeJpg(image.Image(width: 4, height: 4));

List<PortfolioImage> _images(int count) => [
  for (var i = 1; i <= count; i++)
    PortfolioImage(id: 'image-$i', path: 'user-1/$i.jpg'),
];

const _details = ProviderDetails(
  id: 'user-1',
  fullName: 'حسن',
  bio: 'سباك بخبرة 10 سنوات',
  categories: [plumbing],
  areas: [maadi, zamalek],
  rating: 4.5,
  reviewsCount: 1,
  completedCount: 3,
  portfolio: [PortfolioImage(id: 'image-1', path: 'user-1/1.jpg')],
);

final _review = Review(
  id: 'review-1',
  bookingId: 'booking-1',
  providerId: 'user-1',
  ratings: const ReviewRatings(
    overall: 4,
    quality: 5,
    punctuality: 3,
    professionalism: 4,
  ),
  comment: 'شغل ممتاز',
  reply: 'شكرًا لك',
  createdAt: DateTime.utc(2026, 3, 1),
);

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  Future<void> open(
    WidgetTester tester,
    String title, {
    Locale locale = const Locale('ar'),
  }) async {
    await app.pump(tester, locale: locale);
    await tester.pumpAndSettle();
    await openTab(tester, lookupProviderLocalizations(locale).tabAccount);
    await tapInForm(tester, find.text(title));
    expect(find.widgetWithText(AppBar, title), findsOneWidget);
  }

  Finder chip(CatalogItem item) => find.widgetWithText(FilterChip, item.nameAr);

  group('editing the profile', () {
    final save = find.text(ar.profileSave);

    testWidgets('saves the bio, the services, and the areas', (tester) async {
      await open(tester, ar.profileEdit);
      expect(tester.widget<FilterChip>(chip(plumbing)).selected, isTrue);
      expect(tester.widget<FilterChip>(chip(painting)).selected, isFalse);
      await tester.enterText(field(ar.bioLabel), ' نقاش ');
      await tapInForm(tester, chip(plumbing));
      await tapInForm(tester, chip(painting));
      await tapInForm(tester, chip(zamalek));
      await tapInForm(tester, save);

      expect(find.text(ar.profileSaved), findsOneWidget);
      expect(find.widgetWithText(AppBar, ar.tabAccount), findsOneWidget);
      final saved = app.account.profile!;
      expect(saved.bio, 'نقاش');
      expect(saved.categoryIds, [painting.id]);
      expect(saved.areaIds, [maadi.id, zamalek.id]);

      // Opened again, it starts with the new values.
      await tapInForm(tester, find.text(ar.profileEdit));
      expect(find.text('نقاش'), findsOneWidget);
      expect(tester.widget<FilterChip>(chip(painting)).selected, isTrue);
    });

    testWidgets('needs a bio, a service, and an area', (tester) async {
      await open(tester, ar.profileEdit);
      await tester.enterText(field(ar.bioLabel), ' ');
      await tapInForm(tester, chip(plumbing));
      await tapInForm(tester, chip(maadi));
      await tapInForm(tester, save);
      expect(find.text(ar.bioRequired), findsOneWidget);
      await tester.enterText(field(ar.bioLabel), 'سباك');
      await tester.pump();
      expect(find.text(ar.categoriesRequired), findsOneWidget);
      await tapInForm(tester, chip(plumbing));
      expect(find.text(ar.areasRequired), findsOneWidget);
      expect(app.account.profile!.areaIds, [maadi.id]);
    });

    testWidgets('is sent once, and a failure keeps the form', (tester) async {
      await open(tester, ar.profileEdit);
      await tester.enterText(field(ar.bioLabel), 'نقاش');
      app.account.pending = Completer();
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pump();
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(tester.widget<FilterChip>(chip(plumbing)).onSelected, isNull);

      app.account
        ..failure = const DataFailure.noConnection()
        ..pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      expect(find.text('نقاش'), findsOneWidget);
    });
  });

  group('the portfolio', () {
    final add = find.text(ar.portfolioAdd);
    final delete = find.byTooltip(ar.portfolioDelete);

    Future<void> addFromGallery(WidgetTester tester) async {
      await tapInForm(tester, add);
      await tester.tap(find.text(ar.photoFromGallery));
      await tester.pumpAndSettle();
    }

    testWidgets('counts the photos, and stops at the limit', (tester) async {
      app.photos.gallery = _photo;
      app.account.portfolio.addAll(_images(4));
      await open(tester, ar.portfolioTitle);
      expect(find.text(ar.portfolioCount(4, 6)), findsOneWidget);
      await addFromGallery(tester);
      expect(find.text(ar.portfolioCount(5, 6)), findsOneWidget);
      expect(find.text(ar.portfolioFull), findsNothing);
      await addFromGallery(tester);

      expect(find.text(ar.portfolioCount(6, 6)), findsOneWidget);
      expect(find.text(ar.portfolioFull), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('a photo over the limit from another device is explained', (
      tester,
    ) async {
      app.photos.gallery = _photo;
      app.account.portfolio.addAll(_images(5));
      await open(tester, ar.portfolioTitle);
      app.account.portfolio.add(
        const PortfolioImage(id: 'image-6', path: 'user-1/6.jpg'),
      );
      await addFromGallery(tester);
      expect(find.text(sharedAr.errorLimitReached), findsOneWidget);
      expect(find.text(ar.portfolioCount(6, 6)), findsOneWidget);
      expect(app.account.portfolio, hasLength(6));
    });

    testWidgets('a photo is deleted only after a confirmation', (tester) async {
      app.account.portfolio.addAll(_images(2));
      await open(tester, ar.portfolioTitle);
      await tapInForm(tester, delete.first);
      await tester.tap(find.text(ar.keep));
      await tester.pumpAndSettle();
      expect(app.account.portfolio, hasLength(2));

      await tapInForm(tester, delete.first);
      await tester.tap(find.text(ar.portfolioDeleteConfirm));
      await tester.pumpAndSettle();
      expect(app.account.portfolio.single.id, 'image-2');
      expect(find.text(ar.portfolioCount(1, 6)), findsOneWidget);
    });

    testWidgets('cancelling the choice adds nothing', (tester) async {
      await open(tester, ar.portfolioTitle);
      expect(find.text(ar.portfolioEmpty), findsOneWidget);
      await addFromGallery(tester);
      expect(find.text(ar.portfolioCount(0, 6)), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNotNull);
    });
  });

  group('the preview', () {
    testWidgets('shows what customers see', (tester) async {
      app.directory.providers = [_details];
      app.reviews.reviews.add(_review);
      await open(tester, ar.previewTitle);
      expect(find.text(_details.bio), findsOneWidget);
      expect(find.text('الزمالك، المعادي'), findsOneWidget);
      expect(find.text('3 طلبات مكتملة'), findsOneWidget);
      expect(tester.widget<PhotoGrid>(find.byType(PhotoGrid)).urls, [
        'https://example.com/user-1/1.jpg',
      ]);
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('شغل ممتاز'), findsOneWidget);
      expect(find.text('شكرًا لك'), findsOneWidget);
    });

    testWidgets('can be retried after an error', (tester) async {
      app.directory.failure = const DataFailure.noConnection();
      await open(tester, ar.previewTitle);
      expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
      app.directory
        ..failure = null
        ..providers = [_details];
      await tester.tap(find.text(sharedAr.retry));
      await tester.pumpAndSettle();
      expect(find.text(_details.bio), findsOneWidget);
    });
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('the screens fit a small phone in $locale', (tester) async {
      useSmallPhone(tester);
      app.account.portfolio.addAll(_images(6));
      app.directory.providers = [_details];
      app.reviews.reviews.add(_review);
      final l10n = lookupProviderLocalizations(locale);
      await open(tester, l10n.profileEdit, locale: locale);
      await tapInForm(tester, find.text(l10n.profileSave));

      await tapInForm(tester, find.text(l10n.portfolioTitle));
      expect(find.text(l10n.portfolioFull), findsOneWidget);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();

      await tapInForm(tester, find.text(l10n.previewTitle));
      await tester.drag(find.byType(ListView).last, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.text('شغل ممتاز'), findsOneWidget);
    });
  }
}
