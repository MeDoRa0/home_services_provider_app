// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'provider_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class ProviderLocalizationsAr extends ProviderLocalizations {
  ProviderLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'bytktmam pro';

  @override
  String get tabRequests => 'الطلبات';

  @override
  String get tabBookings => 'حجوزاتي';

  @override
  String get tabWallet => 'المحفظة';

  @override
  String get tabAccount => 'حسابي';

  @override
  String get language => 'اللغة';

  @override
  String registrationStep(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get registrationNext => 'التالي';

  @override
  String get registrationBack => 'رجوع';

  @override
  String get registrationSend => 'إرسال للمراجعة';

  @override
  String get detailsTitle => 'بياناتك';

  @override
  String get detailsHint => 'يرى العملاء اسمك مع عروضك، ونبذتك في ملفك.';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get nameRequired => 'اكتب اسمك.';

  @override
  String get bioLabel => 'نبذة عن شغلك';

  @override
  String get bioHint => 'مثل: سباك بخبرة 10 سنوات في التأسيس والصيانة.';

  @override
  String get bioRequired => 'اكتب نبذة قصيرة عن شغلك.';

  @override
  String get servicesTitle => 'تخصصاتك ومناطقك';

  @override
  String get servicesHint => 'تصلك الطلبات التي تطابق اختياراتك فقط.';

  @override
  String get categoriesLabel => 'التخصصات';

  @override
  String get categoriesRequired => 'اختر تخصصًا واحدًا على الأقل.';

  @override
  String get areasLabel => 'مناطق العمل';

  @override
  String get areasRequired => 'اختر منطقة واحدة على الأقل.';

  @override
  String get identityTitle => 'صورتا البطاقة';

  @override
  String get identityHint =>
      'تستخدمهما الإدارة لمراجعة حسابك، ولا تظهران للعملاء.';

  @override
  String get identityWarning => 'نسخة تجريبية، لا ترفع بطاقة حقيقية';

  @override
  String get identityUseSample => 'استخدم صورة نموذجية';

  @override
  String get identityFront => 'وجه البطاقة';

  @override
  String get identityBack => 'ظهر البطاقة';

  @override
  String get identityAddFront => 'إضافة صورة الوجه';

  @override
  String get identityAddBack => 'إضافة صورة الظهر';

  @override
  String get identityChangeFront => 'تغيير صورة الوجه';

  @override
  String get identityChangeBack => 'تغيير صورة الظهر';

  @override
  String get identityRequired => 'أضف صورتي وجه البطاقة وظهرها.';

  @override
  String get photoFromCamera => 'الكاميرا';

  @override
  String get photoFromGallery => 'المعرض';

  @override
  String get photoFailed =>
      'تعذّر فتح الصورة. تأكد من السماح للتطبيق بالكاميرا والصور، أو اختر صورة أخرى.';

  @override
  String get pendingTitle => 'حسابك قيد المراجعة';

  @override
  String get pendingMessage =>
      'وصلت بياناتك إلى الإدارة. بعد الموافقة ستظهر لك الطلبات المناسبة.';

  @override
  String get pendingRefresh => 'تحديث الحالة';

  @override
  String get pendingStill => 'لم تنتهِ المراجعة بعد.';

  @override
  String get rejectedTitle => 'لم تتم الموافقة على حسابك';

  @override
  String get rejectedReason => 'السبب';

  @override
  String get rejectedMessage =>
      'عدّل بياناتك وأعد إرسالها. ستحتاج إلى إضافة صورتي البطاقة من جديد.';

  @override
  String get rejectedEdit => 'تعديل البيانات وإعادة الإرسال';

  @override
  String get keep => 'رجوع';

  @override
  String get listSeparator => '، ';

  @override
  String get profileEdit => 'تعديل الملف';

  @override
  String get profileSave => 'حفظ التعديلات';

  @override
  String get profileSaved => 'تم حفظ التعديلات.';

  @override
  String get portfolioTitle => 'صور الأعمال';

  @override
  String portfolioCount(int count, int limit) {
    return '$count من $limit';
  }

  @override
  String get portfolioEmpty => 'لم تضف صورًا بعد';

  @override
  String get portfolioEmptyHint => 'صور شغلك تساعد العملاء على اختيار عرضك.';

  @override
  String get portfolioFull =>
      'وصلت إلى الحد الأقصى من الصور. احذف صورة لإضافة صورة جديدة.';

  @override
  String get portfolioAdd => 'إضافة صورة';

  @override
  String get portfolioDelete => 'حذف الصورة';

  @override
  String get portfolioDeleteQuestion => 'حذف هذه الصورة من ملفك؟';

  @override
  String get portfolioDeleteConfirm => 'حذف';

  @override
  String get previewTitle => 'معاينة ملفي';

  @override
  String get previewHint => 'هكذا يظهر ملفك للعملاء.';

  @override
  String get providerNew => 'جديد';

  @override
  String providerReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا توجد تقييمات بعد',
    );
    return '$_temp0';
  }

  @override
  String providerCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب مكتمل',
      many: '$count طلبًا مكتملًا',
      few: '$count طلبات مكتملة',
      two: 'طلبان مكتملان',
      one: 'طلب مكتمل واحد',
      zero: 'لا توجد طلبات مكتملة بعد',
    );
    return '$_temp0';
  }

  @override
  String get providerAbout => 'نبذة';

  @override
  String get reviewsTitle => 'التقييمات';

  @override
  String get reviewQuality => 'جودة الشغل';

  @override
  String get reviewPunctuality => 'الالتزام بالموعد';

  @override
  String get reviewProfessionalism => 'أسلوب التعامل';

  @override
  String reviewStars(String label, int stars) {
    return '$label: $stars/5';
  }

  @override
  String get reviewReply => 'رد الفني';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get requestsEmpty => 'لا توجد طلبات مناسبة الآن';

  @override
  String get requestsEmptyHint =>
      'سيصلك إشعار عند وصول طلب يطابق تخصصاتك ومناطقك.';

  @override
  String get requestUnknownCategory => 'خدمة منزلية';

  @override
  String get requestHasMyOffer => 'أرسلت عرضًا';

  @override
  String requestWindowValue(String date, String from, String to) {
    return '$date، من $from إلى $to';
  }

  @override
  String get requestDetailsTitle => 'تفاصيل الطلب';

  @override
  String get requestDescription => 'وصف المشكلة';

  @override
  String get requestWindow => 'الموعد المطلوب';

  @override
  String get requestCustomer => 'العميل';

  @override
  String get requestAddress => 'العنوان';

  @override
  String get requestPhotos => 'صور المشكلة';

  @override
  String get requestBookedWithMe => 'هذا الطلب محجوز معك.';

  @override
  String get requestGone => 'هذا الطلب لم يعد متاحًا';

  @override
  String get requestGoneHint =>
      'ربما حُجز مع فني آخر، أو أُلغي، أو انتهى موعده.';

  @override
  String get requestGoneBack => 'عرض الطلبات المتاحة';

  @override
  String addressBuilding(String value) {
    return 'عمارة $value';
  }

  @override
  String addressFloor(String value) {
    return 'الدور $value';
  }

  @override
  String addressApartment(String value) {
    return 'شقة $value';
  }

  @override
  String get mapOpen => 'افتح في Google Maps';

  @override
  String get mapFailed =>
      'تعذّر فتح الخريطة. تأكد من وجود متصفح أو تطبيق Google Maps.';

  @override
  String get offerSend => 'إرسال عرض';

  @override
  String get offerSent => 'تم إرسال عرضك.';

  @override
  String get offerMine => 'عرضك على هذا الطلب';

  @override
  String get offerBlockedTitle => 'لا يمكنك إرسال عروض الآن';

  @override
  String offerBlockedReason(String debt, String limit) {
    return 'مديونية العمولة $debt، والحد المسموح $limit. سددها من المحفظة لإرسال عروض جديدة.';
  }

  @override
  String get offerBlockedWallet => 'فتح المحفظة';

  @override
  String get offerPrice => 'السعر بالجنيه';

  @override
  String get offerPriceInvalid => 'اكتب سعرًا صحيحًا أكبر من صفر، مثل 450.';

  @override
  String offerWindow(String window) {
    return 'الموعد المطلوب: $window';
  }

  @override
  String get offerArrivalRequired => 'اختر موعد الوصول.';

  @override
  String get offerNoTimes =>
      'لا يوجد موعد متبقٍ في الفترة التي اختارها العميل.';

  @override
  String get offerFee => 'رسوم المشوار بالجنيه';

  @override
  String get offerFeeHint =>
      'يدفعها العميل إذا ألغى بعد وصولك. اكتب 0 إذا لم توجد رسوم.';

  @override
  String get offerFeeInvalid => 'اكتب رسوم المشوار.';

  @override
  String get offerFeeAbovePrice => 'رسوم المشوار لا تزيد عن السعر.';

  @override
  String get offerDeposit => 'العربون بالجنيه (اختياري)';

  @override
  String get offerDepositInvalid => 'اكتب عربونًا صحيحًا، أو اتركه فارغًا.';

  @override
  String get offerDepositAbovePrice => 'العربون لا يزيد عن السعر.';

  @override
  String get offerTimeConflict =>
      'لديك حجز آخر قريب من هذا الموعد. اختر موعدًا آخر.';

  @override
  String get offerArrivalPassed => 'هذا الموعد فات. اختر موعدًا لاحقًا.';

  @override
  String get requestsAvailable => 'المتاحة';

  @override
  String get offersTitle => 'عروضي';

  @override
  String get offersEmpty => 'لم ترسل عروضًا بعد';

  @override
  String get offersEmptyHint => 'افتح طلبًا متاحًا وأرسل عرضك عليه.';

  @override
  String get offerStatusActive => 'بانتظار العميل';

  @override
  String get offerStatusNegotiating => 'تفاوض مفتوح';

  @override
  String get offerStatusAgreed => 'تم الاتفاق';

  @override
  String get offerStatusAccepted => 'تم الحجز';

  @override
  String get offerStatusWithdrawn => 'سحبته';

  @override
  String get offerStatusClosed => 'مغلق';

  @override
  String get offerWithdraw => 'سحب العرض';

  @override
  String get offerWithdrawQuestion => 'سحب هذا العرض؟';

  @override
  String get offerWithdrawHint =>
      'لن يراه العميل بعد ذلك. يمكنك إرسال عرض جديد ما دام الطلب متاحًا.';

  @override
  String get negotiationTitle => 'التفاوض';

  @override
  String get negotiationTerms => 'الشروط';

  @override
  String get negotiationOpen => 'فتح التفاوض';

  @override
  String get negotiationAnswer => 'الرد على اقتراح العميل';

  @override
  String negotiationFee(String amount) {
    return 'رسوم المشوار من عرضك: $amount، ولا تتغير في التفاوض.';
  }

  @override
  String get negotiationAccept => 'قبول الاقتراح';

  @override
  String get negotiationWaiting => 'بانتظار رد العميل على اقتراحك.';

  @override
  String get negotiationAgreed => 'تم الاتفاق. بانتظار تأكيد العميل.';

  @override
  String get negotiationEnd => 'إنهاء التفاوض';

  @override
  String get negotiationEndQuestion => 'إنهاء التفاوض مع العميل؟';

  @override
  String get negotiationEndHint =>
      'تُغلق المحادثة، ويظل عرضك الأصلي متاحًا للعميل حتى تسحبه.';

  @override
  String get negotiationEnded => 'انتهى التفاوض';

  @override
  String get negotiationEndedHint => 'تجد آخر حالة لعرضك في «عروضي».';

  @override
  String get proposeOther => 'اقتراح شروط أخرى';

  @override
  String get proposeSend => 'إرسال الاقتراح';

  @override
  String get proposeSent => 'تم إرسال اقتراحك.';

  @override
  String proposePriceBelowFee(String amount) {
    return 'السعر لا يقل عن رسوم المشوار ($amount).';
  }

  @override
  String get chatTitle => 'المحادثة';

  @override
  String get chatClosed => 'انتهى الحجز وأُغلقت المحادثة';

  @override
  String get bookingsUpcoming => 'القادمة';

  @override
  String get bookingsCurrent => 'الحالية';

  @override
  String get bookingsPast => 'السابقة';

  @override
  String get bookingsUpcomingEmpty => 'لا توجد حجوزات قادمة';

  @override
  String get bookingsCurrentEmpty => 'لا يوجد حجز جارٍ الآن';

  @override
  String get bookingsPastEmpty => 'لا توجد حجوزات سابقة';

  @override
  String get bookingTitle => 'الحجز';

  @override
  String get bookingOpen => 'فتح الحجز';

  @override
  String bookingWith(String name) {
    return 'العميل: $name';
  }

  @override
  String bookingAppointment(String time) {
    return 'الموعد: $time';
  }

  @override
  String get bookingTerms => 'الشروط المتفق عليها';

  @override
  String bookingPayment(String method) {
    return 'الدفع: $method';
  }

  @override
  String get paymentCash => 'كاش';

  @override
  String get paymentInstapay => 'InstaPay';

  @override
  String get bookingChat => 'محادثة العميل';

  @override
  String get bookingConfirmed => 'مؤكد';

  @override
  String get bookingOnTheWay => 'في الطريق';

  @override
  String get bookingArrived => 'وصلت';

  @override
  String get bookingInProgress => 'الشغل جارٍ';

  @override
  String get bookingAwaitingConfirmation => 'بانتظار تأكيد العميل';

  @override
  String get bookingCompleted => 'مكتمل';

  @override
  String get bookingCancelled => 'ملغي';

  @override
  String get bookingCancelledByCustomer => 'ألغى العميل هذا الحجز.';

  @override
  String get bookingCancelledByMe =>
      'ألغيت هذا الحجز، وعاد الطلب مفتوحًا لفنيين آخرين.';

  @override
  String get bookingCancelledAbsent =>
      'ألغيت هذا الحجز لأن العميل لم يكن موجودًا، وأُغلق الطلب.';

  @override
  String get stepStartTrip => 'أنا في الطريق';

  @override
  String get stepScanCode => 'مسح كود الوصول';

  @override
  String get stepStartWork => 'بدء الشغل';

  @override
  String get stepFinishWork => 'انتهى الشغل';

  @override
  String get stepResumeWork => 'أكمل الشغل';

  @override
  String get completionWaiting => 'طلبنا من العميل تأكيد انتهاء الشغل.';

  @override
  String get completionNotDone => 'العميل: لم ينتهِ الشغل';

  @override
  String get completionNotDoneHint =>
      'أكمل الشغل أو تواصل مع العميل. إذا لم تفعل، يُغلق الحجز تلقائيًا في موعده.';

  @override
  String completionTimeLeft(String time) {
    return 'يُغلق الحجز تلقائيًا بعد $time';
  }

  @override
  String get completionClosing => 'يُغلق الحجز الآن.';

  @override
  String get bookingCancel => 'إلغاء الحجز';

  @override
  String get bookingCancelQuestion => 'لماذا تريد إلغاء الحجز؟';

  @override
  String get bookingCancelHint =>
      'يعود الطلب مفتوحًا لفنيين آخرين، ولن يظهر لك مرة أخرى.';

  @override
  String get bookingCancelAbsentHint =>
      'يُغلق الطلب نهائيًا لأن العميل لم يكن موجودًا في الموعد.';

  @override
  String get bookingCancelNote => 'التوضيح (اختياري)';

  @override
  String get bookingCancelConfirm => 'تأكيد الإلغاء';

  @override
  String get bookingCancelledMessage => 'تم إلغاء الحجز.';

  @override
  String get cancelReasonEmergency => 'ظرف طارئ';

  @override
  String get cancelReasonHealth => 'ظرف صحي';

  @override
  String get cancelReasonCannotReach => 'لا أستطيع الوصول إلى العنوان';

  @override
  String get cancelReasonTimeMisjudged => 'أخطأت في تقدير الوقت';

  @override
  String get cancelReasonCustomerAbsent => 'العميل غير موجود';

  @override
  String get cancelReasonOther => 'سبب آخر';

  @override
  String get arrivalHint =>
      'اطلب من العميل فتح كود الوصول في تطبيقه، ثم وجّه الكاميرا إليه أو اكتب الأرقام.';

  @override
  String get arrivalNoCamera =>
      'الكاميرا غير متاحة. اطلب من العميل أرقام كود الوصول من تطبيقه واكتبها هنا.';

  @override
  String get arrivalCamera => 'كاميرا مسح الكود';

  @override
  String get arrivalCode => 'كود الوصول (8 أرقام)';

  @override
  String get arrivalCodeIncomplete => 'اكتب الأرقام الثمانية كلها.';

  @override
  String get arrivalConfirm => 'تأكيد الوصول';

  @override
  String get walletDebt => 'مديونية العمولة';

  @override
  String walletLimit(String limit) {
    return 'الحد المسموح: $limit';
  }

  @override
  String get walletHint =>
      'تُضاف العمولة بعد كل حجز مكتمل. عند الوصول إلى الحد يتوقف إرسال العروض.';

  @override
  String get walletBlocked => 'إرسال العروض متوقف';

  @override
  String get walletBlockedHint =>
      'سدد المديونية لإرسال عروض وتثبيت حجوزات جديدة.';

  @override
  String get walletSettle => 'سداد تجريبي';

  @override
  String get walletSettleHint => 'للعرض فقط: يصفّر المديونية ولا يدفع أي مال.';

  @override
  String get walletSettled => 'تم تصفير المديونية.';

  @override
  String get walletEntries => 'سجل الحركات';

  @override
  String get walletEntriesEmpty => 'لا توجد حركات بعد.';

  @override
  String get walletCommission => 'عمولة حجز مكتمل';

  @override
  String get walletSettlement => 'سداد تجريبي';

  @override
  String get reviewsEmptyHint => 'يستطيع العميل تقييمك بعد اكتمال الحجز.';

  @override
  String get replyWrite => 'الرد على التقييم';

  @override
  String get replyLabel => 'ردك';

  @override
  String get replyPublish => 'نشر الرد';

  @override
  String get replyQuestion => 'نشر هذا الرد؟';

  @override
  String get replyFinal =>
      'لك رد واحد يراه الجميع، ولا يمكن تعديله أو حذفه بعد النشر.';

  @override
  String get replyPublished => 'تم نشر ردك.';
}
