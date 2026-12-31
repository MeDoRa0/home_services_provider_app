import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/main.dart';
import 'package:provider_app/src/l10n/provider_localizations.dart';
import 'package:provider_app/src/photos/photo_picker.dart';
import 'package:shared/shared.dart';
import 'package:shared/testing.dart';

final ar = lookupProviderLocalizations(const Locale('ar'));
final sharedAr = lookupSharedLocalizations(const Locale('ar'));

const plumbing = ServiceCategory(
  id: 'category-1',
  nameAr: 'سباكة',
  nameEn: 'Plumbing',
  icon: 'plumbing',
);
const painting = ServiceCategory(
  id: 'category-2',
  nameAr: 'نقاشة',
  nameEn: 'Painting',
  icon: 'painting',
);
const maadi = ServiceArea(id: 'area-1', nameAr: 'المعادي', nameEn: 'Maadi');
const zamalek = ServiceArea(id: 'area-2', nameAr: 'الزمالك', nameEn: 'Zamalek');

ProviderProfile providerWith(
  ProviderStatus status, {
  String? rejectionReason,
  List<String> categoryIds = const ['category-1'],
  List<String> areaIds = const ['area-1'],
}) => ProviderProfile(
  id: 'user-1',
  bio: 'سباك بخبرة 10 سنوات',
  status: status,
  rejectionReason: rejectionReason,
  categoryIds: categoryIds,
  areaIds: areaIds,
);

class FakePhotoPicker implements PhotoPicker {
  Uint8List? gallery;
  Uint8List? camera;
  bool fails = false;

  @override
  Future<Uint8List?> fromGallery() async =>
      fails ? throw const PhotoFailure() : gallery;

  @override
  Future<Uint8List?> fromCamera() async =>
      fails ? throw const PhotoFailure() : camera;
}

class FakeAccountRepository extends FakeProviderAccountRepository {
  FakeAccountRepository({super.profile});

  /// When set, only [submit] fails with it.
  DataFailure? submitFailure;

  @override
  Future<void> submit({
    required String fullName,
    required String bio,
    required List<String> categoryIds,
    required List<String> areaIds,
    required Uint8List idFront,
    required Uint8List idBack,
  }) async {
    if (submitFailure case final failure?) throw failure;
    await super.submit(
      fullName: fullName,
      bio: bio,
      categoryIds: categoryIds,
      areaIds: areaIds,
      idFront: idFront,
      idBack: idBack,
    );
  }
}

/// The app with fake repositories. By default a verified provider is signed
/// in.
class TestApp {
  final auth = FakeAuthRepository(
    accounts: {'+201000000002': '123456'},
    isSignedIn: true,
  );
  final profiles = FakeProfileRepository(
    profile: const Profile(
      id: 'user-1',
      fullName: 'حسن',
      phone: '201000000002',
    ),
  );
  final account = FakeAccountRepository(
    profile: providerWith(ProviderStatus.verified),
  );
  final catalog = FakeCatalogRepository(
    categories: [plumbing, painting],
    areas: [maadi, zamalek],
  );
  final photos = FakePhotoPicker();
  final directory = FakeProviderDirectoryRepository();
  final reviews = FakeReviewRepository();

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
        providerAccountRepositoryProvider.overrideWithValue(account),
        catalogRepositoryProvider.overrideWithValue(catalog),
        photoPickerProvider.overrideWithValue(photos),
        providerDirectoryRepositoryProvider.overrideWithValue(directory),
        reviewRepositoryProvider.overrideWithValue(reviews),
        localeProvider.overrideWithBuild((_, _) => locale),
      ],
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
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Scrolls to [finder] in the open screen and taps it.
Future<void> tapInForm(WidgetTester tester, Finder finder) async {
  // A field that was just typed in scrolls itself into view first.
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextField, label);

/// A 360 wide screen with large text.
void useSmallPhone(WidgetTester tester) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 640);
  tester.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}
