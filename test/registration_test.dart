import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:provider_app/data/services/photo_picker.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

final _photo = image.encodeJpg(image.Image(width: 4, height: 4));

void main() {
  late TestApp app;
  setUp(() => app = TestApp()..account.profile = null);

  final next = find.text(ar.registrationNext);
  final send = find.text(ar.registrationSend);

  Future<void> open(WidgetTester tester) async {
    await app.pump(tester);
    await tester.pumpAndSettle();
  }

  Finder chip(CatalogItem item) => find.widgetWithText(FilterChip, item.nameAr);

  bool isChosen(WidgetTester tester, CatalogItem item) =>
      tester.widget<FilterChip>(chip(item)).selected;

  /// Fills in the first two steps, starting from a customer's account.
  Future<void> openIdentityStep(WidgetTester tester) async {
    await open(tester);
    await tester.enterText(field(ar.bioLabel), ' سباك ');
    await tapInForm(tester, next);
    await tapInForm(tester, chip(plumbing));
    await tapInForm(tester, chip(zamalek));
    await tapInForm(tester, next);
    expect(find.text(ar.identityTitle), findsOneWidget);
  }

  testWidgets('a customer registers with the same account', (tester) async {
    await open(tester);
    // The name the customer already has.
    expect(find.text('حسن'), findsOneWidget);
    await tester.enterText(field(ar.nameLabel), ' حسن علي ');
    await tester.enterText(field(ar.bioLabel), ' سباك ');
    await tapInForm(tester, next);
    expect(find.text(ar.registrationStep(2, 3)), findsOneWidget);
    await tapInForm(tester, chip(plumbing));
    await tapInForm(tester, chip(maadi));
    await tapInForm(tester, chip(zamalek));
    await tapInForm(tester, next);
    expect(find.text(ar.identityWarning), findsOneWidget);
    await tapInForm(tester, find.text(ar.identityUseSample));
    expect(find.byType(Image), findsNWidgets(2));
    await tapInForm(tester, send);

    expect(find.text(ar.pendingTitle), findsOneWidget);
    expect(app.account.submittedName, 'حسن علي');
    final sent = app.account.profile!;
    expect(sent.bio, 'سباك');
    expect(sent.categoryIds, [plumbing.id]);
    expect(sent.areaIds, [maadi.id, zamalek.id]);
  });

  testWidgets('a new user has no name yet', (tester) async {
    app.profiles.profile = null;
    await open(tester);
    await tapInForm(tester, next);
    expect(find.text(ar.nameRequired), findsOneWidget);
    expect(find.text(ar.bioRequired), findsOneWidget);
    expect(find.text(ar.registrationStep(1, 3)), findsOneWidget);

    await tester.enterText(field(ar.nameLabel), 'سيد');
    await tester.pump();
    expect(find.text(ar.nameRequired), findsNothing);
    expect(find.text(ar.bioRequired), findsOneWidget);
  });

  testWidgets('a service, an area, and both photos are required', (
    tester,
  ) async {
    app.photos.gallery = _photo;
    await open(tester);
    await tester.enterText(field(ar.bioLabel), 'سباك');
    await tapInForm(tester, next);

    await tapInForm(tester, next);
    expect(find.text(ar.categoriesRequired), findsOneWidget);
    await tapInForm(tester, chip(plumbing));
    expect(find.text(ar.categoriesRequired), findsNothing);
    expect(find.text(ar.areasRequired), findsOneWidget);
    await tapInForm(tester, chip(maadi));
    expect(find.text(ar.areasRequired), findsNothing);
    await tapInForm(tester, next);

    await tapInForm(tester, find.text(ar.identityAddFront));
    await tester.tap(find.text(ar.photoFromGallery));
    await tester.pumpAndSettle();
    expect(find.text(ar.identityChangeFront), findsOneWidget);
    expect(find.text(ar.identityAddBack), findsOneWidget);
    await tapInForm(tester, send);
    expect(find.text(ar.identityRequired), findsOneWidget);
    expect(app.account.profile, isNull);
  });

  testWidgets('back keeps what was entered, also the Android button', (
    tester,
  ) async {
    await openIdentityStep(tester);
    await tapInForm(tester, find.text(ar.identityUseSample));

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(isChosen(tester, plumbing), isTrue);
    expect(isChosen(tester, painting), isFalse);
    await tapInForm(tester, find.text(ar.registrationBack));
    expect(find.text(' سباك '), findsOneWidget);
    expect(find.text(ar.registrationBack), findsNothing);

    await tapInForm(tester, next);
    await tapInForm(tester, next);
    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('it is sent once, and a failure keeps the form', (tester) async {
    await openIdentityStep(tester);
    await tapInForm(tester, find.text(ar.identityUseSample));

    app.account.pending = Completer();
    await tester.ensureVisible(send);
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pump();
    final buttons = [
      ...tester.widgetList<FilledButton>(find.byType(FilledButton)),
      ...tester.widgetList<OutlinedButton>(find.byType(OutlinedButton)),
    ];
    // Sending, going back, the sample, and one for each photo.
    expect(buttons, hasLength(5));
    expect(buttons.every((button) => button.onPressed == null), isTrue);

    app.account
      ..failure = const DataFailure.noConnection()
      ..pending!.complete();
    await tester.pumpAndSettle();
    expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));

    app.account.failure = null;
    await tapInForm(tester, send);
    expect(find.text(ar.pendingTitle), findsOneWidget);
  });

  testWidgets('a try whose answer was lost ends at the waiting screen', (
    tester,
  ) async {
    await openIdentityStep(tester);
    await tapInForm(tester, find.text(ar.identityUseSample));
    // The server has the first try, so it refuses a second one.
    app.account
      ..profile = providerWith(ProviderStatus.pending)
      ..submitFailure = const DataFailure('INVALID_TRANSITION');
    await tapInForm(tester, send);
    expect(find.text(ar.pendingTitle), findsOneWidget);
  });

  testWidgets('a rejected provider sends again, with new photos', (
    tester,
  ) async {
    app.account.profile = providerWith(
      ProviderStatus.rejected,
      rejectionReason: 'الصورة غير واضحة',
      // This category was closed since.
      categoryIds: [painting.id, 'category-closed'],
      areaIds: [zamalek.id],
    );
    await open(tester);
    await tapInForm(tester, find.text(ar.rejectedEdit));
    expect(find.text('حسن'), findsOneWidget);
    expect(find.text('سباك بخبرة 10 سنوات'), findsOneWidget);

    // Back from the first step returns to the reason.
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('الصورة غير واضحة'), findsOneWidget);

    await tapInForm(tester, find.text(ar.rejectedEdit));
    await tapInForm(tester, next);
    expect(isChosen(tester, painting), isTrue);
    expect(isChosen(tester, plumbing), isFalse);
    expect(isChosen(tester, zamalek), isTrue);
    await tapInForm(tester, next);
    expect(find.byType(Image), findsNothing);
    await tapInForm(tester, find.text(ar.identityUseSample));
    await tapInForm(tester, send);

    expect(find.text(ar.pendingTitle), findsOneWidget);
    expect(app.account.profile!.categoryIds, [painting.id]);
  });

  testWidgets('a photo that cannot be opened is explained', (tester) async {
    app.photos.fails = true;
    await openIdentityStep(tester);
    await tapInForm(tester, find.text(ar.identityAddBack));
    await tester.tap(find.text(ar.photoFromCamera));
    await tester.pumpAndSettle();
    expect(find.text(ar.photoFailed), findsOneWidget);
    expect(find.text(ar.identityAddBack), findsOneWidget);
  });

  testWidgets('says why the form cannot load, and tries again', (tester) async {
    app.catalog.failure = const DataFailure.noConnection();
    await open(tester);
    expect(find.text(sharedAr.errorNoConnection), findsOneWidget);
    app.catalog.failure = null;
    await tester.tap(find.text(sharedAr.retry));
    await tester.pumpAndSettle();
    expect(next, findsOneWidget);
  });

  for (final locale in SharedLocalizations.supportedLocales) {
    testWidgets('registration fits a small phone in $locale', (tester) async {
      useSmallPhone(tester);
      app.account.profile = providerWith(
        ProviderStatus.rejected,
        rejectionReason: 'الصورة غير واضحة',
      );
      final l10n = lookupProviderLocalizations(locale);
      await app.pump(tester, locale: locale);
      await tester.pumpAndSettle();
      await tapInForm(tester, find.text(l10n.rejectedEdit));
      await tapInForm(tester, find.text(l10n.registrationNext));
      await tapInForm(tester, find.text(l10n.registrationNext));
      await tapInForm(tester, find.text(l10n.identityUseSample));
      await tapInForm(tester, find.text(l10n.registrationSend));
      expect(find.text(l10n.pendingTitle), findsOneWidget);
    });
  }

  group('toJpeg', () {
    test('keeps a JPEG as it is', () {
      expect(toJpeg(_photo), same(_photo));
    });

    test('puts a transparent PNG on white', () {
      final png = image.encodePng(
        image.Image(width: 8, height: 8, numChannels: 4),
      );
      final jpeg = toJpeg(png)!;
      expect(jpeg.take(3), [0xFF, 0xD8, 0xFF]);
      expect(image.decodeJpg(jpeg)!.getPixel(4, 4).r, greaterThan(250));
    });

    test('is null for a file that is not a picture', () {
      expect(toJpeg(Uint8List.fromList([1, 2, 3, 4])), isNull);
    });
  });
}
