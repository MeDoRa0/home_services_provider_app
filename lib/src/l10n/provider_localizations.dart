import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'provider_localizations_ar.dart';
import 'provider_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ProviderLocalizations
/// returned by `ProviderLocalizations.of(context)`.
///
/// Applications need to include `ProviderLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/provider_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ProviderLocalizations.localizationsDelegates,
///   supportedLocales: ProviderLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the ProviderLocalizations.supportedLocales
/// property.
abstract class ProviderLocalizations {
  ProviderLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ProviderLocalizations of(BuildContext context) {
    return Localizations.of<ProviderLocalizations>(
      context,
      ProviderLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ProviderLocalizations> delegate =
      _ProviderLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @tabRequests.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get tabRequests;

  /// No description provided for @tabBookings.
  ///
  /// In ar, this message translates to:
  /// **'حجوزاتي'**
  String get tabBookings;

  /// No description provided for @tabWallet.
  ///
  /// In ar, this message translates to:
  /// **'المحفظة'**
  String get tabWallet;

  /// No description provided for @tabAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabAccount;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'سيتاح هذا القسم قريبًا'**
  String get comingSoon;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @registrationStep.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String registrationStep(int step, int total);

  /// No description provided for @registrationNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get registrationNext;

  /// No description provided for @registrationBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get registrationBack;

  /// No description provided for @registrationSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للمراجعة'**
  String get registrationSend;

  /// No description provided for @detailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get detailsTitle;

  /// No description provided for @detailsHint.
  ///
  /// In ar, this message translates to:
  /// **'يرى العملاء اسمك مع عروضك، ونبذتك في ملفك.'**
  String get detailsHint;

  /// No description provided for @nameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get nameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك.'**
  String get nameRequired;

  /// No description provided for @bioLabel.
  ///
  /// In ar, this message translates to:
  /// **'نبذة عن شغلك'**
  String get bioLabel;

  /// No description provided for @bioHint.
  ///
  /// In ar, this message translates to:
  /// **'مثل: سباك بخبرة 10 سنوات في التأسيس والصيانة.'**
  String get bioHint;

  /// No description provided for @bioRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب نبذة قصيرة عن شغلك.'**
  String get bioRequired;

  /// No description provided for @servicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'تخصصاتك ومناطقك'**
  String get servicesTitle;

  /// No description provided for @servicesHint.
  ///
  /// In ar, this message translates to:
  /// **'تصلك الطلبات التي تطابق اختياراتك فقط.'**
  String get servicesHint;

  /// No description provided for @categoriesLabel.
  ///
  /// In ar, this message translates to:
  /// **'التخصصات'**
  String get categoriesLabel;

  /// No description provided for @categoriesRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر تخصصًا واحدًا على الأقل.'**
  String get categoriesRequired;

  /// No description provided for @areasLabel.
  ///
  /// In ar, this message translates to:
  /// **'مناطق العمل'**
  String get areasLabel;

  /// No description provided for @areasRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر منطقة واحدة على الأقل.'**
  String get areasRequired;

  /// No description provided for @identityTitle.
  ///
  /// In ar, this message translates to:
  /// **'صورتا البطاقة'**
  String get identityTitle;

  /// No description provided for @identityHint.
  ///
  /// In ar, this message translates to:
  /// **'تستخدمهما الإدارة لمراجعة حسابك، ولا تظهران للعملاء.'**
  String get identityHint;

  /// No description provided for @identityWarning.
  ///
  /// In ar, this message translates to:
  /// **'نسخة تجريبية، لا ترفع بطاقة حقيقية'**
  String get identityWarning;

  /// No description provided for @identityUseSample.
  ///
  /// In ar, this message translates to:
  /// **'استخدم صورة نموذجية'**
  String get identityUseSample;

  /// No description provided for @identityFront.
  ///
  /// In ar, this message translates to:
  /// **'وجه البطاقة'**
  String get identityFront;

  /// No description provided for @identityBack.
  ///
  /// In ar, this message translates to:
  /// **'ظهر البطاقة'**
  String get identityBack;

  /// No description provided for @identityAddFront.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة الوجه'**
  String get identityAddFront;

  /// No description provided for @identityAddBack.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة الظهر'**
  String get identityAddBack;

  /// No description provided for @identityChangeFront.
  ///
  /// In ar, this message translates to:
  /// **'تغيير صورة الوجه'**
  String get identityChangeFront;

  /// No description provided for @identityChangeBack.
  ///
  /// In ar, this message translates to:
  /// **'تغيير صورة الظهر'**
  String get identityChangeBack;

  /// No description provided for @identityRequired.
  ///
  /// In ar, this message translates to:
  /// **'أضف صورتي وجه البطاقة وظهرها.'**
  String get identityRequired;

  /// No description provided for @photoFromCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get photoFromCamera;

  /// No description provided for @photoFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'المعرض'**
  String get photoFromGallery;

  /// No description provided for @photoFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الصورة. تأكد من السماح للتطبيق بالكاميرا والصور، أو اختر صورة أخرى.'**
  String get photoFailed;

  /// No description provided for @pendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابك قيد المراجعة'**
  String get pendingTitle;

  /// No description provided for @pendingMessage.
  ///
  /// In ar, this message translates to:
  /// **'وصلت بياناتك إلى الإدارة. بعد الموافقة ستظهر لك الطلبات المناسبة.'**
  String get pendingMessage;

  /// No description provided for @pendingRefresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الحالة'**
  String get pendingRefresh;

  /// No description provided for @pendingStill.
  ///
  /// In ar, this message translates to:
  /// **'لم تنتهِ المراجعة بعد.'**
  String get pendingStill;

  /// No description provided for @rejectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم الموافقة على حسابك'**
  String get rejectedTitle;

  /// No description provided for @rejectedReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get rejectedReason;

  /// No description provided for @rejectedMessage.
  ///
  /// In ar, this message translates to:
  /// **'عدّل بياناتك وأعد إرسالها. ستحتاج إلى إضافة صورتي البطاقة من جديد.'**
  String get rejectedMessage;

  /// No description provided for @rejectedEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات وإعادة الإرسال'**
  String get rejectedEdit;

  /// No description provided for @keep.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get keep;

  /// No description provided for @listSeparator.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get listSeparator;

  /// No description provided for @profileEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف'**
  String get profileEdit;

  /// No description provided for @profileSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التعديلات.'**
  String get profileSaved;

  /// No description provided for @portfolioTitle.
  ///
  /// In ar, this message translates to:
  /// **'صور الأعمال'**
  String get portfolioTitle;

  /// No description provided for @portfolioCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} من {limit}'**
  String portfolioCount(int count, int limit);

  /// No description provided for @portfolioEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تضف صورًا بعد'**
  String get portfolioEmpty;

  /// No description provided for @portfolioEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'صور شغلك تساعد العملاء على اختيار عرضك.'**
  String get portfolioEmptyHint;

  /// No description provided for @portfolioFull.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد الأقصى من الصور. احذف صورة لإضافة صورة جديدة.'**
  String get portfolioFull;

  /// No description provided for @portfolioAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة'**
  String get portfolioAdd;

  /// No description provided for @portfolioDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الصورة'**
  String get portfolioDelete;

  /// No description provided for @portfolioDeleteQuestion.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذه الصورة من ملفك؟'**
  String get portfolioDeleteQuestion;

  /// No description provided for @portfolioDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get portfolioDeleteConfirm;

  /// No description provided for @previewTitle.
  ///
  /// In ar, this message translates to:
  /// **'معاينة ملفي'**
  String get previewTitle;

  /// No description provided for @previewHint.
  ///
  /// In ar, this message translates to:
  /// **'هكذا يظهر ملفك للعملاء.'**
  String get previewHint;

  /// No description provided for @providerNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get providerNew;

  /// No description provided for @providerReviews.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا توجد تقييمات بعد} =1{تقييم واحد} =2{تقييمان} few{{count} تقييمات} many{{count} تقييمًا} other{{count} تقييم}}'**
  String providerReviews(int count);

  /// No description provided for @providerCompleted.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا توجد طلبات مكتملة بعد} =1{طلب مكتمل واحد} =2{طلبان مكتملان} few{{count} طلبات مكتملة} many{{count} طلبًا مكتملًا} other{{count} طلب مكتمل}}'**
  String providerCompleted(int count);

  /// No description provided for @providerAbout.
  ///
  /// In ar, this message translates to:
  /// **'نبذة'**
  String get providerAbout;

  /// No description provided for @reviewsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقييمات'**
  String get reviewsTitle;

  /// No description provided for @reviewQuality.
  ///
  /// In ar, this message translates to:
  /// **'جودة الشغل'**
  String get reviewQuality;

  /// No description provided for @reviewPunctuality.
  ///
  /// In ar, this message translates to:
  /// **'الالتزام بالموعد'**
  String get reviewPunctuality;

  /// No description provided for @reviewProfessionalism.
  ///
  /// In ar, this message translates to:
  /// **'أسلوب التعامل'**
  String get reviewProfessionalism;

  /// No description provided for @reviewStars.
  ///
  /// In ar, this message translates to:
  /// **'{label}: {stars}/5'**
  String reviewStars(String label, int stars);

  /// No description provided for @reviewReply.
  ///
  /// In ar, this message translates to:
  /// **'رد الفني'**
  String get reviewReply;
}

class _ProviderLocalizationsDelegate
    extends LocalizationsDelegate<ProviderLocalizations> {
  const _ProviderLocalizationsDelegate();

  @override
  Future<ProviderLocalizations> load(Locale locale) {
    return SynchronousFuture<ProviderLocalizations>(
      lookupProviderLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_ProviderLocalizationsDelegate old) => false;
}

ProviderLocalizations lookupProviderLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return ProviderLocalizationsAr();
    case 'en':
      return ProviderLocalizationsEn();
  }

  throw FlutterError(
    'ProviderLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
