// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'provider_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class ProviderLocalizationsAr extends ProviderLocalizations {
  ProviderLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get tabRequests => 'الطلبات';

  @override
  String get tabBookings => 'حجوزاتي';

  @override
  String get tabWallet => 'المحفظة';

  @override
  String get tabAccount => 'حسابي';

  @override
  String get comingSoon => 'سيتاح هذا القسم قريبًا';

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
  String get requestBookedWithMe => 'هذا الطلب محجوز معك. ستجده في «حجوزاتي».';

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
}
