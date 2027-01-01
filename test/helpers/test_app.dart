import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_app/main.dart';
import 'package:provider_app/ui/features/bookings/views/code_scanner.dart';
import 'package:provider_app/data/services/clock.dart';
import 'package:provider_app/ui/core/l10n/provider_localizations.dart';
import 'package:provider_app/data/services/map_link.dart';

import 'package:provider_app/data/services/photo_picker.dart';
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

/// Stands in for the camera that reads QR codes.
class FakeScanner {
  bool isAvailable = true;

  /// Reports a code as if it was in front of the camera.
  late ValueChanged<String> scan;

  Widget build({
    required ValueChanged<String> onScanned,
    required VoidCallback onUnavailable,
  }) {
    scan = onScanned;
    if (!isAvailable) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onUnavailable());
    }
    return const ColoredBox(color: Colors.black);
  }
}

class FakeOffers extends FakeOfferRepository {
  /// When set, only [submit] fails with it.
  DataFailure? submitFailure;

  @override
  Future<String> submit(
    String requestId,
    Terms terms, {
    required int cancellationFeePiasters,
  }) async {
    await pending?.future;
    if (submitFailure case final failure?) throw failure;
    return super.submit(
      requestId,
      terms,
      cancellationFeePiasters: cancellationFeePiasters,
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
  final requests = FakeRequestRepository();
  final offers = FakeOffers();
  final wallet = FakeWalletRepository();
  final notifications = FakeNotificationRepository();
  final negotiations = FakeNegotiationRepository();
  final bookings = FakeBookingRepository();
  final chat = FakeChatRepository();
  final scanner = FakeScanner();

  /// The links opened outside the app.
  final List<Uri> openedLinks = [];
  bool canOpenLinks = true;

  /// 10:20 in Cairo.
  DateTime now = DateTime.utc(2026, 3, 1, 8, 20);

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
        requestRepositoryProvider.overrideWithValue(requests),
        offerRepositoryProvider.overrideWithValue(offers),
        walletRepositoryProvider.overrideWithValue(wallet),
        notificationRepositoryProvider.overrideWithValue(notifications),
        negotiationRepositoryProvider.overrideWithValue(negotiations),
        bookingRepositoryProvider.overrideWithValue(bookings),
        chatRepositoryProvider.overrideWithValue(chat),
        codeScannerProvider.overrideWithValue(scanner.build),
        clockProvider.overrideWithValue(() => now),
        linkOpenerProvider.overrideWithValue((link) async {
          if (canOpenLinks) openedLinks.add(link);
          return canOpenLinks;
        }),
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

/// Puts a request, from 2 PM to 5 PM in Cairo, in the provider's list.
RequestDetails addRequest(
  TestApp app,
  String id, {
  RequestStatus status = RequestStatus.open,
  String categoryId = 'category-1',
  MapPin? pin,
  List<String> mediaPaths = const [],
  DateTime? windowEnd,
}) {
  final details = RequestDetails(
    request: ServiceRequest(
      id: id,
      customerId: 'user-9',
      categoryId: categoryId,
      description: 'وصف $id',
      areaId: maadi.id,
      windowStart: DateTime.utc(2026, 3, 1, 12),
      windowEnd: windowEnd ?? DateTime.utc(2026, 3, 1, 15),
      status: status,
      createdAt: DateTime.utc(2026, 3, 1, 8),
    ),
    customerName: 'منى',
    address: Address(
      areaId: maadi.id,
      street: 'شارع 9',
      building: '12',
      floor: '3',
      apartment: '7',
      landmark: 'بجوار المترو',
      pin: pin,
    ),
    mediaPaths: mediaPaths,
  );
  final request = details.request;
  app.requests.requests.add(details);
  app.requests.available = [
    ...app.requests.available,
    AvailableRequest(
      id: id,
      customerName: details.customerName,
      categoryId: categoryId,
      areaId: request.areaId,
      description: request.description,
      windowStart: request.windowStart,
      windowEnd: request.windowEnd,
      createdAt: request.createdAt,
    ),
  ];
  return details;
}

/// Makes a request unreadable, as when it is booked with someone else.
void removeRequest(TestApp app, String id) {
  app.requests.requests.removeWhere((details) => details.request.id == id);
  app.requests.available = [
    for (final request in app.requests.available)
      if (request.id != id) request,
  ];
}

/// The terms of an offer of 450 pounds, at 3 PM in Cairo.
final offerTerms = Terms(
  pricePiasters: 45000,
  arrivalAt: DateTime.utc(2026, 3, 1, 13),
);

/// Puts an offer of the provider on the request `a`.
OwnOffer addOffer(TestApp app, {OfferStatus status = OfferStatus.active}) {
  final offer = OwnOffer(
    id: 'offer-${app.offers.own.length + 1}',
    requestId: 'a',
    categoryId: plumbing.id,
    areaId: maadi.id,
    terms: offerTerms,
    cancellationFeePiasters: 5000,
    status: status,
    createdAt: DateTime.utc(2026, 3, 1, 8),
  );
  app.offers.own.insert(0, offer);
  return offer;
}

Proposal proposalOf(int version, {required bool isMine, int price = 45000}) =>
    Proposal(
      version: version,
      isMine: isMine,
      terms: Terms(pricePiasters: price, arrivalAt: offerTerms.arrivalAt),
      createdAt: DateTime.utc(2026, 3, 1, 8, version),
    );

/// The negotiation `n` about the first offer. It replaces the one before, as
/// when the customer or the server changes it.
void setNegotiation(
  TestApp app, {
  NegotiationStatus status = NegotiationStatus.active,
  required List<Proposal> proposals,
}) {
  app.negotiations.negotiations
    ..clear()
    ..add(
      Negotiation(
        id: 'n',
        requestId: 'a',
        offerId: 'offer-1',
        providerId: 'user-1',
        customerName: 'منى',
        providerName: 'حسن',
        status: status,
        cancellationFeePiasters: 5000,
        proposals: proposals,
      ),
    );
  app.negotiations.notifyChange();
}

/// The booking `b` of the request `a`. It replaces the one before.
void setBooking(
  TestApp app,
  BookingStatus status, {
  DateTime? completionRequestedAt,
  bool? customerSaidDone,
  BookingSide? cancelledBy,
  String? cancelReason,
}) {
  app.bookings.bookings
    ..clear()
    ..add(
      Booking(
        id: 'b',
        requestId: 'a',
        negotiationId: 'n',
        categoryId: plumbing.id,
        areaId: maadi.id,
        providerId: 'user-1',
        customerName: 'منى',
        providerName: 'حسن',
        terms: offerTerms,
        cancellationFeePiasters: 5000,
        paymentMethod: PaymentMethod.cash,
        status: status,
        completionRequestedAt: completionRequestedAt,
        customerSaidDone: customerSaidDone,
        cancelledBy: cancelledBy,
        cancelReason: cancelReason,
      ),
    );
  app.bookings.notifyChange();
}

AppNotification notificationOf(
  NotificationType type, {
  Map<String, dynamic> data = const {},
}) => AppNotification(
  id: 'notification-${type.name}',
  audience: NotificationAudience.provider,
  type: type,
  data: data,
  createdAt: DateTime.utc(2026, 3, 1, 8),
);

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
