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

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'bytktmam pro'**
  String get appName;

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

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @requestsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات مناسبة الآن'**
  String get requestsEmpty;

  /// No description provided for @requestsEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'سيصلك إشعار عند وصول طلب يطابق تخصصاتك ومناطقك.'**
  String get requestsEmptyHint;

  /// No description provided for @requestUnknownCategory.
  ///
  /// In ar, this message translates to:
  /// **'خدمة منزلية'**
  String get requestUnknownCategory;

  /// No description provided for @requestHasMyOffer.
  ///
  /// In ar, this message translates to:
  /// **'أرسلت عرضًا'**
  String get requestHasMyOffer;

  /// No description provided for @requestWindowValue.
  ///
  /// In ar, this message translates to:
  /// **'{date}، من {from} إلى {to}'**
  String requestWindowValue(String date, String from, String to);

  /// No description provided for @requestDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get requestDetailsTitle;

  /// No description provided for @requestDescription.
  ///
  /// In ar, this message translates to:
  /// **'وصف المشكلة'**
  String get requestDescription;

  /// No description provided for @requestWindow.
  ///
  /// In ar, this message translates to:
  /// **'الموعد المطلوب'**
  String get requestWindow;

  /// No description provided for @requestCustomer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get requestCustomer;

  /// No description provided for @requestAddress.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get requestAddress;

  /// No description provided for @requestPhotos.
  ///
  /// In ar, this message translates to:
  /// **'صور المشكلة'**
  String get requestPhotos;

  /// No description provided for @requestBookedWithMe.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب محجوز معك.'**
  String get requestBookedWithMe;

  /// No description provided for @requestGone.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب لم يعد متاحًا'**
  String get requestGone;

  /// No description provided for @requestGoneHint.
  ///
  /// In ar, this message translates to:
  /// **'ربما حُجز مع فني آخر، أو أُلغي، أو انتهى موعده.'**
  String get requestGoneHint;

  /// No description provided for @requestGoneBack.
  ///
  /// In ar, this message translates to:
  /// **'عرض الطلبات المتاحة'**
  String get requestGoneBack;

  /// No description provided for @addressBuilding.
  ///
  /// In ar, this message translates to:
  /// **'عمارة {value}'**
  String addressBuilding(String value);

  /// No description provided for @addressFloor.
  ///
  /// In ar, this message translates to:
  /// **'الدور {value}'**
  String addressFloor(String value);

  /// No description provided for @addressApartment.
  ///
  /// In ar, this message translates to:
  /// **'شقة {value}'**
  String addressApartment(String value);

  /// No description provided for @mapOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح في Google Maps'**
  String get mapOpen;

  /// No description provided for @mapFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الخريطة. تأكد من وجود متصفح أو تطبيق Google Maps.'**
  String get mapFailed;

  /// No description provided for @offerSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال عرض'**
  String get offerSend;

  /// No description provided for @offerSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال عرضك.'**
  String get offerSent;

  /// No description provided for @offerMine.
  ///
  /// In ar, this message translates to:
  /// **'عرضك على هذا الطلب'**
  String get offerMine;

  /// No description provided for @offerBlockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك إرسال عروض الآن'**
  String get offerBlockedTitle;

  /// No description provided for @offerBlockedReason.
  ///
  /// In ar, this message translates to:
  /// **'مديونية العمولة {debt}، والحد المسموح {limit}. سددها من المحفظة لإرسال عروض جديدة.'**
  String offerBlockedReason(String debt, String limit);

  /// No description provided for @offerBlockedWallet.
  ///
  /// In ar, this message translates to:
  /// **'فتح المحفظة'**
  String get offerBlockedWallet;

  /// No description provided for @offerPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر بالجنيه'**
  String get offerPrice;

  /// No description provided for @offerPriceInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سعرًا صحيحًا أكبر من صفر، مثل 450.'**
  String get offerPriceInvalid;

  /// No description provided for @offerWindow.
  ///
  /// In ar, this message translates to:
  /// **'الموعد المطلوب: {window}'**
  String offerWindow(String window);

  /// No description provided for @offerArrivalRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر موعد الوصول.'**
  String get offerArrivalRequired;

  /// No description provided for @offerNoTimes.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد موعد متبقٍ في الفترة التي اختارها العميل.'**
  String get offerNoTimes;

  /// No description provided for @offerFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم المشوار بالجنيه'**
  String get offerFee;

  /// No description provided for @offerFeeHint.
  ///
  /// In ar, this message translates to:
  /// **'يدفعها العميل إذا ألغى بعد وصولك. اكتب 0 إذا لم توجد رسوم.'**
  String get offerFeeHint;

  /// No description provided for @offerFeeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسوم المشوار.'**
  String get offerFeeInvalid;

  /// No description provided for @offerFeeAbovePrice.
  ///
  /// In ar, this message translates to:
  /// **'رسوم المشوار لا تزيد عن السعر.'**
  String get offerFeeAbovePrice;

  /// No description provided for @offerDeposit.
  ///
  /// In ar, this message translates to:
  /// **'العربون بالجنيه (اختياري)'**
  String get offerDeposit;

  /// No description provided for @offerDepositInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عربونًا صحيحًا، أو اتركه فارغًا.'**
  String get offerDepositInvalid;

  /// No description provided for @offerDepositAbovePrice.
  ///
  /// In ar, this message translates to:
  /// **'العربون لا يزيد عن السعر.'**
  String get offerDepositAbovePrice;

  /// No description provided for @offerTimeConflict.
  ///
  /// In ar, this message translates to:
  /// **'لديك حجز آخر قريب من هذا الموعد. اختر موعدًا آخر.'**
  String get offerTimeConflict;

  /// No description provided for @offerArrivalPassed.
  ///
  /// In ar, this message translates to:
  /// **'هذا الموعد فات. اختر موعدًا لاحقًا.'**
  String get offerArrivalPassed;

  /// No description provided for @requestsAvailable.
  ///
  /// In ar, this message translates to:
  /// **'المتاحة'**
  String get requestsAvailable;

  /// No description provided for @offersTitle.
  ///
  /// In ar, this message translates to:
  /// **'عروضي'**
  String get offersTitle;

  /// No description provided for @offersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم ترسل عروضًا بعد'**
  String get offersEmpty;

  /// No description provided for @offersEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'افتح طلبًا متاحًا وأرسل عرضك عليه.'**
  String get offersEmptyHint;

  /// No description provided for @offerStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار العميل'**
  String get offerStatusActive;

  /// No description provided for @offerStatusNegotiating.
  ///
  /// In ar, this message translates to:
  /// **'تفاوض مفتوح'**
  String get offerStatusNegotiating;

  /// No description provided for @offerStatusAgreed.
  ///
  /// In ar, this message translates to:
  /// **'تم الاتفاق'**
  String get offerStatusAgreed;

  /// No description provided for @offerStatusAccepted.
  ///
  /// In ar, this message translates to:
  /// **'تم الحجز'**
  String get offerStatusAccepted;

  /// No description provided for @offerStatusWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'سحبته'**
  String get offerStatusWithdrawn;

  /// No description provided for @offerStatusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get offerStatusClosed;

  /// No description provided for @offerWithdraw.
  ///
  /// In ar, this message translates to:
  /// **'سحب العرض'**
  String get offerWithdraw;

  /// No description provided for @offerWithdrawQuestion.
  ///
  /// In ar, this message translates to:
  /// **'سحب هذا العرض؟'**
  String get offerWithdrawQuestion;

  /// No description provided for @offerWithdrawHint.
  ///
  /// In ar, this message translates to:
  /// **'لن يراه العميل بعد ذلك. يمكنك إرسال عرض جديد ما دام الطلب متاحًا.'**
  String get offerWithdrawHint;

  /// No description provided for @negotiationTitle.
  ///
  /// In ar, this message translates to:
  /// **'التفاوض'**
  String get negotiationTitle;

  /// No description provided for @negotiationTerms.
  ///
  /// In ar, this message translates to:
  /// **'الشروط'**
  String get negotiationTerms;

  /// No description provided for @negotiationOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح التفاوض'**
  String get negotiationOpen;

  /// No description provided for @negotiationAnswer.
  ///
  /// In ar, this message translates to:
  /// **'الرد على اقتراح العميل'**
  String get negotiationAnswer;

  /// No description provided for @negotiationFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم المشوار من عرضك: {amount}، ولا تتغير في التفاوض.'**
  String negotiationFee(String amount);

  /// No description provided for @negotiationAccept.
  ///
  /// In ar, this message translates to:
  /// **'قبول الاقتراح'**
  String get negotiationAccept;

  /// No description provided for @negotiationWaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار رد العميل على اقتراحك.'**
  String get negotiationWaiting;

  /// No description provided for @negotiationAgreed.
  ///
  /// In ar, this message translates to:
  /// **'تم الاتفاق. بانتظار تأكيد العميل.'**
  String get negotiationAgreed;

  /// No description provided for @negotiationEnd.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء التفاوض'**
  String get negotiationEnd;

  /// No description provided for @negotiationEndQuestion.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء التفاوض مع العميل؟'**
  String get negotiationEndQuestion;

  /// No description provided for @negotiationEndHint.
  ///
  /// In ar, this message translates to:
  /// **'تُغلق المحادثة، ويظل عرضك الأصلي متاحًا للعميل حتى تسحبه.'**
  String get negotiationEndHint;

  /// No description provided for @negotiationEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهى التفاوض'**
  String get negotiationEnded;

  /// No description provided for @negotiationEndedHint.
  ///
  /// In ar, this message translates to:
  /// **'تجد آخر حالة لعرضك في «عروضي».'**
  String get negotiationEndedHint;

  /// No description provided for @proposeOther.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح شروط أخرى'**
  String get proposeOther;

  /// No description provided for @proposeSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الاقتراح'**
  String get proposeSend;

  /// No description provided for @proposeSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال اقتراحك.'**
  String get proposeSent;

  /// No description provided for @proposePriceBelowFee.
  ///
  /// In ar, this message translates to:
  /// **'السعر لا يقل عن رسوم المشوار ({amount}).'**
  String proposePriceBelowFee(String amount);

  /// No description provided for @chatTitle.
  ///
  /// In ar, this message translates to:
  /// **'المحادثة'**
  String get chatTitle;

  /// No description provided for @chatClosed.
  ///
  /// In ar, this message translates to:
  /// **'انتهى الحجز وأُغلقت المحادثة'**
  String get chatClosed;

  /// No description provided for @bookingsUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get bookingsUpcoming;

  /// No description provided for @bookingsCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الحالية'**
  String get bookingsCurrent;

  /// No description provided for @bookingsPast.
  ///
  /// In ar, this message translates to:
  /// **'السابقة'**
  String get bookingsPast;

  /// No description provided for @bookingsUpcomingEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات قادمة'**
  String get bookingsUpcomingEmpty;

  /// No description provided for @bookingsCurrentEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حجز جارٍ الآن'**
  String get bookingsCurrentEmpty;

  /// No description provided for @bookingsPastEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات سابقة'**
  String get bookingsPastEmpty;

  /// No description provided for @bookingTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحجز'**
  String get bookingTitle;

  /// No description provided for @bookingOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح الحجز'**
  String get bookingOpen;

  /// No description provided for @bookingWith.
  ///
  /// In ar, this message translates to:
  /// **'العميل: {name}'**
  String bookingWith(String name);

  /// No description provided for @bookingAppointment.
  ///
  /// In ar, this message translates to:
  /// **'الموعد: {time}'**
  String bookingAppointment(String time);

  /// No description provided for @bookingTerms.
  ///
  /// In ar, this message translates to:
  /// **'الشروط المتفق عليها'**
  String get bookingTerms;

  /// No description provided for @bookingPayment.
  ///
  /// In ar, this message translates to:
  /// **'الدفع: {method}'**
  String bookingPayment(String method);

  /// No description provided for @paymentCash.
  ///
  /// In ar, this message translates to:
  /// **'كاش'**
  String get paymentCash;

  /// No description provided for @paymentInstapay.
  ///
  /// In ar, this message translates to:
  /// **'InstaPay'**
  String get paymentInstapay;

  /// No description provided for @bookingChat.
  ///
  /// In ar, this message translates to:
  /// **'محادثة العميل'**
  String get bookingChat;

  /// No description provided for @bookingConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get bookingConfirmed;

  /// No description provided for @bookingOnTheWay.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get bookingOnTheWay;

  /// No description provided for @bookingArrived.
  ///
  /// In ar, this message translates to:
  /// **'وصلت'**
  String get bookingArrived;

  /// No description provided for @bookingInProgress.
  ///
  /// In ar, this message translates to:
  /// **'الشغل جارٍ'**
  String get bookingInProgress;

  /// No description provided for @bookingAwaitingConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار تأكيد العميل'**
  String get bookingAwaitingConfirmation;

  /// No description provided for @bookingCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get bookingCompleted;

  /// No description provided for @bookingCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get bookingCancelled;

  /// No description provided for @bookingCancelledByCustomer.
  ///
  /// In ar, this message translates to:
  /// **'ألغى العميل هذا الحجز.'**
  String get bookingCancelledByCustomer;

  /// No description provided for @bookingCancelledByMe.
  ///
  /// In ar, this message translates to:
  /// **'ألغيت هذا الحجز، وعاد الطلب مفتوحًا لفنيين آخرين.'**
  String get bookingCancelledByMe;

  /// No description provided for @bookingCancelledAbsent.
  ///
  /// In ar, this message translates to:
  /// **'ألغيت هذا الحجز لأن العميل لم يكن موجودًا، وأُغلق الطلب.'**
  String get bookingCancelledAbsent;

  /// No description provided for @stepStartTrip.
  ///
  /// In ar, this message translates to:
  /// **'أنا في الطريق'**
  String get stepStartTrip;

  /// No description provided for @stepScanCode.
  ///
  /// In ar, this message translates to:
  /// **'مسح كود الوصول'**
  String get stepScanCode;

  /// No description provided for @stepStartWork.
  ///
  /// In ar, this message translates to:
  /// **'بدء الشغل'**
  String get stepStartWork;

  /// No description provided for @stepFinishWork.
  ///
  /// In ar, this message translates to:
  /// **'انتهى الشغل'**
  String get stepFinishWork;

  /// No description provided for @stepResumeWork.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الشغل'**
  String get stepResumeWork;

  /// No description provided for @completionWaiting.
  ///
  /// In ar, this message translates to:
  /// **'طلبنا من العميل تأكيد انتهاء الشغل.'**
  String get completionWaiting;

  /// No description provided for @completionNotDone.
  ///
  /// In ar, this message translates to:
  /// **'العميل: لم ينتهِ الشغل'**
  String get completionNotDone;

  /// No description provided for @completionNotDoneHint.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الشغل أو تواصل مع العميل. إذا لم تفعل، يُغلق الحجز تلقائيًا في موعده.'**
  String get completionNotDoneHint;

  /// The time is minutes and seconds, such as 12:05.
  ///
  /// In ar, this message translates to:
  /// **'يُغلق الحجز تلقائيًا بعد {time}'**
  String completionTimeLeft(String time);

  /// No description provided for @completionClosing.
  ///
  /// In ar, this message translates to:
  /// **'يُغلق الحجز الآن.'**
  String get completionClosing;

  /// No description provided for @bookingCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحجز'**
  String get bookingCancel;

  /// No description provided for @bookingCancelQuestion.
  ///
  /// In ar, this message translates to:
  /// **'لماذا تريد إلغاء الحجز؟'**
  String get bookingCancelQuestion;

  /// No description provided for @bookingCancelHint.
  ///
  /// In ar, this message translates to:
  /// **'يعود الطلب مفتوحًا لفنيين آخرين، ولن يظهر لك مرة أخرى.'**
  String get bookingCancelHint;

  /// No description provided for @bookingCancelAbsentHint.
  ///
  /// In ar, this message translates to:
  /// **'يُغلق الطلب نهائيًا لأن العميل لم يكن موجودًا في الموعد.'**
  String get bookingCancelAbsentHint;

  /// No description provided for @bookingCancelNote.
  ///
  /// In ar, this message translates to:
  /// **'التوضيح (اختياري)'**
  String get bookingCancelNote;

  /// No description provided for @bookingCancelConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الإلغاء'**
  String get bookingCancelConfirm;

  /// No description provided for @bookingCancelledMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الحجز.'**
  String get bookingCancelledMessage;

  /// No description provided for @cancelReasonEmergency.
  ///
  /// In ar, this message translates to:
  /// **'ظرف طارئ'**
  String get cancelReasonEmergency;

  /// No description provided for @cancelReasonHealth.
  ///
  /// In ar, this message translates to:
  /// **'ظرف صحي'**
  String get cancelReasonHealth;

  /// No description provided for @cancelReasonCannotReach.
  ///
  /// In ar, this message translates to:
  /// **'لا أستطيع الوصول إلى العنوان'**
  String get cancelReasonCannotReach;

  /// No description provided for @cancelReasonTimeMisjudged.
  ///
  /// In ar, this message translates to:
  /// **'أخطأت في تقدير الوقت'**
  String get cancelReasonTimeMisjudged;

  /// No description provided for @cancelReasonCustomerAbsent.
  ///
  /// In ar, this message translates to:
  /// **'العميل غير موجود'**
  String get cancelReasonCustomerAbsent;

  /// No description provided for @cancelReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'سبب آخر'**
  String get cancelReasonOther;

  /// No description provided for @arrivalHint.
  ///
  /// In ar, this message translates to:
  /// **'اطلب من العميل فتح كود الوصول في تطبيقه، ثم وجّه الكاميرا إليه أو اكتب الأرقام.'**
  String get arrivalHint;

  /// No description provided for @arrivalNoCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا غير متاحة. اطلب من العميل أرقام كود الوصول من تطبيقه واكتبها هنا.'**
  String get arrivalNoCamera;

  /// No description provided for @arrivalCamera.
  ///
  /// In ar, this message translates to:
  /// **'كاميرا مسح الكود'**
  String get arrivalCamera;

  /// No description provided for @arrivalCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الوصول (8 أرقام)'**
  String get arrivalCode;

  /// No description provided for @arrivalCodeIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الأرقام الثمانية كلها.'**
  String get arrivalCodeIncomplete;

  /// No description provided for @arrivalConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الوصول'**
  String get arrivalConfirm;

  /// No description provided for @walletDebt.
  ///
  /// In ar, this message translates to:
  /// **'مديونية العمولة'**
  String get walletDebt;

  /// No description provided for @walletLimit.
  ///
  /// In ar, this message translates to:
  /// **'الحد المسموح: {limit}'**
  String walletLimit(String limit);

  /// No description provided for @walletHint.
  ///
  /// In ar, this message translates to:
  /// **'تُضاف العمولة بعد كل حجز مكتمل. عند الوصول إلى الحد يتوقف إرسال العروض.'**
  String get walletHint;

  /// No description provided for @walletBlocked.
  ///
  /// In ar, this message translates to:
  /// **'إرسال العروض متوقف'**
  String get walletBlocked;

  /// No description provided for @walletBlockedHint.
  ///
  /// In ar, this message translates to:
  /// **'سدد المديونية لإرسال عروض وتثبيت حجوزات جديدة.'**
  String get walletBlockedHint;

  /// No description provided for @walletSettle.
  ///
  /// In ar, this message translates to:
  /// **'سداد تجريبي'**
  String get walletSettle;

  /// No description provided for @walletSettleHint.
  ///
  /// In ar, this message translates to:
  /// **'للعرض فقط: يصفّر المديونية ولا يدفع أي مال.'**
  String get walletSettleHint;

  /// No description provided for @walletSettled.
  ///
  /// In ar, this message translates to:
  /// **'تم تصفير المديونية.'**
  String get walletSettled;

  /// No description provided for @walletEntries.
  ///
  /// In ar, this message translates to:
  /// **'سجل الحركات'**
  String get walletEntries;

  /// No description provided for @walletEntriesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حركات بعد.'**
  String get walletEntriesEmpty;

  /// No description provided for @walletCommission.
  ///
  /// In ar, this message translates to:
  /// **'عمولة حجز مكتمل'**
  String get walletCommission;

  /// No description provided for @walletSettlement.
  ///
  /// In ar, this message translates to:
  /// **'سداد تجريبي'**
  String get walletSettlement;

  /// No description provided for @reviewsEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'يستطيع العميل تقييمك بعد اكتمال الحجز.'**
  String get reviewsEmptyHint;

  /// No description provided for @replyWrite.
  ///
  /// In ar, this message translates to:
  /// **'الرد على التقييم'**
  String get replyWrite;

  /// No description provided for @replyLabel.
  ///
  /// In ar, this message translates to:
  /// **'ردك'**
  String get replyLabel;

  /// No description provided for @replyPublish.
  ///
  /// In ar, this message translates to:
  /// **'نشر الرد'**
  String get replyPublish;

  /// No description provided for @replyQuestion.
  ///
  /// In ar, this message translates to:
  /// **'نشر هذا الرد؟'**
  String get replyQuestion;

  /// No description provided for @replyFinal.
  ///
  /// In ar, this message translates to:
  /// **'لك رد واحد يراه الجميع، ولا يمكن تعديله أو حذفه بعد النشر.'**
  String get replyFinal;

  /// No description provided for @replyPublished.
  ///
  /// In ar, this message translates to:
  /// **'تم نشر ردك.'**
  String get replyPublished;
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
