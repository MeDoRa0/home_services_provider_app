// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'provider_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ProviderLocalizationsEn extends ProviderLocalizations {
  ProviderLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'bytktmam pro';

  @override
  String get tabRequests => 'Requests';

  @override
  String get tabBookings => 'Bookings';

  @override
  String get tabWallet => 'Wallet';

  @override
  String get tabAccount => 'Account';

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
  String get requestBookedWithMe => 'This request is booked with you.';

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

  @override
  String get requestsAvailable => 'Available';

  @override
  String get offersTitle => 'My offers';

  @override
  String get offersEmpty => 'You have not sent any offers yet';

  @override
  String get offersEmptyHint =>
      'Open an available request and send your offer.';

  @override
  String get offerStatusActive => 'Waiting for the customer';

  @override
  String get offerStatusNegotiating => 'Negotiating';

  @override
  String get offerStatusAgreed => 'Agreed';

  @override
  String get offerStatusAccepted => 'Booked';

  @override
  String get offerStatusWithdrawn => 'Withdrawn';

  @override
  String get offerStatusClosed => 'Closed';

  @override
  String get offerWithdraw => 'Withdraw offer';

  @override
  String get offerWithdrawQuestion => 'Withdraw this offer?';

  @override
  String get offerWithdrawHint =>
      'The customer will no longer see it. You can send a new offer while the request is available.';

  @override
  String get negotiationTitle => 'Negotiation';

  @override
  String get negotiationTerms => 'Terms';

  @override
  String get negotiationOpen => 'Open the negotiation';

  @override
  String get negotiationAnswer => 'Answer the customer\'s proposal';

  @override
  String negotiationFee(String amount) {
    return 'Call-out fee from your offer: $amount. It does not change in the negotiation.';
  }

  @override
  String get negotiationAccept => 'Accept proposal';

  @override
  String get negotiationWaiting =>
      'Waiting for the customer to answer your proposal.';

  @override
  String get negotiationAgreed =>
      'Agreed. Waiting for the customer to confirm.';

  @override
  String get negotiationEnd => 'End negotiation';

  @override
  String get negotiationEndQuestion => 'End the negotiation with the customer?';

  @override
  String get negotiationEndHint =>
      'The chat closes. The customer can still use your original offer until you withdraw it.';

  @override
  String get negotiationEnded => 'The negotiation has ended';

  @override
  String get negotiationEndedHint =>
      'You can find the latest status of your offer in My offers.';

  @override
  String get proposeOther => 'Propose other terms';

  @override
  String get proposeSend => 'Send proposal';

  @override
  String get proposeSent => 'Your proposal was sent.';

  @override
  String proposePriceBelowFee(String amount) {
    return 'The price cannot be less than the call-out fee ($amount).';
  }

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatClosed => 'The booking has ended, and the chat is closed';

  @override
  String get bookingsUpcoming => 'Upcoming';

  @override
  String get bookingsCurrent => 'Current';

  @override
  String get bookingsPast => 'Past';

  @override
  String get bookingsUpcomingEmpty => 'No upcoming bookings';

  @override
  String get bookingsCurrentEmpty => 'No booking in progress now';

  @override
  String get bookingsPastEmpty => 'No past bookings';

  @override
  String get bookingTitle => 'Booking';

  @override
  String get bookingOpen => 'Open the booking';

  @override
  String bookingWith(String name) {
    return 'Customer: $name';
  }

  @override
  String bookingAppointment(String time) {
    return 'Appointment: $time';
  }

  @override
  String get bookingTerms => 'Agreed terms';

  @override
  String bookingPayment(String method) {
    return 'Payment: $method';
  }

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentInstapay => 'InstaPay';

  @override
  String get bookingChat => 'Chat with the customer';

  @override
  String get bookingConfirmed => 'Confirmed';

  @override
  String get bookingOnTheWay => 'On the way';

  @override
  String get bookingArrived => 'Arrived';

  @override
  String get bookingInProgress => 'Work in progress';

  @override
  String get bookingAwaitingConfirmation => 'Waiting for the customer';

  @override
  String get bookingCompleted => 'Completed';

  @override
  String get bookingCancelled => 'Cancelled';

  @override
  String get bookingCancelledByCustomer =>
      'The customer cancelled this booking.';

  @override
  String get bookingCancelledByMe =>
      'You cancelled this booking, and the request is open again for other providers.';

  @override
  String get bookingCancelledAbsent =>
      'You cancelled this booking because the customer was absent, and the request is closed.';

  @override
  String get stepStartTrip => 'I am on my way';

  @override
  String get stepScanCode => 'Scan arrival code';

  @override
  String get stepStartWork => 'Start work';

  @override
  String get stepFinishWork => 'Work is done';

  @override
  String get stepResumeWork => 'Continue work';

  @override
  String get completionWaiting =>
      'We asked the customer to confirm that the work is done.';

  @override
  String get completionNotDone => 'Customer: not done yet';

  @override
  String get completionNotDoneHint =>
      'Continue the work or contact the customer. Otherwise the booking still completes by itself on time.';

  @override
  String completionTimeLeft(String time) {
    return 'The booking completes by itself in $time';
  }

  @override
  String get completionClosing => 'The booking is completing now.';

  @override
  String get bookingCancel => 'Cancel booking';

  @override
  String get bookingCancelQuestion => 'Why do you want to cancel the booking?';

  @override
  String get bookingCancelHint =>
      'The request opens again for other providers, and you will not see it again.';

  @override
  String get bookingCancelAbsentHint =>
      'The request closes for good, because the customer was absent at the appointment.';

  @override
  String get bookingCancelNote => 'Details (optional)';

  @override
  String get bookingCancelConfirm => 'Confirm cancellation';

  @override
  String get bookingCancelledMessage => 'The booking was cancelled.';

  @override
  String get cancelReasonEmergency => 'Emergency';

  @override
  String get cancelReasonHealth => 'Health reasons';

  @override
  String get cancelReasonCannotReach => 'I cannot reach the address';

  @override
  String get cancelReasonTimeMisjudged => 'I misjudged the time';

  @override
  String get cancelReasonCustomerAbsent => 'The customer is absent';

  @override
  String get cancelReasonOther => 'Another reason';

  @override
  String get arrivalHint =>
      'Ask the customer to open the arrival code in their app, then point the camera at it or type the digits.';

  @override
  String get arrivalNoCamera =>
      'The camera is not available. Ask the customer for the digits of the arrival code in their app, and type them here.';

  @override
  String get arrivalCamera => 'Camera that scans the code';

  @override
  String get arrivalCode => 'Arrival code (8 digits)';

  @override
  String get arrivalCodeIncomplete => 'Enter all eight digits.';

  @override
  String get arrivalConfirm => 'Confirm arrival';

  @override
  String get walletDebt => 'Commission you owe';

  @override
  String walletLimit(String limit) {
    return 'Limit: $limit';
  }

  @override
  String get walletHint =>
      'The commission is added after every completed booking. At the limit you can no longer send offers.';

  @override
  String get walletBlocked => 'Sending offers is stopped';

  @override
  String get walletBlockedHint =>
      'Settle the debt to send offers and get new bookings.';

  @override
  String get walletSettle => 'Demo settlement';

  @override
  String get walletSettleHint =>
      'For the demo only: it clears the debt and pays no money.';

  @override
  String get walletSettled => 'The debt was cleared.';

  @override
  String get walletEntries => 'History';

  @override
  String get walletEntriesEmpty => 'Nothing yet.';

  @override
  String get walletCommission => 'Commission of a completed booking';

  @override
  String get walletSettlement => 'Demo settlement';

  @override
  String get reviewsEmptyHint =>
      'Customers can review you after a completed booking.';

  @override
  String get replyWrite => 'Reply to the review';

  @override
  String get replyLabel => 'Your reply';

  @override
  String get replyPublish => 'Publish reply';

  @override
  String get replyQuestion => 'Publish this reply?';

  @override
  String get replyFinal =>
      'You have one reply that everyone can see. It cannot be changed or deleted after publishing.';

  @override
  String get replyPublished => 'Your reply was published.';
}
