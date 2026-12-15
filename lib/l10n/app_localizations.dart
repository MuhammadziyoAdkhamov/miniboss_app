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
  /// **'Ochiq ishlar'**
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

  /// No description provided for @homeWaiting.
  ///
  /// In uz, this message translates to:
  /// **'kutmoqda'**
  String get homeWaiting;

  /// No description provided for @homeBatchesWaiting.
  ///
  /// In uz, this message translates to:
  /// **'ta ish bichilmagan'**
  String get homeBatchesWaiting;

  /// No description provided for @homeToday.
  ///
  /// In uz, this message translates to:
  /// **'bugun: {n}'**
  String homeToday(String n);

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

  /// No description provided for @batchAddLot.
  ///
  /// In uz, this message translates to:
  /// **'+ Yana mato'**
  String get batchAddLot;

  /// No description provided for @batchChangeModel.
  ///
  /// In uz, this message translates to:
  /// **'Modelni o\'zgartirish'**
  String get batchChangeModel;

  /// No description provided for @batchCut.
  ///
  /// In uz, this message translates to:
  /// **'Bichilgan'**
  String get batchCut;

  /// No description provided for @batchDone.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan'**
  String get batchDone;

  /// No description provided for @batchEditNote.
  ///
  /// In uz, this message translates to:
  /// **'Izohni o\'zgartirish'**
  String get batchEditNote;

  /// No description provided for @batchEmptyDone.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan ish yo\'q'**
  String get batchEmptyDone;

  /// No description provided for @batchEmptyOpen.
  ///
  /// In uz, this message translates to:
  /// **'Hozir ochiq bichuv yo\'q'**
  String get batchEmptyOpen;

  /// No description provided for @batchHistory.
  ///
  /// In uz, this message translates to:
  /// **'Yozuvlar tarixi'**
  String get batchHistory;

  /// No description provided for @batchHistoryEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali yozuv yo\'q'**
  String get batchHistoryEmpty;

  /// No description provided for @batchKg.
  ///
  /// In uz, this message translates to:
  /// **'Hajmi (kg)'**
  String get batchKg;

  /// No description provided for @batchKgLeft.
  ///
  /// In uz, this message translates to:
  /// **'Qoldiq: {kg}'**
  String batchKgLeft(String kg);

  /// No description provided for @batchLeft.
  ///
  /// In uz, this message translates to:
  /// **'qoldiq {kg}'**
  String batchLeft(String kg);

  /// No description provided for @batchLot.
  ///
  /// In uz, this message translates to:
  /// **'Mato'**
  String get batchLot;

  /// No description provided for @batchLotN.
  ///
  /// In uz, this message translates to:
  /// **'Mato {n}'**
  String batchLotN(int n);

  /// No description provided for @batchNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi bichuv'**
  String get batchNew;

  /// No description provided for @batchNoModel.
  ///
  /// In uz, this message translates to:
  /// **'Model tanlanmagan'**
  String get batchNoModel;

  /// No description provided for @batchNoRaw.
  ///
  /// In uz, this message translates to:
  /// **'Qoldig\'i bor mato yo\'q. Avval xomashyo qo\'shing.'**
  String get batchNoRaw;

  /// No description provided for @batchOpen.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq'**
  String get batchOpen;

  /// No description provided for @batchSearch.
  ///
  /// In uz, this message translates to:
  /// **'Model bo\'yicha qidiruv'**
  String get batchSearch;

  /// No description provided for @batchStatusCutting.
  ///
  /// In uz, this message translates to:
  /// **'Bichuvda'**
  String get batchStatusCutting;

  /// No description provided for @batchStatusDone.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan'**
  String get batchStatusDone;

  /// No description provided for @batchStatusProgress.
  ///
  /// In uz, this message translates to:
  /// **'Jarayonda'**
  String get batchStatusProgress;

  /// No description provided for @batchWhat.
  ///
  /// In uz, this message translates to:
  /// **'{name} ishi'**
  String batchWhat(String name);

  /// No description provided for @batchNewCut.
  ///
  /// In uz, this message translates to:
  /// **'Yangi bichuv'**
  String get batchNewCut;

  /// No description provided for @commonColor.
  ///
  /// In uz, this message translates to:
  /// **'Rangi'**
  String get commonColor;

  /// No description provided for @commonDate.
  ///
  /// In uz, this message translates to:
  /// **'Sana'**
  String get commonDate;

  /// No description provided for @commonName.
  ///
  /// In uz, this message translates to:
  /// **'Nomi'**
  String get commonName;

  /// No description provided for @commonNote.
  ///
  /// In uz, this message translates to:
  /// **'Izoh'**
  String get commonNote;

  /// No description provided for @costAvailable.
  ///
  /// In uz, this message translates to:
  /// **'Omborda'**
  String get costAvailable;

  /// No description provided for @costMaterialUnit.
  ///
  /// In uz, this message translates to:
  /// **'1 dona mato'**
  String get costMaterialUnit;

  /// No description provided for @costOverhead.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha xarajat'**
  String get costOverhead;

  /// No description provided for @costOverheadHint.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha xarajat, 1 dona uchun (so\'m)'**
  String get costOverheadHint;

  /// No description provided for @costOverheadUnit.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha xarajat (1 dona)'**
  String get costOverheadUnit;

  /// No description provided for @costProduced.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqarilgan'**
  String get costProduced;

  /// No description provided for @costSold.
  ///
  /// In uz, this message translates to:
  /// **'Sotilgan'**
  String get costSold;

  /// No description provided for @costTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tannarx'**
  String get costTitle;

  /// No description provided for @costUnit.
  ///
  /// In uz, this message translates to:
  /// **'1 dona tannarxi'**
  String get costUnit;

  /// No description provided for @costWagesUnit.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'limlar haqi (1 dona)'**
  String get costWagesUnit;

  /// No description provided for @defectWhat.
  ///
  /// In uz, this message translates to:
  /// **'Brak: {n} dona'**
  String defectWhat(int n);

  /// No description provided for @modelActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get modelActive;

  /// No description provided for @modelAddPart.
  ///
  /// In uz, this message translates to:
  /// **'+ Qism (nomini yozib Enter)'**
  String get modelAddPart;

  /// No description provided for @modelCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kamera'**
  String get modelCamera;

  /// No description provided for @modelDeactivated.
  ///
  /// In uz, this message translates to:
  /// **'Model ishlatilgan, nofaol qilindi'**
  String get modelDeactivated;

  /// No description provided for @modelDtf.
  ///
  /// In uz, this message translates to:
  /// **'DTF narxi (ixtiyoriy)'**
  String get modelDtf;

  /// No description provided for @modelEdit.
  ///
  /// In uz, this message translates to:
  /// **'Model'**
  String get modelEdit;

  /// No description provided for @modelEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali model yo\'q'**
  String get modelEmpty;

  /// No description provided for @modelExtra.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha xizmat'**
  String get modelExtra;

  /// No description provided for @modelExtraAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasiga bir xil'**
  String get modelExtraAll;

  /// No description provided for @modelGallery.
  ///
  /// In uz, this message translates to:
  /// **'Galereya'**
  String get modelGallery;

  /// No description provided for @modelInactive.
  ///
  /// In uz, this message translates to:
  /// **'Nofaol'**
  String get modelInactive;

  /// No description provided for @modelLabel.
  ///
  /// In uz, this message translates to:
  /// **'Model'**
  String get modelLabel;

  /// No description provided for @modelNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi model'**
  String get modelNew;

  /// No description provided for @modelParts.
  ///
  /// In uz, this message translates to:
  /// **'Qismlar'**
  String get modelParts;

  /// No description provided for @modelPrice.
  ///
  /// In uz, this message translates to:
  /// **'Narx (so\'m)'**
  String get modelPrice;

  /// No description provided for @modelStages.
  ///
  /// In uz, this message translates to:
  /// **'Bosqichlar narxi'**
  String get modelStages;

  /// No description provided for @modelUnitTotal.
  ///
  /// In uz, this message translates to:
  /// **'Bir dona uchun jami ish haqi'**
  String get modelUnitTotal;

  /// No description provided for @modelUnitWage.
  ///
  /// In uz, this message translates to:
  /// **'1 dona: {sum}'**
  String modelUnitWage(String sum);

  /// No description provided for @modelWhat.
  ///
  /// In uz, this message translates to:
  /// **'{name} modeli'**
  String modelWhat(String name);

  /// No description provided for @qtyLabel.
  ///
  /// In uz, this message translates to:
  /// **'Dona'**
  String get qtyLabel;

  /// No description provided for @rawEdit.
  ///
  /// In uz, this message translates to:
  /// **'Xomashyo'**
  String get rawEdit;

  /// No description provided for @rawEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali xomashyo yo\'q'**
  String get rawEmpty;

  /// No description provided for @rawInStock.
  ///
  /// In uz, this message translates to:
  /// **'Qoldig\'i bor'**
  String get rawInStock;

  /// No description provided for @rawKg.
  ///
  /// In uz, this message translates to:
  /// **'Hajmi (kg)'**
  String get rawKg;

  /// No description provided for @rawNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi xomashyo'**
  String get rawNew;

  /// No description provided for @rawPrice.
  ///
  /// In uz, this message translates to:
  /// **'1 kg narxi'**
  String get rawPrice;

  /// No description provided for @rawRate.
  ///
  /// In uz, this message translates to:
  /// **'kurs {rate}'**
  String rawRate(String rate);

  /// No description provided for @rawRateError.
  ///
  /// In uz, this message translates to:
  /// **'Kursni olib bo\'lmadi'**
  String get rawRateError;

  /// No description provided for @rawWhat.
  ///
  /// In uz, this message translates to:
  /// **'{name}, {kg}'**
  String rawWhat(String name, String kg);

  /// No description provided for @stageAddWorker.
  ///
  /// In uz, this message translates to:
  /// **'+ Yana hodim'**
  String get stageAddWorker;

  /// No description provided for @stageBrak.
  ///
  /// In uz, this message translates to:
  /// **'Brak'**
  String get stageBrak;

  /// No description provided for @stageBrakButton.
  ///
  /// In uz, this message translates to:
  /// **'Brak'**
  String get stageBrakButton;

  /// No description provided for @stageDone.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi'**
  String get stageDone;

  /// No description provided for @stageDoneButton.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi'**
  String get stageDoneButton;

  /// No description provided for @stageMax.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'pi bilan {n}'**
  String stageMax(String n);

  /// No description provided for @stageNoWorkers.
  ///
  /// In uz, this message translates to:
  /// **'Faol {position} yo\'q. Avval Hodimlarga qo\'shing.'**
  String stageNoWorkers(String position);

  /// No description provided for @stageSkipped.
  ///
  /// In uz, this message translates to:
  /// **'o\'tkazib yuboriladi'**
  String get stageSkipped;

  /// No description provided for @stageToStock.
  ///
  /// In uz, this message translates to:
  /// **'Omborga tushdi: {n} dona'**
  String stageToStock(String n);

  /// No description provided for @stageWaiting.
  ///
  /// In uz, this message translates to:
  /// **'Kutmoqda'**
  String get stageWaiting;

  /// No description provided for @workWhat.
  ///
  /// In uz, this message translates to:
  /// **'{name}: {n} dona'**
  String workWhat(String name, int n);

  /// No description provided for @workerActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get workerActive;

  /// No description provided for @workerEdit.
  ///
  /// In uz, this message translates to:
  /// **'Hodim'**
  String get workerEdit;

  /// No description provided for @workerEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali hodim yo\'q'**
  String get workerEmpty;

  /// No description provided for @workerFire.
  ///
  /// In uz, this message translates to:
  /// **'Ishdan bo\'shatish'**
  String get workerFire;

  /// No description provided for @workerFireConfirm.
  ///
  /// In uz, this message translates to:
  /// **'{name} ishdan bo\'shatilsinmi? Eski hisoblari saqlanadi.'**
  String workerFireConfirm(String name);

  /// No description provided for @workerFired.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'shagan'**
  String get workerFired;

  /// No description provided for @workerFiredAt.
  ///
  /// In uz, this message translates to:
  /// **'bo\'shagan: {date}'**
  String workerFiredAt(String date);

  /// No description provided for @workerHired.
  ///
  /// In uz, this message translates to:
  /// **'Ishga kirgan sana'**
  String get workerHired;

  /// No description provided for @workerLabel.
  ///
  /// In uz, this message translates to:
  /// **'Hodim'**
  String get workerLabel;

  /// No description provided for @workerNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi hodim'**
  String get workerNew;

  /// No description provided for @workerPosition.
  ///
  /// In uz, this message translates to:
  /// **'Lavozim'**
  String get workerPosition;

  /// No description provided for @workerRestore.
  ///
  /// In uz, this message translates to:
  /// **'Ishga qaytarish'**
  String get workerRestore;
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
