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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('uz'),
    Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Mini BOSS'**
  String get appTitle;

  /// No description provided for @chooseAccount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кириш учун ҳисобингизни танланг'**
  String get chooseAccount;

  /// No description provided for @addAccount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бошқа ҳисоб'**
  String get addAccount;

  /// No description provided for @phone.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Телефон'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Парол'**
  String get password;

  /// No description provided for @loginBtn.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кириш'**
  String get loginBtn;

  /// No description provided for @serverAddress.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сервер манзили'**
  String get serverAddress;

  /// No description provided for @language.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тил'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кўриниш'**
  String get appearance;

  /// No description provided for @themeLight.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Оқ'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қора'**
  String get themeDark;

  /// No description provided for @themeBlackGold.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қора ва тилларанг'**
  String get themeBlackGold;

  /// No description provided for @langCyrl.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ўзбекча (кирилл)'**
  String get langCyrl;

  /// No description provided for @langLatn.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Oʻzbekcha (lotin)'**
  String get langLatn;

  /// No description provided for @roleBos.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бошлиқ'**
  String get roleBos;

  /// No description provided for @roleAdmin.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Асосий бошқарувчи'**
  String get roleAdmin;

  /// No description provided for @roleManager.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бошқарувчи'**
  String get roleManager;

  /// No description provided for @branchN.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n}-филиал'**
  String branchN(Object n);

  /// No description provided for @quickLogin.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Намойиш режими — маълумот сақланмайди'**
  String get quickLogin;

  /// No description provided for @byBranches.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Филиаллар бўйича'**
  String get byBranches;

  /// No description provided for @revenue.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тушум: {sum} сўм'**
  String revenue(Object sum);

  /// No description provided for @readyStock.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тайёр маҳсулот'**
  String get readyStock;

  /// No description provided for @newSale.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотув ёзиш'**
  String get newSale;

  /// No description provided for @writer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ёзган: {name}'**
  String writer(Object name);

  /// No description provided for @roleSeller.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотувчи'**
  String get roleSeller;

  /// No description provided for @roleWarehouse.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Омборчи'**
  String get roleWarehouse;

  /// No description provided for @roleTailor.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ишчи'**
  String get roleTailor;

  /// No description provided for @pinSet.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'PIN ўрнатинг'**
  String get pinSet;

  /// No description provided for @pinRepeat.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'PIN-ни такрорланг'**
  String get pinRepeat;

  /// No description provided for @pinEnter.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'PIN-ни киритинг'**
  String get pinEnter;

  /// No description provided for @pinWrong.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'PIN нотўғри. Қолган уриниш: {n}'**
  String pinWrong(Object n);

  /// No description provided for @pinMismatch.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'PIN-лар мос келмади'**
  String get pinMismatch;

  /// No description provided for @pinForgot.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'PIN-ни унутдим'**
  String get pinForgot;

  /// No description provided for @pinSkip.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳозирча керак эмас'**
  String get pinSkip;

  /// No description provided for @errNetwork.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Интернет билан боғланиб бўлмади'**
  String get errNetwork;

  /// No description provided for @errUnauthorized.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сессия тугади. Қайта киринг'**
  String get errUnauthorized;

  /// No description provided for @errNotFound.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Топилмади'**
  String get errNotFound;

  /// No description provided for @errTooLarge.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳажм катта'**
  String get errTooLarge;

  /// No description provided for @errValidation.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Маълумот нотўғри. Администраторга айтинг'**
  String get errValidation;

  /// No description provided for @errServer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сервер хатоси. Хато рақами: {id}'**
  String errServer(Object id);

  /// No description provided for @errDbDown.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сервер вақтинча ишламаяпти. Кейинроқ уриниб кўринг'**
  String get errDbDown;

  /// No description provided for @errTooMany.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жуда кўп уриниш. {seconds} сония кутинг'**
  String errTooMany(Object seconds);

  /// No description provided for @errUnknown.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Номаълум хато'**
  String get errUnknown;

  /// No description provided for @save.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сақлаш'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бекор қилиш'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Орқага'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қайта уриниш'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Юкланмоқда…'**
  String get loading;

  /// No description provided for @noData.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Маълумот йўқ'**
  String get noData;

  /// No description provided for @logout.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Чиқиш'**
  String get logout;

  /// No description provided for @yes.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳа'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Йўқ'**
  String get no;

  /// No description provided for @delete.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ўчириш'**
  String get delete;

  /// No description provided for @deleted.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ўчирилди'**
  String get deleted;

  /// No description provided for @deleteModelQuestion.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Модел ўчирилсинми?'**
  String get deleteModelQuestion;

  /// No description provided for @holdToEdit.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ўзгартириш учун босиб туринг'**
  String get holdToEdit;

  /// No description provided for @tapToEdit.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ўзгартириш ёки ўчириш учун ёзувни босинг'**
  String get tapToEdit;

  /// No description provided for @writtenByYou.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сиз ёзган: {n} ёзув'**
  String writtenByYou(Object n);

  /// No description provided for @inStock.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Омборда'**
  String get inStock;

  /// No description provided for @models.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Моделлар'**
  String get models;

  /// No description provided for @otherDepartments.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бошқа бўлимлар'**
  String get otherDepartments;

  /// No description provided for @allDepartments.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Барча бўлимлар'**
  String get allDepartments;

  /// No description provided for @deleteQuestionNamed.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'«{name}» ўчирилсинми?'**
  String deleteQuestionNamed(Object name);

  /// No description provided for @edit.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Таҳрирлаш'**
  String get edit;

  /// No description provided for @search.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қидириш'**
  String get search;

  /// No description provided for @today.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бугун'**
  String get today;

  /// No description provided for @todayWorkVolume.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бугун киритилган иш'**
  String get todayWorkVolume;

  /// No description provided for @production.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ишлаб чиқариш'**
  String get production;

  /// No description provided for @saved.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сақланди'**
  String get saved;

  /// No description provided for @queued.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Навбатга қўшилди, интернет келганда юборилади'**
  String get queued;

  /// No description provided for @offline.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Оффлайн'**
  String get offline;

  /// No description provided for @rejectedBanner.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та ёзув серверга қабул қилинмади — босинг'**
  String rejectedBanner(Object n);

  /// No description provided for @logoutUnsent.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та ёзув серверга юборилмаган. Чиқсангиз улар ўчиб кетади. Барибир чиқилсинми?'**
  String logoutUnsent(Object n);

  /// No description provided for @tapToCorrect.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қолдиқни тузатиш учун матони босинг'**
  String get tapToCorrect;

  /// No description provided for @actualStock.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'ҳақиқий қолдиқ'**
  String get actualStock;

  /// No description provided for @correctReason.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тузатиш сабаби'**
  String get correctReason;

  /// No description provided for @remainsAfter.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қолади: {v}'**
  String remainsAfter(Object v);

  /// No description provided for @unsent.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Юборилмаганлар'**
  String get unsent;

  /// No description provided for @stageBichuv.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бичув'**
  String get stageBichuv;

  /// No description provided for @stageTikuv.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тикув'**
  String get stageTikuv;

  /// No description provided for @stageUpakovka.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Упаковка'**
  String get stageUpakovka;

  /// No description provided for @workerBichuv.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бичувчи'**
  String get workerBichuv;

  /// No description provided for @workerTikuv.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тикувчи'**
  String get workerTikuv;

  /// No description provided for @workerUpakovka.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Упаковкачи'**
  String get workerUpakovka;

  /// No description provided for @partKostyum.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Костюм'**
  String get partKostyum;

  /// No description provided for @partIshton.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Иштон'**
  String get partIshton;

  /// No description provided for @partKofta.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кўйлак'**
  String get partKofta;

  /// No description provided for @orderLeft.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қолди: {n}'**
  String orderLeft(Object n);

  /// No description provided for @orderComplete.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бажарилди'**
  String get orderComplete;

  /// No description provided for @newEntry.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Янги ёзув'**
  String get newEntry;

  /// No description provided for @dayTotal.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кунлик жами: {n} та'**
  String dayTotal(Object n);

  /// No description provided for @entries.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ёзувлар'**
  String get entries;

  /// No description provided for @noEntriesDay.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бу кунда ёзув йўқ'**
  String get noEntriesDay;

  /// No description provided for @pcs.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та'**
  String pcs(Object n);

  /// No description provided for @pcsShort.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та'**
  String pcsShort(Object n);

  /// No description provided for @mainStore.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кичик омбор'**
  String get mainStore;

  /// No description provided for @cutStock.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бичилган'**
  String get cutStock;

  /// No description provided for @todayPlus.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'бугун +{n}'**
  String todayPlus(Object n);

  /// No description provided for @notPassedTo.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{step}га ўтмаган'**
  String notPassedTo(Object step);

  /// No description provided for @packedTodayCaption.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'бугун қадоқланди'**
  String get packedTodayCaption;

  /// No description provided for @readyForSaleCaption.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'қадоқланган, сотувга тайёр'**
  String get readyForSaleCaption;

  /// No description provided for @partLabelMulti.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қисмлар (бир нечтасини танлаш мумкин)'**
  String get partLabelMulti;

  /// No description provided for @allTimePcs.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'бошидан бери {n} та'**
  String allTimePcs(Object n);

  /// No description provided for @ringsTitle.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бичилганга нисбатан, бошидан бери'**
  String get ringsTitle;

  /// No description provided for @leftPcs.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'қолди {n} та'**
  String leftPcs(Object n);

  /// No description provided for @todayPcs.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'бугун {n} та'**
  String todayPcs(Object n);

  /// No description provided for @activeCount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та фаол'**
  String activeCount(Object n);

  /// No description provided for @todayPurchasesTitle.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бугунги бозорлик'**
  String get todayPurchasesTitle;

  /// No description provided for @purchasesCountToday.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'бугун {n} та харид'**
  String purchasesCountToday(Object n);

  /// No description provided for @profitExpense.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Фойда ва харажат'**
  String get profitExpense;

  /// No description provided for @ok.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тайёр'**
  String get ok;

  /// No description provided for @add.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қўшиш'**
  String get add;

  /// No description provided for @confirm.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тасдиқлаш'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ёпиш'**
  String get close;

  /// No description provided for @all.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳаммаси'**
  String get all;

  /// No description provided for @more.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Яна'**
  String get more;

  /// No description provided for @profile.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Профил'**
  String get profile;

  /// No description provided for @from.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Дан'**
  String get from;

  /// No description provided for @to.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Гача'**
  String get to;

  /// No description provided for @demoMode.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Намойиш режими (сервер керак эмас)'**
  String get demoMode;

  /// No description provided for @som.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'сўм'**
  String get som;

  /// No description provided for @kg.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'кг'**
  String get kg;

  /// No description provided for @meter.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'метр'**
  String get meter;

  /// No description provided for @dashboard.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бош саҳифа'**
  String get dashboard;

  /// No description provided for @warehouse.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Омбор'**
  String get warehouse;

  /// No description provided for @staff.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ходимлар'**
  String get staff;

  /// No description provided for @reports.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳисоботлар'**
  String get reports;

  /// No description provided for @orders.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Заказлар'**
  String get orders;

  /// No description provided for @salary.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ойлик'**
  String get salary;

  /// No description provided for @mySalary.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ойлигим'**
  String get mySalary;

  /// No description provided for @myWork.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Менинг ишим'**
  String get myWork;

  /// No description provided for @mySales.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Менинг сотувларим'**
  String get mySales;

  /// No description provided for @homeDepartments.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бўлимлар'**
  String get homeDepartments;

  /// No description provided for @toSales.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотувга'**
  String get toSales;

  /// No description provided for @saleHandoff.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотувга бериш'**
  String get saleHandoff;

  /// No description provided for @orderTitle.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Заказ: {model}'**
  String orderTitle(Object model);

  /// No description provided for @ordersLeft.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та қолди'**
  String ordersLeft(Object n);

  /// No description provided for @overdueOrders.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кечиккан заказлар: {n}'**
  String overdueOrders(Object n);

  /// No description provided for @unpricedWork.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нархсиз ёзувлар: {n}'**
  String unpricedWork(Object n);

  /// No description provided for @todayGiven.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бугун бердим'**
  String get todayGiven;

  /// No description provided for @todayWritten.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бугун ёзганларим'**
  String get todayWritten;

  /// No description provided for @entriesSummary.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{entries} ёзув · {quantity} та'**
  String entriesSummary(Object entries, Object quantity);

  /// No description provided for @workWriteTitle.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Иш ёзиш'**
  String get workWriteTitle;

  /// No description provided for @department.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бўлим'**
  String get department;

  /// No description provided for @worker.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ишчи'**
  String get worker;

  /// No description provided for @workersCount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} ишчи'**
  String workersCount(Object n);

  /// No description provided for @model.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Модель'**
  String get model;

  /// No description provided for @itemType.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тури'**
  String get itemType;

  /// No description provided for @color.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ранги'**
  String get color;

  /// No description provided for @size.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Размери'**
  String get size;

  /// No description provided for @quantityQuestion.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нечта?'**
  String get quantityQuestion;

  /// No description provided for @note.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Изоҳ'**
  String get note;

  /// No description provided for @chooseOrder.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Заказ (ихтиёрий)'**
  String get chooseOrder;

  /// No description provided for @noOrder.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Заказсиз'**
  String get noOrder;

  /// No description provided for @chooseWorkerFirst.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Аввал ишчини танланг'**
  String get chooseWorkerFirst;

  /// No description provided for @chooseProductFirst.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Аввал маҳсулотни танланг'**
  String get chooseProductFirst;

  /// No description provided for @editQuantity.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сонини ўзгартириш'**
  String get editQuantity;

  /// No description provided for @deleteQuestion.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ёзув ўчирилсинми?'**
  String get deleteQuestion;

  /// No description provided for @customerQuestion.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кимга берилди?'**
  String get customerQuestion;

  /// No description provided for @newCustomer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Янги мижоз'**
  String get newCustomer;

  /// No description provided for @customerName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мижоз номи'**
  String get customerName;

  /// No description provided for @searchCustomer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мижозни қидириш'**
  String get searchCustomer;

  /// No description provided for @stockLeft.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Омборда: {stock} та → Қолади: {left} та'**
  String stockLeft(Object left, Object stock);

  /// No description provided for @stockEmpty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Омборда йўқ'**
  String get stockEmpty;

  /// No description provided for @notEnough.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Омборда етарли эмас'**
  String get notEnough;

  /// No description provided for @unitPrice.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нархи (1 дона)'**
  String get unitPrice;

  /// No description provided for @setPrice.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'1 комплект иш ҳақи'**
  String get setPrice;

  /// No description provided for @setPriceAction.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Комплект нархини белгилаш'**
  String get setPriceAction;

  /// No description provided for @priceMustBePositive.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Комплект иш ҳақи 0 дан катта бўлиши керак.'**
  String get priceMustBePositive;

  /// No description provided for @setPriceHint.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳар бир босқич ишчиси 1 комплект (иштон + кофта + костюм) учун шу нархни олади. Нарх қисмларга ўзи бўлинади.'**
  String get setPriceHint;

  /// No description provided for @departmentsNeedBranch.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Аввал ҳар бир бўлимни ўз филиалига бириктиринг, кейин комплект нархини киритинг.'**
  String get departmentsNeedBranch;

  /// No description provided for @noPriceTargets.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нархни тақсимлаш учун бўлим ва маҳсулот қисмлари керак.'**
  String get noPriceTargets;

  /// No description provided for @totalSum.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жами: {sum} сўм'**
  String totalSum(Object sum);

  /// No description provided for @customers.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мижозлар'**
  String get customers;

  /// No description provided for @fabricReceived.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мато келди'**
  String get fabricReceived;

  /// No description provided for @toCutting.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бичувга'**
  String get toCutting;

  /// No description provided for @defectWrite.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Брак ёзиш'**
  String get defectWrite;

  /// No description provided for @stockTab.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қолдиқ'**
  String get stockTab;

  /// No description provided for @fabricStock.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Омборда бор:'**
  String get fabricStock;

  /// No description provided for @fabricStep1.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'1. Қайси мато?'**
  String get fabricStep1;

  /// No description provided for @fabricStep2.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'2. Неча {unit}?'**
  String fabricStep2(Object unit);

  /// No description provided for @fabricStep3.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'3. 1 {unit} нархи:'**
  String fabricStep3(Object unit);

  /// No description provided for @fabricCalc.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{qty} {unit} × {price} = {sum} сўм'**
  String fabricCalc(Object price, Object qty, Object sum, Object unit);

  /// No description provided for @fabricQty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Миқдори'**
  String get fabricQty;

  /// No description provided for @branchRequired.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сақлашдан олдин филиални танланг'**
  String get branchRequired;

  /// No description provided for @branchNotAssigned.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Аккаунтга филиал бириктирилмаган'**
  String get branchNotAssigned;

  /// No description provided for @branchUnavailable.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Филиаллар рўйхати топилмади'**
  String get branchUnavailable;

  /// No description provided for @specificDate.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Аниқ сана'**
  String get specificDate;

  /// No description provided for @previousDay.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Олдинги кун'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кейинги кун'**
  String get nextDay;

  /// No description provided for @fabricGeneral.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Умумий'**
  String get fabricGeneral;

  /// No description provided for @historySubtitle.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'15 кунлик ойлик ва ҳисоб'**
  String get historySubtitle;

  /// No description provided for @partPrices.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қисм нархи (ҳамма бўлимга)'**
  String get partPrices;

  /// No description provided for @variesByDept.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'бўлимда ҳар хил'**
  String get variesByDept;

  /// No description provided for @byDepartmentHint.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Пастда — бўлим бўйича алоҳида нарх (босиб ўзгартиринг).'**
  String get byDepartmentHint;

  /// No description provided for @partPriceAll.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{part} — 1 дона нархи'**
  String partPriceAll(Object part);

  /// No description provided for @salaryEarned.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳисобланган ойлик'**
  String get salaryEarned;

  /// No description provided for @salaryLeft.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қолдиқ (берилмаган)'**
  String get salaryLeft;

  /// No description provided for @workersLabel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ишчилар'**
  String get workersLabel;

  /// No description provided for @piecesLabel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жами дона'**
  String get piecesLabel;

  /// No description provided for @salaryNeedsServer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сумма серверда рухсат очилгач кўринади; ҳозир дона сони.'**
  String get salaryNeedsServer;

  /// No description provided for @noEntriesPeriod.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бу даврда ёзув йўқ'**
  String get noEntriesPeriod;

  /// No description provided for @byWorkers.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ишчилар бўйича'**
  String get byWorkers;

  /// No description provided for @mainFabricStore.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Асосий омбор (мато)'**
  String get mainFabricStore;

  /// No description provided for @notGivenToCutting.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'бичувга берилмаган'**
  String get notGivenToCutting;

  /// No description provided for @transferQty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нечта қўйилсин?'**
  String get transferQty;

  /// No description provided for @inPackagingWaiting.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тикувда {n} та мол турибди'**
  String inPackagingWaiting(Object n);

  /// No description provided for @nothingToTransfer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тикувда ўтказиладиган мол йўқ'**
  String get nothingToTransfer;

  /// No description provided for @transferAll.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳаммасини Кичик омборга ўтказиш'**
  String get transferAll;

  /// No description provided for @transferAllAsk.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тикувдаги {n} та мол Кичик омборга ўтказилсинми? Тикув 0 га тушади.'**
  String transferAllAsk(Object n);

  /// No description provided for @fromPackaging.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тикувдан'**
  String get fromPackaging;

  /// No description provided for @fabricLength.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Узунлиги'**
  String get fabricLength;

  /// No description provided for @fabricWidth.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Эни'**
  String get fabricWidth;

  /// No description provided for @fabricCount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сони'**
  String get fabricCount;

  /// No description provided for @pcsUnit.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'та'**
  String get pcsUnit;

  /// No description provided for @period.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Давр'**
  String get period;

  /// No description provided for @salaryTotal.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жами тўланади:'**
  String get salaryTotal;

  /// No description provided for @balanceAmount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қолдиқ: {sum} сўм'**
  String balanceAmount(Object sum);

  /// No description provided for @excelDownload.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Excelга юклаш'**
  String get excelDownload;

  /// No description provided for @excelDone.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Excel файл тайёр'**
  String get excelDone;

  /// No description provided for @earned.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳисобланган'**
  String get earned;

  /// No description provided for @bonus.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бонус'**
  String get bonus;

  /// No description provided for @penalty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жарима'**
  String get penalty;

  /// No description provided for @paidLabel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тўланган'**
  String get paidLabel;

  /// No description provided for @balanceLabel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Берилиши керак'**
  String get balanceLabel;

  /// No description provided for @payNow.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тўланди'**
  String get payNow;

  /// No description provided for @payAmount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сумма'**
  String get payAmount;

  /// No description provided for @advance.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Аванс'**
  String get advance;

  /// No description provided for @monthlyPay.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ойлик'**
  String get monthlyPay;

  /// No description provided for @cash.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нақд'**
  String get cash;

  /// No description provided for @card.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Карта'**
  String get card;

  /// No description provided for @closePeriod.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Давр ёпилсин'**
  String get closePeriod;

  /// No description provided for @reopenPeriod.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Давр қайта очилсин'**
  String get reopenPeriod;

  /// No description provided for @periodClosed.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Давр ёпиқ'**
  String get periodClosed;

  /// No description provided for @periodOpen.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Давр очиқ'**
  String get periodOpen;

  /// No description provided for @unpricedWarning.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нархи қўйилмаган ёзувлар: {n}'**
  String unpricedWarning(Object n);

  /// No description provided for @piecesWorked.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та'**
  String piecesWorked(Object n);

  /// No description provided for @noPeriods.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Давр ёпилмаган'**
  String get noPeriods;

  /// No description provided for @plan.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Режа'**
  String get plan;

  /// No description provided for @ready.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тайёр'**
  String get ready;

  /// No description provided for @sold.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотилган'**
  String get sold;

  /// No description provided for @deadline.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Муддат'**
  String get deadline;

  /// No description provided for @statusNew.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Янги'**
  String get statusNew;

  /// No description provided for @statusActive.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жараёнда'**
  String get statusActive;

  /// No description provided for @statusDone.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тугади'**
  String get statusDone;

  /// No description provided for @statusCancelled.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бекор'**
  String get statusCancelled;

  /// No description provided for @overdue.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кечиккан'**
  String get overdue;

  /// No description provided for @newOrder.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Янги заказ'**
  String get newOrder;

  /// No description provided for @planQty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Режа сони'**
  String get planQty;

  /// No description provided for @stagesTitle.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Босқичлар бўйича'**
  String get stagesTitle;

  /// No description provided for @orderLabel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Заказ'**
  String get orderLabel;

  /// No description provided for @planByColors.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Режа сони (рангларнинг йиғиндиси)'**
  String get planByColors;

  /// No description provided for @composition.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Таркиби'**
  String get composition;

  /// No description provided for @addStaff.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ходим қўшиш'**
  String get addStaff;

  /// No description provided for @fullName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ф.И.Ш.'**
  String get fullName;

  /// No description provided for @role.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Лавозим'**
  String get role;

  /// No description provided for @blocked.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Блокланган'**
  String get blocked;

  /// No description provided for @active.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Фаол'**
  String get active;

  /// No description provided for @block.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Блоклаш'**
  String get block;

  /// No description provided for @activate.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Фаоллаштириш'**
  String get activate;

  /// No description provided for @resetPassword.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Паролни тиклаш'**
  String get resetPassword;

  /// No description provided for @forceLogout.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳамма қурилмадан чиқариш'**
  String get forceLogout;

  /// No description provided for @monthlySalary.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Белгиланган ойлик'**
  String get monthlySalary;

  /// No description provided for @newPassword.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Янги парол'**
  String get newPassword;

  /// No description provided for @productionReport.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ишлаб чиқариш'**
  String get productionReport;

  /// No description provided for @salesReport.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотув'**
  String get salesReport;

  /// No description provided for @fabricReport.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мато'**
  String get fabricReport;

  /// No description provided for @totalPieces.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жами дона'**
  String get totalPieces;

  /// No description provided for @byDays.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кунлар бўйича'**
  String get byDays;

  /// No description provided for @firstName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Исм'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Фамилия'**
  String get lastName;

  /// No description provided for @birthDate.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Туғилган сана'**
  String get birthDate;

  /// No description provided for @address.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Манзил'**
  String get address;

  /// No description provided for @extraPhone.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қўшимча телефон'**
  String get extraPhone;

  /// No description provided for @changePassword.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Паролни ўзгартириш'**
  String get changePassword;

  /// No description provided for @passwords.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Пароллар'**
  String get passwords;

  /// No description provided for @passwordsHint.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ходимни босинг ва янги парол беринг'**
  String get passwordsHint;

  /// No description provided for @newPasswordFor.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{name}: янги парол'**
  String newPasswordFor(Object name);

  /// No description provided for @oldPassword.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Эски парол'**
  String get oldPassword;

  /// No description provided for @changePin.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'PIN-ни ўзгартириш'**
  String get changePin;

  /// No description provided for @phoneReadonly.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Телефонни фақат бошлиқ ўзгартиради'**
  String get phoneReadonly;

  /// No description provided for @serverNotConnected.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бу амал серверга уланганда ишлайди'**
  String get serverNotConnected;

  /// No description provided for @orderCancelQuestion.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Заказ бекор қилинсинми?'**
  String get orderCancelQuestion;

  /// No description provided for @orderDoneQuestion.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Заказ тугади деб белгилансинми?'**
  String get orderDoneQuestion;

  /// No description provided for @excel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Excel'**
  String get excel;

  /// No description provided for @mySalesShort.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотувларим'**
  String get mySalesShort;

  /// No description provided for @chooseMissing.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Танланг: {fields}'**
  String chooseMissing(Object fields);

  /// No description provided for @savedEntry.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сақланди: {name} · {n} та'**
  String savedEntry(Object n, Object name);

  /// No description provided for @takeAll.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳаммаси: {n} та'**
  String takeAll(Object n);

  /// No description provided for @addColor.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ранг қўшиш'**
  String get addColor;

  /// No description provided for @addWork.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Иш қўшиш'**
  String get addWork;

  /// No description provided for @workName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Иш номи'**
  String get workName;

  /// No description provided for @addModel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Модел қўшиш'**
  String get addModel;

  /// No description provided for @modelCodeOrName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Модел рақами ёки номи'**
  String get modelCodeOrName;

  /// No description provided for @modelCodeHint.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Масалан: 1101 — Туяқушча'**
  String get modelCodeHint;

  /// No description provided for @pickModel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Моделни танланг'**
  String get pickModel;

  /// No description provided for @pickColor.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Рангни танланг'**
  String get pickColor;

  /// No description provided for @noWorkYet.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳали иш ёзилмаган'**
  String get noWorkYet;

  /// No description provided for @pieceRate.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'1 дона: {price} сўм'**
  String pieceRate(Object price);

  /// No description provided for @workFormula.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{quantity} та × {price} = {sum} сўм'**
  String workFormula(Object price, Object quantity, Object sum);

  /// No description provided for @workTotal.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жами: {quantity} та'**
  String workTotal(Object quantity);

  /// No description provided for @workDone.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қилган иши'**
  String get workDone;

  /// No description provided for @onlyOwnTodayEntry.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Фақат ўзингиз ёзган бугунги ёзувни ўзгартира оласиз'**
  String get onlyOwnTodayEntry;

  /// No description provided for @branchLabel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Филиал'**
  String get branchLabel;

  /// No description provided for @addFabric.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мато қўшиш'**
  String get addFabric;

  /// No description provided for @otherCustomer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бошқа харидор'**
  String get otherCustomer;

  /// No description provided for @pickCustomerFirst.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кимга берилганини танланг'**
  String get pickCustomerFirst;

  /// No description provided for @partLabel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қисми'**
  String get partLabel;

  /// No description provided for @forceLogoutQuestion.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'«{name}» ҳамма қурилмадан чиқарилсинми?'**
  String forceLogoutQuestion(Object name);

  /// No description provided for @passwordMin8.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Парол камида 8 белги бўлсин'**
  String get passwordMin8;

  /// No description provided for @done.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бажарилди'**
  String get done;

  /// No description provided for @pieceRates.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ишбай нархлар'**
  String get pieceRates;

  /// No description provided for @pieceRateAsk.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нарх?'**
  String get pieceRateAsk;

  /// No description provided for @pieceRatesHint.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'1 дона учун иш ҳақи. Ўзгартириш учун босинг'**
  String get pieceRatesHint;

  /// No description provided for @allBranches.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳамма филиал'**
  String get allBranches;

  /// No description provided for @addBranch.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Филиал қўшиш'**
  String get addBranch;

  /// No description provided for @pickColorOptional.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ранги (ихтиёрий)'**
  String get pickColorOptional;

  /// No description provided for @modelNamed.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Модель {name}'**
  String modelNamed(Object name);

  /// No description provided for @sizeNamed.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'размер {name}'**
  String sizeNamed(Object name);

  /// No description provided for @noRateYet.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нарх қўйилмаган'**
  String get noRateYet;

  /// No description provided for @salesAll.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотувлар'**
  String get salesAll;

  /// No description provided for @notSent.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Юборилмаган'**
  String get notSent;

  /// No description provided for @offlineCached.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Интернет йўқ — охирги сақланган маълумот'**
  String get offlineCached;

  /// No description provided for @layersNote.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{perLayer} × {layers} қават'**
  String layersNote(Object layers, Object perLayer);

  /// No description provided for @addPart.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Янги қисм'**
  String get addPart;

  /// No description provided for @partNameHint.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Масалан: кофта, иштон'**
  String get partNameHint;

  /// No description provided for @pickPartFirst.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қисмни танланг'**
  String get pickPartFirst;

  /// No description provided for @layerCalc.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қават ҳисоби'**
  String get layerCalc;

  /// No description provided for @perLayer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'1 қаватда'**
  String get perLayer;

  /// No description provided for @layerCount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қават сони'**
  String get layerCount;

  /// No description provided for @estimateQty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тахминан: {count} та'**
  String estimateQty(Object count);

  /// No description provided for @actualQty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳақиқий сони'**
  String get actualQty;

  /// No description provided for @qtyDiff.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Фарқ: {diff} та'**
  String qtyDiff(Object diff);

  /// No description provided for @modelPhoto.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Модел расми'**
  String get modelPhoto;

  /// No description provided for @addPhoto.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Расм қўшиш'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Расмни алмаштириш'**
  String get changePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Камера'**
  String get takePhoto;

  /// No description provided for @fromGallery.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Галерея'**
  String get fromGallery;

  /// No description provided for @photoSaved.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Расм сақланди'**
  String get photoSaved;

  /// No description provided for @photoTooBig.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Расм 5 МБ дан катта'**
  String get photoTooBig;

  /// No description provided for @auditLog.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ўзгаришлар тарихи'**
  String get auditLog;

  /// No description provided for @auditEmpty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳали ўзгариш йўқ'**
  String get auditEmpty;

  /// No description provided for @auditAdded.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'қўшди'**
  String get auditAdded;

  /// No description provided for @auditChanged.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'ўзгартирди'**
  String get auditChanged;

  /// No description provided for @auditDeleted.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'ўчирди'**
  String get auditDeleted;

  /// No description provided for @auditBefore.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Олдин'**
  String get auditBefore;

  /// No description provided for @auditAfter.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кейин'**
  String get auditAfter;

  /// No description provided for @loadMore.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Яна кўрсатиш'**
  String get loadMore;

  /// No description provided for @auditLogin.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'тизимга кирди'**
  String get auditLogin;

  /// No description provided for @auditLoginFailed.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'кира олмади (парол хато)'**
  String get auditLoginFailed;

  /// No description provided for @auditLogout.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'тизимдан чиқди'**
  String get auditLogout;

  /// No description provided for @auditExport.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Excelга юклади'**
  String get auditExport;

  /// No description provided for @auditPayment.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'тўлов қилди'**
  String get auditPayment;

  /// No description provided for @finance.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Молия'**
  String get finance;

  /// No description provided for @bossManagement.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бошқарув'**
  String get bossManagement;

  /// No description provided for @income.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тушум'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Чиқим'**
  String get expense;

  /// No description provided for @profit.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Фойда'**
  String get profit;

  /// No description provided for @fabricPurchase.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мато харид'**
  String get fabricPurchase;

  /// No description provided for @salaryPaid.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тўланган ойлик'**
  String get salaryPaid;

  /// No description provided for @customersDebt.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мижозлар қарзи'**
  String get customersDebt;

  /// No description provided for @last7Days.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'7 кун'**
  String get last7Days;

  /// No description provided for @thisMonth.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Шу ой'**
  String get thisMonth;

  /// No description provided for @staffPermissions.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ходимлар рухсатлари'**
  String get staffPermissions;

  /// No description provided for @changeCustomer.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мижозни алмаштириш'**
  String get changeCustomer;

  /// No description provided for @photos.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Расмлар'**
  String get photos;

  /// No description provided for @yesterday.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кеча'**
  String get yesterday;

  /// No description provided for @thisYear.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Шу йил'**
  String get thisYear;

  /// No description provided for @sales.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотув'**
  String get sales;

  /// No description provided for @topCustomers.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мижозлар'**
  String get topCustomers;

  /// No description provided for @writtenByManagers.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бошқарувчилар ёзган'**
  String get writtenByManagers;

  /// No description provided for @entriesCount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та ёзув'**
  String entriesCount(int n);

  /// No description provided for @expenseBreakdown.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Чиқим таркиби'**
  String get expenseBreakdown;

  /// No description provided for @ledger.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кирим-чиқим дафтари'**
  String get ledger;

  /// No description provided for @purchases.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бозорлик'**
  String get purchases;

  /// No description provided for @addPurchase.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Харажат ёзиш'**
  String get addPurchase;

  /// No description provided for @purchaseName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нима олинди'**
  String get purchaseName;

  /// No description provided for @purchaseAmount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тўланган пул'**
  String get purchaseAmount;

  /// No description provided for @spentTotal.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жами сарф'**
  String get spentTotal;

  /// No description provided for @cancelReason.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бекор қилиш сабаби'**
  String get cancelReason;

  /// No description provided for @cancelledMark.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'бекор қилинган'**
  String get cancelledMark;

  /// No description provided for @thisWeekShort.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳафта'**
  String get thisWeekShort;

  /// No description provided for @longPressCancel.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Хато ёзилганини босиб туриб бекор қилинг'**
  String get longPressCancel;

  /// No description provided for @cutDetails.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қўшимча: қават, мато'**
  String get cutDetails;

  /// No description provided for @layersCount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Қават сони'**
  String get layersCount;

  /// No description provided for @perLayerCount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'1 қаватда дона'**
  String get perLayerCount;

  /// No description provided for @fabricKg.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мато кг'**
  String get fabricKg;

  /// No description provided for @fabricMeters.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мато метр'**
  String get fabricMeters;

  /// No description provided for @foldedWidth.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Букланган эни'**
  String get foldedWidth;

  /// No description provided for @cm.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'см'**
  String get cm;

  /// No description provided for @cutEstimate.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тахмин: {n} дона'**
  String cutEstimate(int n);

  /// No description provided for @cutDiff.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'фарқ {d}'**
  String cutDiff(String d);

  /// No description provided for @markerPhoto.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Маркер (чизма) расми'**
  String get markerPhoto;

  /// No description provided for @addMarker.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Маркер расмини қўшиш'**
  String get addMarker;

  /// No description provided for @markerLater.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ёзув навбатда: интернет келгач, ёзувни очиб маркер расмини қўшинг'**
  String get markerLater;

  /// No description provided for @markerFailed.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ёзув сақланди, лекин расм юкланмади. Ёзувни очиб расмни қайта қўшинг'**
  String get markerFailed;

  /// No description provided for @noColorChoice.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Рангсиз'**
  String get noColorChoice;

  /// No description provided for @noSizeChoice.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Размерсиз'**
  String get noSizeChoice;

  /// No description provided for @loginPhoneInvalid.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Телефон рақамини +998 ва 9 рақам билан киритинг'**
  String get loginPhoneInvalid;

  /// No description provided for @loginPasswordEmpty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Паролни киритинг'**
  String get loginPasswordEmpty;

  /// No description provided for @workEntry.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Иш ёзуви'**
  String get workEntry;

  /// No description provided for @closePeriodAsk.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Давр ёпилсинми? Ёпилгандан кейин бонус ва жарима ўзгармайди.'**
  String get closePeriodAsk;

  /// No description provided for @reopenPeriodAsk.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Давр қайта очилсинми?'**
  String get reopenPeriodAsk;

  /// No description provided for @reasonMin3.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сабабни камида 3 ҳарф билан ёзинг'**
  String get reasonMin3;

  /// No description provided for @fileOpenFailed.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Файл сақланди, лекин очиб бўлмади'**
  String get fileOpenFailed;

  /// No description provided for @invalidAmount.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сумма нотўғри: фақат рақам, масалан 1 500 000'**
  String get invalidAmount;

  /// No description provided for @chainCame.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{from}дан {came} та келди, {done} та ёзилган'**
  String chainCame(Object came, Object done, Object from);

  /// No description provided for @chainLeft.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Яна {n} та ёзиш мумкин'**
  String chainLeft(Object n);

  /// No description provided for @chainOnlyLeft.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Фақат {n} та қолди'**
  String chainOnlyLeft(Object n);

  /// No description provided for @chainNoneLeft.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{from}дан ҳаммаси ёзилган, қолмади'**
  String chainNoneLeft(Object from);

  /// No description provided for @addDepartment.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бўлим қўшиш'**
  String get addDepartment;

  /// No description provided for @departmentName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бўлим номи'**
  String get departmentName;

  /// No description provided for @otherName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бошқа ном'**
  String get otherName;

  /// No description provided for @createChain.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бичув → Упаковка занжирини яратиш'**
  String get createChain;

  /// No description provided for @createChainAsk.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Бу филиалда Бичув, Тикув, Чистка, Дазмол ва Упаковка бўлимлари яратилсинми?'**
  String get createChainAsk;

  /// No description provided for @addDepartmentNamed.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'«{name}» бўлими қўшилсинми?'**
  String addDepartmentNamed(Object name);

  /// No description provided for @passedPart.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та ўтди'**
  String passedPart(Object n);

  /// No description provided for @passedLegend.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тўқ яшил — кейинги босқичга ўтказилган'**
  String get passedLegend;

  /// No description provided for @history.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тарих'**
  String get history;

  /// No description provided for @pcsTotal.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Жами'**
  String get pcsTotal;

  /// No description provided for @workDays.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Иш кунлари'**
  String get workDays;

  /// No description provided for @perDayAvg.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кунига ўртача'**
  String get perDayAvg;

  /// No description provided for @sumTotal.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сумма'**
  String get sumTotal;

  /// No description provided for @analytics.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Таҳлил'**
  String get analytics;

  /// No description provided for @lastDays.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} кун'**
  String lastDays(Object n);

  /// No description provided for @topWorkers.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Энг фаол ишчилар'**
  String get topWorkers;

  /// No description provided for @earnedForWork.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Иш учун'**
  String get earnedForWork;

  /// No description provided for @excelProduction.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Excel: ишлаб чиқариш'**
  String get excelProduction;

  /// No description provided for @excelSales.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Excel: сотув'**
  String get excelSales;

  /// No description provided for @excelFabric.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Excel: мато'**
  String get excelFabric;

  /// No description provided for @unpricedSalesWarn.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'{n} та сотувда нарх йўқ — тушумга қўшилмади'**
  String unpricedSalesWarn(Object n);

  /// No description provided for @profitHint.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Тушум − чиқим (мато, тўланган ойлик, бозорлик)'**
  String get profitHint;

  /// No description provided for @debtNow.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мижозлар қарзи (ҳозирги ҳолат)'**
  String get debtNow;

  /// No description provided for @ledgerSale.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотув: {n} та'**
  String ledgerSale(Object n);

  /// No description provided for @salaryPayment.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ойлик тўлови'**
  String get salaryPayment;

  /// No description provided for @soldPieces.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сотилди: {n} та'**
  String soldPieces(Object n);

  /// No description provided for @stageHint.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳар босқич алоҳида саналади: битта маҳсулот ҳар босқичдан ўтади'**
  String get stageHint;

  /// No description provided for @excelFiles.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Excel файллар'**
  String get excelFiles;

  /// No description provided for @whAuto.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'авто'**
  String get whAuto;

  /// No description provided for @whInOut.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Кириш ва чиқиш'**
  String get whInOut;

  /// No description provided for @whNoRows.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ҳали ёзув йўқ'**
  String get whNoRows;

  /// No description provided for @whColDate.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сана /\nВақт'**
  String get whColDate;

  /// No description provided for @whColName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Номи'**
  String get whColName;

  /// No description provided for @whColQty.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Сони'**
  String get whColQty;

  /// No description provided for @whColPrice.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Нархи'**
  String get whColPrice;

  /// No description provided for @whNewFabric.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Янги мато'**
  String get whNewFabric;

  /// No description provided for @whFabricName.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Мато номи'**
  String get whFabricName;

  /// No description provided for @whColor.
  ///
  /// In uz_Cyrl, this message translates to:
  /// **'Ранги'**
  String get whColor;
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
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'uz':
      {
        switch (locale.scriptCode) {
          case 'Cyrl':
            return AppL10nUzCyrl();
        }
        break;
      }
  }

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
