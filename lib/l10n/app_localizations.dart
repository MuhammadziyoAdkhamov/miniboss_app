import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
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
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('uz')];

  /// No description provided for @appTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tikuv sexi'**
  String get appTitle;

  /// No description provided for @commonSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In uz, this message translates to:
  /// **'Tahrirlash'**
  String get commonEdit;

  /// No description provided for @commonRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get commonRetry;

  /// No description provided for @commonAdd.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shish'**
  String get commonAdd;

  /// No description provided for @commonSearch.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv'**
  String get commonSearch;

  /// No description provided for @commonSaved.
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get commonSaved;

  /// No description provided for @commonYes.
  ///
  /// In uz, this message translates to:
  /// **'Ha'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q'**
  String get commonNo;

  /// No description provided for @commonBack.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get commonBack;

  /// No description provided for @commonRequired.
  ///
  /// In uz, this message translates to:
  /// **'Majburiy maydon'**
  String get commonRequired;

  /// No description provided for @commonLoading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda…'**
  String get commonLoading;

  /// No description provided for @commonEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali hech narsa yo\'q'**
  String get commonEmpty;

  /// No description provided for @commonAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi'**
  String get commonAll;

  /// No description provided for @commonMore.
  ///
  /// In uz, this message translates to:
  /// **'Yana'**
  String get commonMore;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirilsinmi?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteBody.
  ///
  /// In uz, this message translates to:
  /// **'{what} o\'chiriladi. Bu amalni qaytarib bo\'lmaydi.'**
  String confirmDeleteBody(String what);

  /// No description provided for @errorForbidden.
  ///
  /// In uz, this message translates to:
  /// **'Bu amalga ruxsatingiz yo\'q'**
  String get errorForbidden;

  /// No description provided for @errorServer.
  ///
  /// In uz, this message translates to:
  /// **'Serverda xato, keyinroq urinib ko\'ring'**
  String get errorServer;

  /// No description provided for @errorNetwork.
  ///
  /// In uz, this message translates to:
  /// **'Internet yo\'q'**
  String get errorNetwork;

  /// No description provided for @errorUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Kutilmagan xato'**
  String get errorUnknown;

  /// No description provided for @errorNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Topilmadi'**
  String get errorNotFound;

  /// No description provided for @offlineBanner.
  ///
  /// In uz, this message translates to:
  /// **'Internet yo\'q'**
  String get offlineBanner;

  /// No description provided for @readOnlyBanner.
  ///
  /// In uz, this message translates to:
  /// **'Faqat ko\'rish'**
  String get readOnlyBanner;

  /// No description provided for @moneySum.
  ///
  /// In uz, this message translates to:
  /// **'{amount} so\'m'**
  String moneySum(String amount);

  /// No description provided for @kgValue.
  ///
  /// In uz, this message translates to:
  /// **'{value} kg'**
  String kgValue(String value);

  /// No description provided for @loginTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get loginTitle;

  /// No description provided for @loginPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqami'**
  String get loginPhone;

  /// No description provided for @loginPhoneHint.
  ///
  /// In uz, this message translates to:
  /// **'90 000 00 00'**
  String get loginPhoneHint;

  /// No description provided for @loginPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get loginPassword;

  /// No description provided for @loginShowPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni ko\'rsatish'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni yashirish'**
  String get loginHidePassword;

  /// No description provided for @loginButton.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get loginButton;

  /// No description provided for @loginWrong.
  ///
  /// In uz, this message translates to:
  /// **'Login yoki parol noto\'g\'ri'**
  String get loginWrong;

  /// No description provided for @loginBlocked.
  ///
  /// In uz, this message translates to:
  /// **'15 daqiqadan keyin urinib ko\'ring'**
  String get loginBlocked;

  /// No description provided for @splashError.
  ///
  /// In uz, this message translates to:
  /// **'Serverga ulanib bo\'lmadi'**
  String get splashError;

  /// No description provided for @roleBoss.
  ///
  /// In uz, this message translates to:
  /// **'Boshliq'**
  String get roleBoss;

  /// No description provided for @roleHeadManager.
  ///
  /// In uz, this message translates to:
  /// **'Bosh manager'**
  String get roleHeadManager;

  /// No description provided for @roleAssistantManager.
  ///
  /// In uz, this message translates to:
  /// **'Yordamchi manager'**
  String get roleAssistantManager;

  /// No description provided for @roleStorekeeper.
  ///
  /// In uz, this message translates to:
  /// **'Omborchi'**
  String get roleStorekeeper;

  /// No description provided for @roleSeller.
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchi'**
  String get roleSeller;

  /// No description provided for @filialAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi'**
  String get filialAll;

  /// No description provided for @filialNone.
  ///
  /// In uz, this message translates to:
  /// **'Filialsiz'**
  String get filialNone;

  /// No description provided for @filialLabel.
  ///
  /// In uz, this message translates to:
  /// **'Filial'**
  String get filialLabel;

  /// No description provided for @sectionHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh ekran'**
  String get sectionHome;

  /// No description provided for @sectionStats.
  ///
  /// In uz, this message translates to:
  /// **'Statistika'**
  String get sectionStats;

  /// No description provided for @sectionProduction.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqarish'**
  String get sectionProduction;

  /// No description provided for @sectionWarehouse.
  ///
  /// In uz, this message translates to:
  /// **'Ombor'**
  String get sectionWarehouse;

  /// No description provided for @sectionRawMaterials.
  ///
  /// In uz, this message translates to:
  /// **'Xomashyo'**
  String get sectionRawMaterials;

  /// No description provided for @sectionExpenses.
  ///
  /// In uz, this message translates to:
  /// **'Xarajatlar'**
  String get sectionExpenses;

  /// No description provided for @sectionStock.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor mahsulot'**
  String get sectionStock;

  /// No description provided for @sectionWorkers.
  ///
  /// In uz, this message translates to:
  /// **'Hodimlar'**
  String get sectionWorkers;

  /// No description provided for @sectionModels.
  ///
  /// In uz, this message translates to:
  /// **'Modellar'**
  String get sectionModels;

  /// No description provided for @sectionPayroll.
  ///
  /// In uz, this message translates to:
  /// **'Oylik'**
  String get sectionPayroll;

  /// No description provided for @sectionSales.
  ///
  /// In uz, this message translates to:
  /// **'Sotuv'**
  String get sectionSales;

  /// No description provided for @sectionSellerStock.
  ///
  /// In uz, this message translates to:
  /// **'Zaxiram'**
  String get sectionSellerStock;

  /// No description provided for @sectionClients.
  ///
  /// In uz, this message translates to:
  /// **'Mijozlar'**
  String get sectionClients;

  /// No description provided for @sectionUsers.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchilar'**
  String get sectionUsers;

  /// No description provided for @sectionActivity.
  ///
  /// In uz, this message translates to:
  /// **'Faoliyat lentasi'**
  String get sectionActivity;

  /// No description provided for @sectionProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get sectionProfile;

  /// No description provided for @placeholderSoon.
  ///
  /// In uz, this message translates to:
  /// **'Bu bo\'lim keyingi bosqichda qo\'shiladi'**
  String get placeholderSoon;

  /// No description provided for @homeOpenBatches.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq partiyalar'**
  String get homeOpenBatches;

  /// No description provided for @homeTodayDone.
  ///
  /// In uz, this message translates to:
  /// **'Bugun bajarilgan ish'**
  String get homeTodayDone;

  /// No description provided for @homeWaitingAt.
  ///
  /// In uz, this message translates to:
  /// **'{stage}da kutayotgan'**
  String homeWaitingAt(String stage);

  /// No description provided for @homeRawLeft.
  ///
  /// In uz, this message translates to:
  /// **'Xomashyo qoldig\'i'**
  String get homeRawLeft;

  /// No description provided for @homeStockLeft.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor mahsulot qoldig\'i'**
  String get homeStockLeft;

  /// No description provided for @homeSellerStock.
  ///
  /// In uz, this message translates to:
  /// **'Zaxira'**
  String get homeSellerStock;

  /// No description provided for @homeTodaySales.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi sotuv'**
  String get homeTodaySales;

  /// No description provided for @qtyPcs.
  ///
  /// In uz, this message translates to:
  /// **'{n} dona'**
  String qtyPcs(String n);

  /// No description provided for @homeGreeting.
  ///
  /// In uz, this message translates to:
  /// **'Salom, {name}'**
  String homeGreeting(String name);

  /// No description provided for @profileChangePassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni o\'zgartirish'**
  String get profileChangePassword;

  /// No description provided for @profileLogout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get profileLogout;

  /// No description provided for @profileLogoutConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Ilovadan chiqilsinmi?'**
  String get profileLogoutConfirm;

  /// No description provided for @profileOldPassword.
  ///
  /// In uz, this message translates to:
  /// **'Eski parol'**
  String get profileOldPassword;

  /// No description provided for @profileNewPassword.
  ///
  /// In uz, this message translates to:
  /// **'Yangi parol'**
  String get profileNewPassword;

  /// No description provided for @profilePasswordChanged.
  ///
  /// In uz, this message translates to:
  /// **'Parol o\'zgartirildi'**
  String get profilePasswordChanged;

  /// No description provided for @passwordMin.
  ///
  /// In uz, this message translates to:
  /// **'Kamida 4 belgi'**
  String get passwordMin;

  /// No description provided for @usersEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali foydalanuvchi yo\'q'**
  String get usersEmpty;

  /// No description provided for @usersNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi foydalanuvchi'**
  String get usersNew;

  /// No description provided for @usersEditTitle.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi'**
  String get usersEditTitle;

  /// No description provided for @usersFullName.
  ///
  /// In uz, this message translates to:
  /// **'F.I.Sh.'**
  String get usersFullName;

  /// No description provided for @usersPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get usersPhone;

  /// No description provided for @usersPhoneHelper.
  ///
  /// In uz, this message translates to:
  /// **'Shu raqam bilan ilovaga kiriladi'**
  String get usersPhoneHelper;

  /// No description provided for @usersPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get usersPassword;

  /// No description provided for @usersRole.
  ///
  /// In uz, this message translates to:
  /// **'Rol'**
  String get usersRole;

  /// No description provided for @usersFilialAuto.
  ///
  /// In uz, this message translates to:
  /// **'Avtomatik: {name}'**
  String usersFilialAuto(String name);

  /// No description provided for @usersActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get usersActive;

  /// No description provided for @usersBlocked.
  ///
  /// In uz, this message translates to:
  /// **'Bloklangan'**
  String get usersBlocked;

  /// No description provided for @usersBlock.
  ///
  /// In uz, this message translates to:
  /// **'Bloklash'**
  String get usersBlock;

  /// No description provided for @usersUnblock.
  ///
  /// In uz, this message translates to:
  /// **'Blokdan chiqarish'**
  String get usersUnblock;

  /// No description provided for @usersBlockConfirm.
  ///
  /// In uz, this message translates to:
  /// **'{name} bloklansinmi? U ilovaga kira olmaydi.'**
  String usersBlockConfirm(String name);

  /// No description provided for @usersResetPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni tiklash'**
  String get usersResetPassword;

  /// No description provided for @usersResetPasswordDone.
  ///
  /// In uz, this message translates to:
  /// **'Yangi parol o\'rnatildi'**
  String get usersResetPasswordDone;

  /// No description provided for @usersFilterActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get usersFilterActive;

  /// No description provided for @usersFilterBlocked.
  ///
  /// In uz, this message translates to:
  /// **'Bloklangan'**
  String get usersFilterBlocked;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'uz':
      return AppL10nUz();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
