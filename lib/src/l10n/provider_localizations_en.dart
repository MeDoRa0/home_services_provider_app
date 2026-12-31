// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'provider_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ProviderLocalizationsEn extends ProviderLocalizations {
  ProviderLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabRequests => 'Requests';

  @override
  String get tabBookings => 'Bookings';

  @override
  String get tabWallet => 'Wallet';

  @override
  String get tabAccount => 'Account';

  @override
  String get comingSoon => 'This section is coming soon';

  @override
  String get language => 'Language';

  @override
  String registrationStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get registrationNext => 'Next';

  @override
  String get registrationBack => 'Back';

  @override
  String get registrationSend => 'Send for review';

  @override
  String get detailsTitle => 'Your details';

  @override
  String get detailsHint =>
      'Customers see your name with your offers, and your bio on your profile.';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Enter your name.';

  @override
  String get bioLabel => 'About your work';

  @override
  String get bioHint =>
      'For example: plumber with 10 years of experience in installation and repairs.';

  @override
  String get bioRequired => 'Write a few words about your work.';

  @override
  String get servicesTitle => 'Your services and areas';

  @override
  String get servicesHint => 'You only get requests that match your choices.';

  @override
  String get categoriesLabel => 'Services';

  @override
  String get categoriesRequired => 'Choose at least one service.';

  @override
  String get areasLabel => 'Work areas';

  @override
  String get areasRequired => 'Choose at least one area.';

  @override
  String get identityTitle => 'Photos of your ID card';

  @override
  String get identityHint =>
      'The admin team uses them to review your account. Customers never see them.';

  @override
  String get identityWarning => 'Demo version, do not upload a real ID card';

  @override
  String get identityUseSample => 'Use a sample card';

  @override
  String get identityFront => 'Front of the card';

  @override
  String get identityBack => 'Back of the card';

  @override
  String get identityAddFront => 'Add the front photo';

  @override
  String get identityAddBack => 'Add the back photo';

  @override
  String get identityChangeFront => 'Change the front photo';

  @override
  String get identityChangeBack => 'Change the back photo';

  @override
  String get identityRequired =>
      'Add photos of the front and the back of the card.';

  @override
  String get photoFromCamera => 'Camera';

  @override
  String get photoFromGallery => 'Gallery';

  @override
  String get photoFailed =>
      'The photo could not be opened. Check that the app may use the camera and photos, or choose another photo.';

  @override
  String get pendingTitle => 'Your account is under review';

  @override
  String get pendingMessage =>
      'The admin team has received your details. Matching requests will appear here once you are approved.';

  @override
  String get pendingRefresh => 'Refresh status';

  @override
  String get pendingStill => 'The review is not finished yet.';

  @override
  String get rejectedTitle => 'Your account was not approved';

  @override
  String get rejectedReason => 'Reason';

  @override
  String get rejectedMessage =>
      'Edit your details and send them again. You will need to add both ID card photos again.';

  @override
  String get rejectedEdit => 'Edit and send again';

  @override
  String get keep => 'Go back';

  @override
  String get listSeparator => ', ';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileSaved => 'Your changes are saved.';

  @override
  String get portfolioTitle => 'Photos of work';

  @override
  String portfolioCount(int count, int limit) {
    return '$count of $limit';
  }

  @override
  String get portfolioEmpty => 'No photos yet';

  @override
  String get portfolioEmptyHint =>
      'Photos of your work help customers choose your offer.';

  @override
  String get portfolioFull =>
      'You have reached the maximum number of photos. Delete one to add another.';

  @override
  String get portfolioAdd => 'Add a photo';

  @override
  String get portfolioDelete => 'Delete photo';

  @override
  String get portfolioDeleteQuestion => 'Delete this photo from your profile?';

  @override
  String get portfolioDeleteConfirm => 'Delete';

  @override
  String get previewTitle => 'Preview my profile';

  @override
  String get previewHint => 'This is how customers see your profile.';

  @override
  String get providerNew => 'New';

  @override
  String providerReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews yet',
    );
    return '$_temp0';
  }

  @override
  String providerCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed requests',
      one: '1 completed request',
      zero: 'No completed requests yet',
    );
    return '$_temp0';
  }

  @override
  String get providerAbout => 'About';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get reviewQuality => 'Quality of work';

  @override
  String get reviewPunctuality => 'Punctuality';

  @override
  String get reviewProfessionalism => 'Professionalism';

  @override
  String reviewStars(String label, int stars) {
    return '$label: $stars/5';
  }

  @override
  String get reviewReply => 'The provider\'s reply';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get requestsEmpty => 'No suitable requests now';

  @override
  String get requestsEmptyHint =>
      'You will be notified when a request matches your services and areas.';

  @override
  String get requestUnknownCategory => 'Home service';

  @override
  String get requestHasMyOffer => 'Offer sent';

  @override
  String requestWindowValue(String date, String from, String to) {
    return '$date, $from to $to';
  }

  @override
  String get requestDetailsTitle => 'Request details';

  @override
  String get requestDescription => 'The problem';

  @override
  String get requestWindow => 'Requested time';

  @override
  String get requestCustomer => 'Customer';

  @override
  String get requestAddress => 'Address';

  @override
  String get requestPhotos => 'Photos of the problem';

  @override
  String get requestBookedWithMe =>
      'This request is booked with you. You can find it in Bookings.';

  @override
  String get requestGone => 'This request is no longer available';

  @override
  String get requestGoneHint =>
      'It may have been booked with another provider or cancelled, or its time is over.';

  @override
  String get requestGoneBack => 'See available requests';

  @override
  String addressBuilding(String value) {
    return 'Building $value';
  }

  @override
  String addressFloor(String value) {
    return 'Floor $value';
  }

  @override
  String addressApartment(String value) {
    return 'Apartment $value';
  }

  @override
  String get mapOpen => 'Open in Google Maps';

  @override
  String get mapFailed =>
      'The map could not be opened. Check that you have a browser or the Google Maps app.';

  @override
  String get offerSend => 'Send an offer';

  @override
  String get offerSent => 'Your offer was sent.';

  @override
  String get offerMine => 'Your offer on this request';

  @override
  String get offerBlockedTitle => 'You cannot send offers now';

  @override
  String offerBlockedReason(String debt, String limit) {
    return 'You owe $debt in commission, and the limit is $limit. Settle it in the wallet to send new offers.';
  }

  @override
  String get offerBlockedWallet => 'Open the wallet';

  @override
  String get offerPrice => 'Price in pounds';

  @override
  String get offerPriceInvalid =>
      'Enter a valid price above zero, such as 450.';

  @override
  String offerWindow(String window) {
    return 'Requested time: $window';
  }

  @override
  String get offerArrivalRequired => 'Choose the arrival time.';

  @override
  String get offerNoTimes =>
      'The period that the customer chose has no times left.';

  @override
  String get offerFee => 'Call-out fee in pounds';

  @override
  String get offerFeeHint =>
      'The customer pays it when cancelling after you arrive. Enter 0 for no fee.';

  @override
  String get offerFeeInvalid => 'Enter the call-out fee.';

  @override
  String get offerFeeAbovePrice =>
      'The call-out fee cannot be more than the price.';

  @override
  String get offerDeposit => 'Deposit in pounds (optional)';

  @override
  String get offerDepositInvalid => 'Enter a valid deposit, or leave it empty.';

  @override
  String get offerDepositAbovePrice =>
      'The deposit cannot be more than the price.';

  @override
  String get offerTimeConflict =>
      'You have another booking close to this time. Choose another time.';

  @override
  String get offerArrivalPassed => 'This time has passed. Choose a later one.';
}
