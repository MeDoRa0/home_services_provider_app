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
}
