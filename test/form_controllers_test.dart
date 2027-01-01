import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider_app/data/services/clock.dart';
import 'package:provider_app/ui/features/account/view_models/own_account.dart';
import 'package:provider_app/ui/features/bookings/view_models/arrival_form_controller.dart';
import 'package:provider_app/ui/features/bookings/view_models/booking_providers.dart';
import 'package:provider_app/ui/features/negotiations/view_models/negotiation_provider.dart';
import 'package:provider_app/ui/features/offers/view_models/terms_form_controller.dart';
import 'package:provider_app/ui/features/profile/view_models/profile_form_controller.dart';
import 'package:provider_app/ui/features/registration/view_models/registration_controller.dart';
import 'package:provider_app/ui/features/registration/view_models/service_catalog.dart';
import 'package:provider_app/ui/features/requests/view_models/request_providers.dart';
import 'package:shared/shared.dart';

import 'helpers/test_app.dart';

void main() {
  // The change counters follow the life cycle of the app.
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestApp app;
  late ProviderContainer container;

  setUp(() {
    app = TestApp();
    container = ProviderContainer.test(
      overrides: [
        profileRepositoryProvider.overrideWithValue(app.profiles),
        providerAccountRepositoryProvider.overrideWithValue(app.account),
        catalogRepositoryProvider.overrideWithValue(app.catalog),
        requestRepositoryProvider.overrideWithValue(app.requests),
        offerRepositoryProvider.overrideWithValue(app.offers),
        walletRepositoryProvider.overrideWithValue(app.wallet),
        notificationRepositoryProvider.overrideWithValue(app.notifications),
        negotiationRepositoryProvider.overrideWithValue(app.negotiations),
        bookingRepositoryProvider.overrideWithValue(app.bookings),
        clockProvider.overrideWithValue(() => app.now),
      ],
    );
  });

  Future<void> loadAccountAndCatalog() async {
    container
      ..listen(ownAccountProvider, (_, _) {})
      ..listen(serviceCatalogProvider, (_, _) {});
    await container.read(ownAccountProvider.future);
    await container.read(serviceCatalogProvider.future);
  }

  group('the terms form', () {
    Future<TermsFormController> open({String? negotiationId}) async {
      addRequest(app, 'a');
      container.listen(requestDetailsProvider('a'), (_, _) {});
      await container.read(requestDetailsProvider('a').future);
      if (negotiationId != null) {
        container.listen(negotiationProvider(negotiationId), (_, _) {});
        await container.read(negotiationProvider(negotiationId).future);
      }
      final form = termsFormProvider((
        requestId: 'a',
        negotiationId: negotiationId,
      ));
      container.listen(form, (_, _) {});
      return container.read(form.notifier);
    }

    TermsFormState stateOf({String? negotiationId}) => container.read(
      termsFormProvider((requestId: 'a', negotiationId: negotiationId)),
    );

    void fill(TermsFormController form) => form
      ..setPrice('450')
      ..setFee('50')
      ..setArrival(offerTerms.arrivalAt);

    test('shows the errors instead of sending an incomplete offer', () async {
      final form = await open();
      expect(stateOf().showErrors, isFalse);
      expect(await form.send(), TermsOutcome.kept);
      expect(stateOf().showErrors, isTrue);
      expect(app.offers.own, isEmpty);
    });

    test('sends an offer only once', () async {
      final form = await open();
      fill(form);
      app.offers.pending = Completer();
      final first = form.send();
      expect(stateOf().isSending, isTrue);
      expect(await form.send(), TermsOutcome.kept);
      app.offers.pending!.complete();
      expect(await first, TermsOutcome.sent);
      expect(app.offers.own.single.cancellationFeePiasters, 5000);
    });

    test('a failure stays until something changes', () async {
      final form = await open();
      fill(form);
      app.offers.submitFailure = const DataFailure('PROVIDER_TIME_CONFLICT');
      expect(await form.send(), TermsOutcome.kept);
      expect(stateOf().failure?.code, 'PROVIDER_TIME_CONFLICT');
      expect(stateOf().isSending, isFalse);
      form.setPrice('460');
      expect(stateOf().failure, isNull);
    });

    test('a chosen time that passed is dropped after a failure', () async {
      final form = await open();
      fill(form);
      app
        ..now = offerTerms.arrivalAt
        ..offers.submitFailure = const DataFailure('ARRIVAL_PASSED');
      await form.send();
      expect(stateOf().draft.arrival, isNull);
      expect(stateOf().times, isNot(contains(offerTerms.arrivalAt)));
    });

    test('a new window changes the times, and keeps the amounts', () async {
      final form = await open();
      fill(form);
      removeRequest(app, 'a');
      addRequest(app, 'a', windowEnd: offerTerms.arrivalAt);
      container.invalidate(requestDetailsProvider('a'));
      await container.read(requestDetailsProvider('a').future);
      await container.pump();
      expect(stateOf().times.last, DateTime.utc(2026, 3, 1, 12, 45));
      expect(stateOf().draft.arrival, isNull);
      expect(stateOf().draft.price, '450');
    });

    test('an offer and a proposal are refused for other reasons', () async {
      setNegotiation(app, proposals: [proposalOf(1, isMine: false)]);
      final offer = await open();
      fill(offer);
      app.offers.submitFailure = const DataFailure('PROVIDER_BLOCKED');
      expect(await offer.send(), TermsOutcome.refused);

      final proposal = await open(negotiationId: 'n');
      app.negotiations.failure = const DataFailure('PROVIDER_BLOCKED');
      expect(await proposal.send(), TermsOutcome.kept);
      app.negotiations.failure = const DataFailure('INVALID_TRANSITION');
      expect(await proposal.send(), TermsOutcome.refused);
    });

    test('a proposal starts with the latest terms', () async {
      setNegotiation(app, proposals: [proposalOf(1, isMine: false)]);
      final form = await open(negotiationId: 'n');
      expect(stateOf(negotiationId: 'n').draft.price, '450');
      form.setPrice('400');
      expect(await form.send(), TermsOutcome.sent);
      final latest = app.negotiations.negotiations.single.latest;
      expect(latest.terms.pricePiasters, 40000);
      expect(latest.terms.arrivalAt, offerTerms.arrivalAt);
    });
  });

  group('the arrival form', () {
    Future<ArrivalFormController> open() async {
      setBooking(app, BookingStatus.onTheWay);
      container.listen(bookingProvider('b'), (_, _) {});
      await container.read(bookingProvider('b').future);
      container.listen(arrivalFormProvider('b'), (_, _) {});
      return container.read(arrivalFormProvider('b').notifier);
    }

    ArrivalFormState state() => container.read(arrivalFormProvider('b'));
    BookingStatus status() => app.bookings.bookings.single.status;

    /// Makes the server accept [code].
    void accept(String code) => app.bookings.arrivalCode = ArrivalCode(
      code: code,
      expiresAt: app.bookings.arrivalCode.expiresAt,
    );

    test('accepts a typed code with spaces and Arabic digits', () async {
      final form = await open();
      expect(await form.confirmTyped('١٢٣٤ ٥٦٧٨'), isTrue);
      expect(status(), BookingStatus.arrived);
    });

    test('does not send a typed code that is incomplete', () async {
      final form = await open();
      expect(await form.confirmTyped('1234'), isFalse);
      expect(state().isIncomplete, isTrue);
      expect(state().failure, isNull);
    });

    test('ignores other things that the camera reads', () async {
      final form = await open();
      expect(await form.confirmScanned('https://example.com'), isFalse);
      expect(state().isIncomplete, isFalse);
      expect(state().failure, isNull);
    });

    test('sends a refused scan only once, but lets it be typed', () async {
      final form = await open();
      expect(await form.confirmScanned('87654321'), isFalse);
      expect(state().failure?.code, 'CODE_INVALID');

      accept('87654321');
      expect(await form.confirmScanned('87654321'), isFalse);
      expect(status(), BookingStatus.onTheWay);
      expect(await form.confirmTyped('87654321'), isTrue);
    });

    test('scans the same code again after a lost connection', () async {
      final form = await open();
      app.bookings.failure = const DataFailure.noConnection();
      expect(await form.confirmScanned('12345678'), isFalse);
      expect(state().isSending, isFalse);

      app.bookings.failure = null;
      expect(await form.confirmScanned('12345678'), isTrue);
    });

    test('sends one code at a time', () async {
      final form = await open();
      app.bookings.pending = Completer();
      final first = form.confirmTyped('12345678');
      expect(state().isSending, isTrue);
      expect(await form.confirmScanned('87654321'), isFalse);
      expect(await form.confirmTyped('1234'), isFalse);
      expect(state().isIncomplete, isFalse);
      app.bookings.pending!.complete();
      expect(await first, isTrue);
    });
  });

  group('the registration', () {
    Future<RegistrationController> open() async {
      await loadAccountAndCatalog();
      container.listen(registrationProvider, (_, _) {});
      return container.read(registrationProvider.notifier);
    }

    RegistrationState state() => container.read(registrationProvider);

    test('stops at a step until it is complete', () async {
      app.account.profile = null;
      final form = await open();
      expect(state().name, 'حسن');
      await form.next();
      expect(state().problem, RegistrationProblem.details);
      expect(state().showErrors, isTrue);

      form.setBio('سباك');
      await form.next();
      expect(state().step, RegistrationStep.services);
      expect(state().showErrors, isFalse);
      expect(state().problem, RegistrationProblem.categories);
      form.setCategories({plumbing.id});
      expect(state().problem, RegistrationProblem.areas);
      form.setAreas({maadi.id});
      await form.next();
      expect(state().step, RegistrationStep.identity);
      await form.next();
      expect(state().problem, RegistrationProblem.identity);
      expect(app.account.submittedName, isNull);
    });

    test('starts without the services that were closed', () async {
      app.account.profile = providerWith(
        ProviderStatus.rejected,
        categoryIds: [painting.id, 'category-closed'],
      );
      await open();
      expect(state().categoryIds, {painting.id});
    });

    test('a failure keeps what was entered', () async {
      app.account
        ..profile = providerWith(ProviderStatus.rejected)
        ..submitFailure = const DataFailure.noConnection();
      final form = await open();
      form.setName(' حسن علي ');
      await form.next();
      await form.next();
      form.setPhotos((front: Uint8List(1), back: Uint8List(1)));
      await form.next();
      expect(state().failure?.isNoConnection, isTrue);
      expect(state().isSending, isFalse);
      expect(state().photos.front, isNotNull);

      app.account.submitFailure = null;
      await form.next();
      expect(state().failure, isNull);
      expect(app.account.submittedName, 'حسن علي');
    });
  });

  group('the profile form', () {
    Future<ProfileFormController> open() async {
      await loadAccountAndCatalog();
      container.listen(profileFormProvider, (_, _) {});
      return container.read(profileFormProvider.notifier);
    }

    ProfileFormState state() => container.read(profileFormProvider);

    test('says what is missing, one thing at a time', () async {
      final form = await open();
      form
        ..setBio(' ')
        ..setCategories({})
        ..setAreas({});
      expect(await form.save(), isFalse);
      expect(state().showErrors, isTrue);
      expect(state().problem, ProfileProblem.bio);
      form.setBio('سباك');
      expect(state().problem, ProfileProblem.categories);
      form.setCategories({plumbing.id});
      expect(state().problem, ProfileProblem.areas);
      form.setAreas({maadi.id});
      expect(state().problem, isNull);
    });

    test('saves the trimmed bio, and reports a failure', () async {
      final form = await open();
      form.setBio(' نقاش ');
      app.account.failure = const DataFailure.noConnection();
      expect(await form.save(), isFalse);
      expect(state().failure?.isNoConnection, isTrue);

      app.account.failure = null;
      expect(await form.save(), isTrue);
      expect(app.account.profile!.bio, 'نقاش');
    });
  });
}
