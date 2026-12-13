// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppL10nUz extends AppL10n {
  AppL10nUz([String locale = 'uz']) : super(locale);

  @override
  String get defectShort => 'Brak';

  @override
  String get fabricInShort => 'Keldi';

  @override
  String chainTaken(int n) {
    return 'Keyingi bo‘lim bundan $n tasini olgan: undan kam qilib bo‘lmaydi';
  }

  @override
  String get onlyBossEdits => 'Faqat bos yoki admin o‘zgartiradi';

  @override
  String get fabricReturned => 'Qaytdi';

  @override
  String get fabricTaken => 'Olingan mato';

  @override
  String get fabricName => 'Mato nomi';

  @override
  String get appTitle => 'Mini BOSS';

  @override
  String get chooseAccount => 'Kirish uchun hisobingizni tanlang';

  @override
  String get addAccount => 'Boshqa hisob';

  @override
  String get phone => 'Telefon';

  @override
  String get password => 'Parol';

  @override
  String get loginBtn => 'Kirish';

  @override
  String get serverAddress => 'Server manzili';

  @override
  String get language => 'Til';

  @override
  String get appearance => 'Koʻrinish';

  @override
  String get themeLight => 'Oq';

  @override
  String get themeDark => 'Qora';

  @override
  String get themeBlackGold => 'Qora va tillarang';

  @override
  String get langCyrl => 'Oʻzbekcha (kirill)';

  @override
  String get langLatn => 'Oʻzbekcha (lotin)';

  @override
  String get roleBos => 'Boshliq';

  @override
  String get roleAdmin => 'Asosiy boshqaruvchi';

  @override
  String get roleManager => 'Boshqaruvchi';

  @override
  String branchN(Object n) {
    return '$n-filial';
  }

  @override
  String get quickLogin => 'Namoyish rejimi — maʼlumot saqlanmaydi';

  @override
  String get byBranches => 'Filiallar boʻyicha';

  @override
  String revenue(Object sum) {
    return 'Tushum: $sum soʻm';
  }

  @override
  String get readyStock => 'Tayyor mahsulot';

  @override
  String get newSale => 'Sotuv yozish';

  @override
  String writer(Object name) {
    return 'Yozgan: $name';
  }

  @override
  String get roleSeller => 'Sotuvchi';

  @override
  String get roleWarehouse => 'Omborchi';

  @override
  String get roleTailor => 'Ishchi';

  @override
  String get pinSet => 'PIN oʻrnating';

  @override
  String get pinRepeat => 'PIN-ni takrorlang';

  @override
  String get pinEnter => 'PIN-ni kiriting';

  @override
  String pinWrong(Object n) {
    return 'PIN notoʻgʻri. Qolgan urinish: $n';
  }

  @override
  String get pinMismatch => 'PIN-lar mos kelmadi';

  @override
  String get pinForgot => 'PIN-ni unutdim';

  @override
  String get pinSkip => 'Hozircha kerak emas';

  @override
  String get errNetwork => 'Internet bilan bogʻlanib boʻlmadi';

  @override
  String get errUnauthorized => 'Sessiya tugadi. Qayta kiring';

  @override
  String get errNotFound => 'Topilmadi';

  @override
  String get errTooLarge => 'Hajm katta';

  @override
  String get errValidation => 'Maʼlumot notoʻgʻri. Administratorga ayting';

  @override
  String errServer(Object id) {
    return 'Server xatosi. Xato raqami: $id';
  }

  @override
  String get errDbDown =>
      'Server vaqtincha ishlamayapti. Keyinroq urinib koʻring';

  @override
  String errTooMany(Object seconds) {
    return 'Juda koʻp urinish. $seconds soniya kuting';
  }

  @override
  String get errUnknown => 'Nomaʼlum xato';

  @override
  String get save => 'Saqlash';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get back => 'Orqaga';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get loading => 'Yuklanmoqda…';

  @override
  String get noData => 'Maʼlumot yoʻq';

  @override
  String get logout => 'Chiqish';

  @override
  String get yes => 'Ha';

  @override
  String get no => 'Yoʻq';

  @override
  String get delete => 'Oʻchirish';

  @override
  String get deleted => 'Oʻchirildi';

  @override
  String get deleteModelQuestion => 'Model oʻchirilsinmi?';

  @override
  String get holdToEdit => 'Oʻzgartirish uchun bosib turing';

  @override
  String get tapToEdit => 'Oʻzgartirish yoki oʻchirish uchun yozuvni bosing';

  @override
  String writtenByYou(Object n) {
    return 'Siz yozgan: $n yozuv';
  }

  @override
  String get inStock => 'Omborda';

  @override
  String get models => 'Modellar';

  @override
  String get otherDepartments => 'Boshqa boʻlimlar';

  @override
  String get allDepartments => 'Barcha boʻlimlar';

  @override
  String deleteQuestionNamed(Object name) {
    return '«$name» oʻchirilsinmi?';
  }

  @override
  String get edit => 'Tahrirlash';

  @override
  String get search => 'Qidirish';

  @override
  String get today => 'Bugun';

  @override
  String get todayWorkVolume => 'Bugun kiritilgan ish';

  @override
  String get production => 'Ishlab chiqarish';

  @override
  String get saved => 'Saqlandi';

  @override
  String get queued => 'Navbatga qoʻshildi, internet kelganda yuboriladi';

  @override
  String get offline => 'Offlayn';

  @override
  String rejectedBanner(Object n) {
    return '$n ta yozuv serverga qabul qilinmadi — bosing';
  }

  @override
  String logoutUnsent(Object n) {
    return '$n ta yozuv serverga yuborilmagan. Chiqsangiz ular oʻchib ketadi. Baribir chiqilsinmi?';
  }

  @override
  String get tapToCorrect => 'Qoldiqni tuzatish uchun matoni bosing';

  @override
  String get actualStock => 'haqiqiy qoldiq';

  @override
  String get correctReason => 'Tuzatish sababi';

  @override
  String remainsAfter(Object v) {
    return 'Qoladi: $v';
  }

  @override
  String get unsent => 'Yuborilmaganlar';

  @override
  String get stageBichuv => 'Bichuv';

  @override
  String get stageTikuv => 'Tikuv';

  @override
  String get stageUpakovka => 'Upakovka';

  @override
  String get workerBichuv => 'Bichuvchi';

  @override
  String get workerTikuv => 'Tikuvchi';

  @override
  String get workerUpakovka => 'Upakovkachi';

  @override
  String get partKostyum => 'Kostyum';

  @override
  String get partIshton => 'Ishton';

  @override
  String get partKofta => 'Koʻylak';

  @override
  String orderLeft(Object n) {
    return 'Qoldi: $n';
  }

  @override
  String get orderComplete => 'Bajarildi';

  @override
  String get newEntry => 'Yangi yozuv';

  @override
  String dayTotal(Object n) {
    return 'Kunlik jami: $n ta';
  }

  @override
  String get entries => 'Yozuvlar';

  @override
  String get noEntriesDay => 'Bu kunda yozuv yoʻq';

  @override
  String pcs(Object n) {
    return '$n ta';
  }

  @override
  String pcsShort(Object n) {
    return '$n ta';
  }

  @override
  String get mainStore => 'Kichik ombor';

  @override
  String get cutStock => 'Bichilgan';

  @override
  String todayPlus(Object n) {
    return 'bugun +$n';
  }

  @override
  String notPassedTo(Object step) {
    return '${step}ga o\'tmagan';
  }

  @override
  String get packedTodayCaption => 'bugun qadoqlandi';

  @override
  String get readyForSaleCaption => 'qadoqlangan, sotuvga tayyor';

  @override
  String get partLabelMulti => 'Qismlar (bir nechtasini tanlash mumkin)';

  @override
  String get ringsTitle => 'Bichilganga nisbatan, boshidan beri';

  @override
  String leftPcs(Object n) {
    return 'qoldi $n ta';
  }

  @override
  String todayPcs(Object n) {
    return 'bugun $n ta';
  }

  @override
  String activeCount(Object n) {
    return '$n ta faol';
  }

  @override
  String get todayPurchasesTitle => 'Bugungi bozorlik';

  @override
  String purchasesCountToday(Object n) {
    return 'bugun $n ta xarid';
  }

  @override
  String get profitExpense => 'Foyda va xarajat';

  @override
  String get ok => 'Tayyor';

  @override
  String get add => 'Qoʻshish';

  @override
  String get confirm => 'Tasdiqlash';

  @override
  String get close => 'Yopish';

  @override
  String get all => 'Hammasi';

  @override
  String get more => 'Yana';

  @override
  String get profile => 'Profil';

  @override
  String get from => 'Dan';

  @override
  String get to => 'Gacha';

  @override
  String get demoMode => 'Namoyish rejimi (server kerak emas)';

  @override
  String get som => 'soʻm';

  @override
  String get kg => 'kg';

  @override
  String get meter => 'metr';

  @override
  String get dashboard => 'Bosh sahifa';

  @override
  String get warehouse => 'Ombor';

  @override
  String get staff => 'Xodimlar';

  @override
  String get reports => 'Hisobotlar';

  @override
  String get orders => 'Zakazlar';

  @override
  String get salary => 'Oylik';

  @override
  String get mySalary => 'Oyligim';

  @override
  String get myWork => 'Mening ishim';

  @override
  String get mySales => 'Mening sotuvlarim';

  @override
  String get homeDepartments => 'Boʻlimlar';

  @override
  String get toSales => 'Sotuvga';

  @override
  String get saleHandoff => 'Sotuvga berish';

  @override
  String orderTitle(Object model) {
    return 'Zakaz: $model';
  }

  @override
  String ordersLeft(Object n) {
    return '$n ta qoldi';
  }

  @override
  String overdueOrders(Object n) {
    return 'Kechikkan zakazlar: $n';
  }

  @override
  String unpricedWork(Object n) {
    return 'Narxsiz yozuvlar: $n';
  }

  @override
  String get todayGiven => 'Bugun berdim';

  @override
  String get todayWritten => 'Bugun yozganlarim';

  @override
  String entriesSummary(Object entries, Object quantity) {
    return '$entries yozuv · $quantity ta';
  }

  @override
  String get workWriteTitle => 'Ish yozish';

  @override
  String get department => 'Boʻlim';

  @override
  String get worker => 'Ishchi';

  @override
  String workersCount(Object n) {
    return '$n ishchi';
  }

  @override
  String get model => 'Model';

  @override
  String get itemType => 'Turi';

  @override
  String get color => 'Rangi';

  @override
  String get size => 'Razmeri';

  @override
  String get quantityQuestion => 'Nechta?';

  @override
  String get note => 'Izoh';

  @override
  String get chooseOrder => 'Zakaz (ixtiyoriy)';

  @override
  String get noOrder => 'Zakazsiz';

  @override
  String get chooseWorkerFirst => 'Avval ishchini tanlang';

  @override
  String get chooseProductFirst => 'Avval mahsulotni tanlang';

  @override
  String get editQuantity => 'Sonini oʻzgartirish';

  @override
  String get deleteQuestion => 'Yozuv oʻchirilsinmi?';

  @override
  String get customerQuestion => 'Kimga berildi?';

  @override
  String get newCustomer => 'Yangi mijoz';

  @override
  String get customerName => 'Mijoz nomi';

  @override
  String get searchCustomer => 'Mijozni qidirish';

  @override
  String stockLeft(Object left, Object stock) {
    return 'Omborda: $stock ta → Qoladi: $left ta';
  }

  @override
  String get stockEmpty => 'Omborda yoʻq';

  @override
  String get notEnough => 'Omborda yetarli emas';

  @override
  String get unitPrice => 'Narxi (1 dona)';

  @override
  String get setPrice => '1 ta mahsulot ish haqi';

  @override
  String get setPriceAction => 'Mahsulot narxini belgilash';

  @override
  String get priceMustBePositive => 'Ish haqi 0 dan katta bo‘lishi kerak.';

  @override
  String get setPriceHint =>
      'Har bir bosqich ishchisi 1 ta mahsulot (ishton + kofta + kostyum) uchun shu narxni oladi. Narx qismlarga o‘zi bo‘linadi.';

  @override
  String get departmentsNeedBranch =>
      'Avval har bir bo‘limni o‘z filialiga biriktiring, keyin narxni kiriting.';

  @override
  String get noPriceTargets =>
      'Narxni taqsimlash uchun bo‘lim va mahsulot qismlari kerak.';

  @override
  String totalSum(Object sum) {
    return 'Jami: $sum soʻm';
  }

  @override
  String get customers => 'Mijozlar';

  @override
  String get fabricReceived => 'Mato keldi';

  @override
  String get toCutting => 'Bichuvga';

  @override
  String get defectWrite => 'Brak yozish';

  @override
  String get stockTab => 'Qoldiq';

  @override
  String get fabricStock => 'Omborda bor:';

  @override
  String get fabricStep1 => '1. Qaysi mato?';

  @override
  String fabricStep2(Object unit) {
    return '2. Necha $unit?';
  }

  @override
  String fabricStep3(Object unit) {
    return '3. 1 $unit narxi:';
  }

  @override
  String fabricCalc(Object price, Object qty, Object sum, Object unit) {
    return '$qty $unit × $price = $sum soʻm';
  }

  @override
  String get stateInProgress => 'Jarayonda';

  @override
  String get stateDone => 'Qabul qilindi';

  @override
  String fabricPerPiece(String kg) {
    return '1 donaga: $kg kg mato';
  }

  @override
  String get changeQty => 'Sonini o‘zgartirish';

  @override
  String get noteOptional => 'Nomi yoki izoh (ixtiyoriy)';

  @override
  String get fabricQty => 'Miqdori';

  @override
  String get branchRequired => 'Saqlashdan oldin filialni tanlang';

  @override
  String get branchNotAssigned => 'Akkauntga filial biriktirilmagan';

  @override
  String get branchUnavailable => 'Filiallar ro‘yxati topilmadi';

  @override
  String get specificDate => 'Aniq sana';

  @override
  String get previousDay => 'Oldingi kun';

  @override
  String get nextDay => 'Keyingi kun';

  @override
  String get historySubtitle => '15 kunlik oylik va hisob';

  @override
  String get partPrices => 'Qism narxi (hamma boʻlimga)';

  @override
  String get variesByDept => 'boʻlimda har xil';

  @override
  String get byDepartmentHint =>
      'Pastda — boʻlim boʻyicha alohida narx (bosib oʻzgartiring).';

  @override
  String partPriceAll(Object part) {
    return '$part — 1 dona narxi';
  }

  @override
  String get salaryEarned => 'Hisoblangan oylik';

  @override
  String get salaryLeft => 'Qoldiq (berilmagan)';

  @override
  String get workersLabel => 'Ishchilar';

  @override
  String get piecesLabel => 'Jami dona';

  @override
  String get salaryNeedsServer =>
      'Summa serverda ruxsat ochilgach koʻrinadi; hozir dona soni.';

  @override
  String get noEntriesPeriod => 'Bu davrda yozuv yoʻq';

  @override
  String get noMoneyPeriod => 'Bu davrda sotuv va chiqim yoʻq';

  @override
  String get salePrice => 'Sotuv narxi';

  @override
  String get byWorkers => 'Ishchilar boʻyicha';

  @override
  String get mainFabricStore => 'Asosiy ombor (mato)';

  @override
  String get notGivenToCutting => 'bichuvga berilmagan';

  @override
  String get transferQty => 'Nechta qoʻyilsin?';

  @override
  String inPackagingWaiting(Object n) {
    return 'Tikuvda $n ta mol turibdi';
  }

  @override
  String get nothingToTransfer => 'Tikuvda oʻtkaziladigan mol yoʻq';

  @override
  String get transferAll => 'Hammasini Kichik omborga oʻtkazish';

  @override
  String transferAllAsk(Object n) {
    return 'Tikuvdagi $n ta mol Kichik omborga oʻtkazilsinmi? Tikuv 0 ga tushadi.';
  }

  @override
  String get fromPackaging => 'Tikuvdan';

  @override
  String get fabricLength => 'Uzunligi';

  @override
  String get fabricWidth => 'Eni';

  @override
  String get fabricCount => 'Soni';

  @override
  String get pcsUnit => 'ta';

  @override
  String get period => 'Davr';

  @override
  String get salaryTotal => 'Jami toʻlanadi:';

  @override
  String balanceAmount(Object sum) {
    return 'Qoldiq: $sum soʻm';
  }

  @override
  String get excelDownload => 'Excelga yuklash';

  @override
  String get excelDone => 'Excel fayl tayyor';

  @override
  String get earned => 'Hisoblangan';

  @override
  String get bonus => 'Bonus';

  @override
  String get penalty => 'Jarima';

  @override
  String get paidLabel => 'Toʻlangan';

  @override
  String get balanceLabel => 'Berilishi kerak';

  @override
  String get payNow => 'Toʻlandi';

  @override
  String get payAmount => 'Summa';

  @override
  String get advance => 'Avans';

  @override
  String get monthlyPay => 'Oylik';

  @override
  String get cash => 'Naqd';

  @override
  String get card => 'Karta';

  @override
  String get closePeriod => 'Davr yopilsin';

  @override
  String get reopenPeriod => 'Davr qayta ochilsin';

  @override
  String get periodClosed => 'Davr yopiq';

  @override
  String get periodOpen => 'Davr ochiq';

  @override
  String unpricedWarning(Object n) {
    return 'Narxi qoʻyilmagan yozuvlar: $n';
  }

  @override
  String piecesWorked(Object n) {
    return '$n ta';
  }

  @override
  String get noPeriods => 'Davr yopilmagan';

  @override
  String get plan => 'Reja';

  @override
  String get ready => 'Tayyor';

  @override
  String get sold => 'Sotilgan';

  @override
  String get deadline => 'Muddat';

  @override
  String get statusNew => 'Yangi';

  @override
  String get statusActive => 'Jarayonda';

  @override
  String get statusDone => 'Tugadi';

  @override
  String get statusCancelled => 'Bekor';

  @override
  String get overdue => 'Kechikkan';

  @override
  String get newOrder => 'Yangi zakaz';

  @override
  String get planQty => 'Reja soni';

  @override
  String get stagesTitle => 'Bosqichlar boʻyicha';

  @override
  String get orderLabel => 'Zakaz';

  @override
  String get planByColors => 'Reja soni (ranglarning yigʻindisi)';

  @override
  String get composition => 'Tarkibi';

  @override
  String get addStaff => 'Xodim qoʻshish';

  @override
  String get fullName => 'F.I.Sh.';

  @override
  String get role => 'Lavozim';

  @override
  String get blocked => 'Bloklangan';

  @override
  String get active => 'Faol';

  @override
  String get block => 'Bloklash';

  @override
  String get activate => 'Faollashtirish';

  @override
  String get resetPassword => 'Parolni tiklash';

  @override
  String get forceLogout => 'Hamma qurilmadan chiqarish';

  @override
  String get monthlySalary => 'Belgilangan oylik';

  @override
  String get newPassword => 'Yangi parol';

  @override
  String get productionReport => 'Ishlab chiqarish';

  @override
  String get salesReport => 'Sotuv';

  @override
  String get fabricReport => 'Mato';

  @override
  String get totalPieces => 'Jami dona';

  @override
  String get byDays => 'Kunlar boʻyicha';

  @override
  String get firstName => 'Ism';

  @override
  String get lastName => 'Familiya';

  @override
  String get birthDate => 'Tugʻilgan sana';

  @override
  String get address => 'Manzil';

  @override
  String get extraPhone => 'Qoʻshimcha telefon';

  @override
  String get changePassword => 'Parolni oʻzgartirish';

  @override
  String get passwords => 'Parollar';

  @override
  String get passwordsHint => 'Xodimni bosing va yangi parol bering';

  @override
  String newPasswordFor(Object name) {
    return '$name: yangi parol';
  }

  @override
  String get oldPassword => 'Eski parol';

  @override
  String get changePin => 'PIN-ni oʻzgartirish';

  @override
  String get phoneReadonly => 'Telefonni faqat boshliq oʻzgartiradi';

  @override
  String get serverNotConnected => 'Bu amal serverga ulanganda ishlaydi';

  @override
  String get orderCancelQuestion => 'Zakaz bekor qilinsinmi?';

  @override
  String get orderDoneQuestion => 'Zakaz tugadi deb belgilansinmi?';

  @override
  String get excel => 'Excel';

  @override
  String get mySalesShort => 'Sotuvlarim';

  @override
  String chooseMissing(Object fields) {
    return 'Tanlang: $fields';
  }

  @override
  String savedEntry(Object n, Object name) {
    return 'Saqlandi: $name · $n ta';
  }

  @override
  String takeAll(Object n) {
    return 'Hammasi: $n ta';
  }

  @override
  String get addColor => 'Rang qoʻshish';

  @override
  String get addWork => 'Ish qoʻshish';

  @override
  String get workName => 'Ish nomi';

  @override
  String get addModel => 'Model qoʻshish';

  @override
  String get modelCodeOrName => 'Model raqami yoki nomi';

  @override
  String get modelCodeHint => 'Masalan: 1101 — Tuyaqushcha';

  @override
  String get pickModel => 'Modelni tanlang';

  @override
  String get pickColor => 'Rangni tanlang';

  @override
  String get noWorkYet => 'Hali ish yozilmagan';

  @override
  String pieceRate(Object price) {
    return '1 dona: $price soʻm';
  }

  @override
  String workFormula(Object price, Object quantity, Object sum) {
    return '$quantity ta × $price = $sum soʻm';
  }

  @override
  String workTotal(Object quantity) {
    return 'Jami: $quantity ta';
  }

  @override
  String get workDone => 'Qilgan ishi';

  @override
  String get onlyOwnTodayEntry =>
      'Faqat oʻzingiz yozgan bugungi yozuvni oʻzgartira olasiz';

  @override
  String get branchLabel => 'Filial';

  @override
  String get addFabric => 'Mato qoʻshish';

  @override
  String get otherCustomer => 'Boshqa xaridor';

  @override
  String get pickCustomerFirst => 'Kimga berilganini tanlang';

  @override
  String get partLabel => 'Qismi';

  @override
  String forceLogoutQuestion(Object name) {
    return '«$name» hamma qurilmadan chiqarilsinmi?';
  }

  @override
  String get passwordMin8 => 'Parol kamida 8 belgi boʻlsin';

  @override
  String get done => 'Bajarildi';

  @override
  String get pieceRates => 'Ishbay narxlar';

  @override
  String get pieceRateAsk => 'Narx?';

  @override
  String get pieceRatesHint =>
      '1 dona uchun ish haqi. Oʻzgartirish uchun bosing';

  @override
  String get allBranches => 'Hamma filial';

  @override
  String get addBranch => 'Filial qoʻshish';

  @override
  String get pickColorOptional => 'Rangi (ixtiyoriy)';

  @override
  String modelNamed(Object name) {
    return 'Model $name';
  }

  @override
  String sizeNamed(Object name) {
    return 'razmer $name';
  }

  @override
  String get noRateYet => 'Narx qoʻyilmagan';

  @override
  String get salesAll => 'Sotuvlar';

  @override
  String get notSent => 'Yuborilmagan';

  @override
  String get offlineCached => 'Internet yoʻq — oxirgi saqlangan maʼlumot';

  @override
  String layersNote(Object layers, Object perLayer) {
    return '$perLayer × $layers qavat';
  }

  @override
  String get addPart => 'Yangi qism';

  @override
  String get partNameHint => 'Masalan: kofta, ishton';

  @override
  String get pickPartFirst => 'Qismni tanlang';

  @override
  String get layerCalc => 'Qavat hisobi';

  @override
  String get perLayer => '1 qavatda';

  @override
  String get layerCount => 'Qavat soni';

  @override
  String estimateQty(Object count) {
    return 'Taxminan: $count ta';
  }

  @override
  String get actualQty => 'Haqiqiy soni';

  @override
  String qtyDiff(Object diff) {
    return 'Farq: $diff ta';
  }

  @override
  String get modelPhoto => 'Model rasmi';

  @override
  String get addPhoto => 'Rasm qoʻshish';

  @override
  String get changePhoto => 'Rasmni almashtirish';

  @override
  String get takePhoto => 'Kamera';

  @override
  String get fromGallery => 'Galereya';

  @override
  String get photoSaved => 'Rasm saqlandi';

  @override
  String get photoTooBig => 'Rasm 5 MB dan katta';

  @override
  String get auditLog => 'Oʻzgarishlar tarixi';

  @override
  String get auditEmpty => 'Hali oʻzgarish yoʻq';

  @override
  String get auditAdded => 'qoʻshdi';

  @override
  String get auditChanged => 'oʻzgartirdi';

  @override
  String get auditDeleted => 'oʻchirdi';

  @override
  String get auditBefore => 'Oldin';

  @override
  String get auditAfter => 'Keyin';

  @override
  String get loadMore => 'Yana koʻrsatish';

  @override
  String get auditLogin => 'tizimga kirdi';

  @override
  String get auditLoginFailed => 'kira olmadi (parol xato)';

  @override
  String get auditLogout => 'tizimdan chiqdi';

  @override
  String get auditExport => 'Excelga yukladi';

  @override
  String get auditPayment => 'toʻlov qildi';

  @override
  String get finance => 'Moliya';

  @override
  String get bossManagement => 'Boshqaruv';

  @override
  String get income => 'Tushum';

  @override
  String get expense => 'Chiqim';

  @override
  String get profit => 'Foyda';

  @override
  String get fabricPurchase => 'Mato xarid';

  @override
  String get salaryPaid => 'Toʻlangan oylik';

  @override
  String get customersDebt => 'Mijozlar qarzi';

  @override
  String get last7Days => '7 kun';

  @override
  String get thisMonth => 'Shu oy';

  @override
  String get staffPermissions => 'Xodimlar ruxsatlari';

  @override
  String get changeCustomer => 'Mijozni almashtirish';

  @override
  String get photos => 'Rasmlar';

  @override
  String get yesterday => 'Kecha';

  @override
  String get thisYear => 'Shu yil';

  @override
  String get sales => 'Sotuv';

  @override
  String get topCustomers => 'Mijozlar';

  @override
  String get writtenByManagers => 'Boshqaruvchilar yozgan';

  @override
  String entriesCount(int n) {
    return '$n ta yozuv';
  }

  @override
  String get expenseBreakdown => 'Chiqim tarkibi';

  @override
  String get ledger => 'Kirim-chiqim daftari';

  @override
  String get purchases => 'Bozorlik';

  @override
  String get addPurchase => 'Xarajat yozish';

  @override
  String get purchaseName => 'Nima olindi';

  @override
  String get purchaseAmount => 'Toʻlangan pul';

  @override
  String get spentTotal => 'Jami sarf';

  @override
  String get cancelReason => 'Bekor qilish sababi';

  @override
  String get cancelledMark => 'bekor qilingan';

  @override
  String get thisWeekShort => 'Hafta';

  @override
  String get longPressCancel => 'Xato yozilganini bosib turib bekor qiling';

  @override
  String get cutDetails => 'Qoʻshimcha: qavat, mato';

  @override
  String get layersCount => 'Qavat soni';

  @override
  String get perLayerCount => '1 qavatda dona';

  @override
  String get fabricKg => 'Mato kg';

  @override
  String get fabricMeters => 'Mato metr';

  @override
  String get foldedWidth => 'Buklangan eni';

  @override
  String get cm => 'sm';

  @override
  String cutEstimate(int n) {
    return 'Taxmin: $n dona';
  }

  @override
  String cutDiff(String d) {
    return 'farq $d';
  }

  @override
  String get markerPhoto => 'Marker (chizma) rasmi';

  @override
  String get addMarker => 'Marker rasmini qoʻshish';

  @override
  String get markerLater =>
      'Yozuv navbatda: internet kelgach, yozuvni ochib marker rasmini qoʻshing';

  @override
  String get markerFailed =>
      'Yozuv saqlandi, lekin rasm yuklanmadi. Yozuvni ochib rasmni qayta qoʻshing';

  @override
  String get noColorChoice => 'Rangsiz';

  @override
  String get noSizeChoice => 'Razmersiz';

  @override
  String get loginPhoneInvalid =>
      'Telefon raqamini +998 va 9 raqam bilan kiriting';

  @override
  String get loginPasswordEmpty => 'Parolni kiriting';

  @override
  String get workEntry => 'Ish yozuvi';

  @override
  String get closePeriodAsk =>
      'Davr yopilsinmi? Yopilgandan keyin bonus va jarima oʻzgarmaydi.';

  @override
  String get reopenPeriodAsk => 'Davr qayta ochilsinmi?';

  @override
  String get reasonMin3 => 'Sababni kamida 3 harf bilan yozing';

  @override
  String get fileOpenFailed => 'Fayl saqlandi, lekin ochib boʻlmadi';

  @override
  String get invalidAmount => 'Summa notoʻgʻri: faqat raqam, masalan 1 500 000';

  @override
  String chainCame(Object came, Object done, Object from) {
    return '${from}dan $came ta keldi, $done ta yozilgan';
  }

  @override
  String chainLeft(Object n) {
    return 'Yana $n ta yozish mumkin';
  }

  @override
  String chainOnlyLeft(Object n) {
    return 'Faqat $n ta qoldi';
  }

  @override
  String chainNoneLeft(Object from) {
    return '${from}dan hammasi yozilgan, qolmadi';
  }

  @override
  String get addDepartment => 'Boʻlim qoʻshish';

  @override
  String get departmentName => 'Boʻlim nomi';

  @override
  String get otherName => 'Boshqa nom';

  @override
  String get createChain => 'Bichuv → Upakovka zanjirini yaratish';

  @override
  String get createChainAsk =>
      'Bu filialda Bichuv, Averlok, Chok, Raspa, Chistka, Dazmol va Upakovka boʻlimlari yaratilsinmi?';

  @override
  String addDepartmentNamed(Object name) {
    return '«$name» boʻlimi qoʻshilsinmi?';
  }

  @override
  String passedPart(Object n) {
    return '$n ta oʻtdi';
  }

  @override
  String get passedLegend => 'Toʻq yashil — keyingi bosqichga oʻtkazilgan';

  @override
  String get history => 'Tarix';

  @override
  String get pcsTotal => 'Jami';

  @override
  String get workDays => 'Ish kunlari';

  @override
  String get perDayAvg => 'Kuniga oʻrtacha';

  @override
  String get sumTotal => 'Summa';

  @override
  String get analytics => 'Tahlil';

  @override
  String lastDays(Object n) {
    return '$n kun';
  }

  @override
  String get topWorkers => 'Eng faol ishchilar';

  @override
  String get earnedForWork => 'Ish uchun';

  @override
  String get excelProduction => 'Excel: ishlab chiqarish';

  @override
  String get excelSales => 'Excel: sotuv';

  @override
  String get excelFabric => 'Excel: mato';

  @override
  String unpricedSalesWarn(Object n) {
    return '$n ta sotuvda narx yoʻq — tushumga qoʻshilmadi';
  }

  @override
  String get profitHint =>
      'Tushum − chiqim (mato, qilingan ish haqi, bozorlik)';

  @override
  String get debtNow => 'Mijozlar qarzi (hozirgi holat)';

  @override
  String ledgerSale(Object n) {
    return 'Sotuv: $n ta';
  }

  @override
  String get salaryPayment => 'Oylik toʻlovi';

  @override
  String soldPieces(Object n) {
    return 'Sotildi: $n ta';
  }

  @override
  String get stageHint =>
      'Har bosqich alohida sanaladi: bitta mahsulot har bosqichdan oʻtadi';

  @override
  String get excelFiles => 'Excel fayllar';

  @override
  String get whAuto => 'avto';

  @override
  String get whInOut => 'Kirish va chiqish';

  @override
  String get whNoRows => 'Hali yozuv yoʻq';

  @override
  String get whColDate => 'Sana /\nVaqt';

  @override
  String get whColName => 'Nomi';

  @override
  String get whColQty => 'Soni';

  @override
  String get whColPrice => 'Narxi';

  @override
  String get whNewFabric => 'Yangi mato';

  @override
  String get whFabricName => 'Mato nomi';

  @override
  String get whColor => 'Rangi';

  @override
  String get kpiSold => 'Sotildi';

  @override
  String get salaryDue => 'Oylik berilishi kerak';

  @override
  String get attention => 'Diqqat';

  @override
  String get productionByBranch => 'Filiallar boʻyicha ish';

  @override
  String get branch => 'Filial';

  @override
  String get tapBranchHint => 'Filialni bossangiz — hamma boʻlimlari chiqadi';

  @override
  String get laborCost => 'Ish haqi (qilingan ish)';

  @override
  String get topModels => 'Eng koʻp sotilgan modellar';

  @override
  String vsPrevious(Object change) {
    return '$change oldingi davrga nisbatan';
  }

  @override
  String get menuMain => 'Asosiy oyna';

  @override
  String get menuSales => 'Sotuv tarixi';

  @override
  String get menuFinance => 'Moliya';

  @override
  String get menuProduction => 'Ishlab chiqarish';

  @override
  String get menuSettings => 'Sozlamalar';

  @override
  String get financeReport => 'Hisobot: foyda, tushum, chiqim';

  @override
  String get expensesTitle => 'Xarajatlar';

  @override
  String get overall => 'Umumiy';

  @override
  String get usdRate => 'Dollar kursi';

  @override
  String usdRateValue(Object rate) {
    return '1 \$ = $rate soʻm';
  }

  @override
  String usdRateCbu(Object date) {
    return 'Markaziy bank kursi, $date';
  }

  @override
  String usdRateManual(Object date) {
    return 'Qoʻlda kiritilgan, $date';
  }

  @override
  String get usdRateMissing =>
      'Kurs olinmadi: internetni tekshiring yoki qoʻlda kiriting';

  @override
  String get usdRateEdit => 'Kursni oʻzgartirish';

  @override
  String get profitHintExact => 'Tushum − sotilganlar tannarxi − xarajatlar';

  @override
  String get cashFlow => 'Pul oqimi';

  @override
  String get cashFlowHint =>
      'Tushum − mato xarid − toʻlangan oylik − xarajatlar';

  @override
  String get costOfSales => 'Sotilganlar tannarxi';

  @override
  String get defectsCost => 'Brak mato';

  @override
  String get processTitle => 'Jarayon (hozir)';

  @override
  String processInWork(Object n) {
    return 'ishda $n';
  }

  @override
  String processDone(Object n) {
    return 'tayyor $n';
  }

  @override
  String get processEmpty => 'Hozir ishda hech narsa yoʻq';

  @override
  String get cuttingNow => 'Bichilyapti';

  @override
  String uncostedWarn(Object n) {
    return '$n ta sotuvda tannarx nomaʼlum (mato narxi yoki bichuv yozilmagan)';
  }

  @override
  String get expenseKind => 'Turi';

  @override
  String get expenseKindRent => 'Ijara';

  @override
  String get expenseKindUtilities => 'Svet, gaz, suv';

  @override
  String get expenseKindMarket => 'Bozorlik';

  @override
  String get expenseKindOther => 'Boshqa';

  @override
  String get currencySom => 'soʻm';

  @override
  String get currencyUsd => '\$';

  @override
  String inUsd(Object usd) {
    return '$usd \$';
  }

  @override
  String get materialPerPiece => 'Mato (1 donaga)';

  @override
  String get laborPerPiece => 'Ish haqi (1 donaga)';

  @override
  String get overheadPerPiece => 'Umumiy xarajat (1 donaga, oʻtgan oy)';

  @override
  String get costPrice => 'Tannarx (1 dona)';

  @override
  String setCostPrice(Object n) {
    return 'Komplekt tannarxi ($n qism)';
  }

  @override
  String get estimated => 'taxminiy';

  @override
  String get costNotReady =>
      'Tannarx hali hisoblanmadi: mato narxi va bichuv kerak';

  @override
  String get modelProfitTitle => 'Modellar boʻyicha foyda';

  @override
  String soldPcs(Object n) {
    return 'sotildi $n';
  }

  @override
  String get stockValue => 'Ombordagi tayyor mahsulot qiymati';

  @override
  String get fabricValue => 'Ombordagi mato qiymati';

  @override
  String get rawMaterials => 'Xomashyo (mato)';

  @override
  String get productsTitle => 'Mahsulotlar';

  @override
  String get whereWhat => 'Nima qayerda';

  @override
  String belowCostWarn(Object cost) {
    return 'Tannarxdan arzon: $cost dan kam';
  }

  @override
  String get nastelKg => '1 nastel, kg';

  @override
  String get nastelPcs => '1 nastelda dona';

  @override
  String get nastelHint =>
      'Bichuv hali yoʻq boʻlsa — tannarx shu boʻyicha taxminan';

  @override
  String get extraService => 'Qoʻshimcha xizmat';

  @override
  String get modelCode => 'Model kodi';

  @override
  String get overheadInfoHint =>
      'Maʼlumot uchun: oʻtgan oy xarajati ÷ qadoqlangan dona. Tannarxga qoʻshilmaydi — foydadan alohida ayiriladi.';

  @override
  String costPriceIs(String cost) {
    return 'Tannarx: $cost soʻm';
  }

  @override
  String costAndProfit(String cost, String profit) {
    return 'Tannarx: $cost soʻm · foyda: $profit soʻm';
  }

  @override
  String get kitPriceEdit => 'Komplekt narxi';

  @override
  String get defectsQuestion => 'Brak bormi?';

  @override
  String get defectsPcs => 'Brak (dona)';

  @override
  String defectsTooMany(int n) {
    return 'Brak $n donadan kam boʻlishi kerak';
  }

  @override
  String get extraServicePrice => 'Xizmat narxi';

  @override
  String get nastelFabric => 'Nastel matosi';

  @override
  String get nastelSection => 'Nastel (tannarx uchun)';

  @override
  String get notSelected => 'Tanlanmagan';

  @override
  String get stageBusyCaption => 'Jarayonda';

  @override
  String acceptedTodayCaption(int n) {
    return 'bugun qabul: $n';
  }

  @override
  String get acceptedTodayLabel => 'bugun qabul';

  @override
  String inWorkCount(int n) {
    return 'Ishda: $n';
  }

  @override
  String openDefectsCount(int n) {
    return 'Tuzatilmagan brak: $n ta';
  }

  @override
  String unsentEntries(int n) {
    return 'Yuborilmagan yozuvlar: $n';
  }

  @override
  String get soldTodayCaption => 'bugun sotildi';

  @override
  String get stockNotUpdated => 'Qoldiq yangilanmadi';

  @override
  String get stockWillRefresh => 'Internet kelganda oʻzi yangilanadi';

  @override
  String get unsentInaccurate => 'Yuborilmagan yozuvlar bor, son aniq emas';

  @override
  String get branchTodayTotalCaption => 'bugun, barcha boʻlimlar jami';

  @override
  String get branchTableHint =>
      'Raqam — tanlangan davrda shu bosqichda qabul qilingan komplekt soni.';

  @override
  String get modelInfo => 'Model maʼlumoti';

  @override
  String get noPricesYet => 'Narxlar hali belgilanmagan';

  @override
  String get defectsTitle => 'Braklar';

  @override
  String get defectsOpenTab => 'Tuzatilmagan';

  @override
  String get defectsFixedTab => 'To‘g‘irlangan';

  @override
  String get defectsNone => 'Brak yo‘q';

  @override
  String get defectsFixedNone => 'To‘g‘irlangan brak hali yo‘q';

  @override
  String get markDefect => 'Brak deb belgilash';

  @override
  String get markDefectAsk => 'Nechta dona brak?';

  @override
  String get markFixed => 'To‘g‘irlandi';

  @override
  String get markFixedAsk => 'Nechta dona to‘g‘irlandi?';

  @override
  String get defectMarkedToast => 'Brak belgilandi';

  @override
  String get defectFixedToast => 'To‘g‘irlandi: dona yaroqli bo‘ldi';

  @override
  String get fixedNoPayNote => 'To‘g‘irlangan donaga ish haqi yozilmaydi';

  @override
  String defectOpenCount(int n) {
    return 'Tuzatilmagan brak: $n dona';
  }

  @override
  String defectFixedCount(int n) {
    return 'To‘g‘irlangan: $n dona';
  }

  @override
  String defectMax(int n) {
    return 'Eng ko‘pi $n dona';
  }

  @override
  String payConfirmAsk(String name, String sum) {
    return '«$name»: $sum toʻlansinmi?';
  }

  @override
  String get previousPeriod => 'Oldingi davr';

  @override
  String get nextPeriod => 'Keyingi davr';

  @override
  String get noOrders => 'Hozircha zakaz yoʻq';

  @override
  String get orderCancelAction => 'Bekor qilish';

  @override
  String get outboxEmpty => 'Hammasi serverga yuborilgan';

  @override
  String outboxRejectedHint(int n) {
    return '$n ta yozuvni server qabul qilmadi';
  }

  @override
  String get outboxOnlineHint => 'Internet bor — «Qayta urinish»ni bosing';

  @override
  String get branchesTitle => 'Filiallar';

  @override
  String get moneyTitle => 'Pul';

  @override
  String get salesAndStock => 'Sotuv va ombor';

  @override
  String get duesTitle => 'Oylik, qarz, zakazlar';

  @override
  String get stageCutDone => 'Bichildi';

  @override
  String get stageSewnDone => 'Tikildi';

  @override
  String get stagePackedDone => 'Qadoqlandi';

  @override
  String get fabricWarehouse => 'Mato ombori';

  @override
  String get overdueOrdersLabel => 'Kechikkan zakazlar';

  @override
  String get customerDebts => 'Mijozlar qarzi';

  @override
  String dataMissing(Object parts) {
    return 'Yuklanmadi: $parts';
  }

  @override
  String get partSalesReport => 'sotuv hisoboti';

  @override
  String get partFabricReport => 'mato hisoboti';

  @override
  String get partFabricMoves => 'mato kirimi';

  @override
  String get partSalaryPayments => 'oylik toʻlovlari';

  @override
  String get partDebts => 'qarzlar';

  @override
  String get partPurchases => 'bozorlik';

  @override
  String get staffAndSalary => 'Xodimlar va oylik';

  @override
  String get productionStagesHint =>
      'Har bosqich alohida: shu davrda qabul qilingan komplekt soni.';

  @override
  String get stageAverlok => 'Averlok';

  @override
  String get stageTikuvChok => 'Tikuv (chok)';

  @override
  String get stageRaspa => 'Raspa';

  @override
  String get stageChistka => 'Chistka';

  @override
  String get stagePiston => 'Piston';

  @override
  String get stageDazmol => 'Dazmol';

  @override
  String get komplektParts => 'Komplekt tarkibi';

  @override
  String get stagePricesTitle => 'Bosqich narxlari (1 komplekt)';

  @override
  String stageEffective(String v) {
    return 'Ishchiga: $v';
  }

  @override
  String get addDtf => '+ DTF qoʻshish';

  @override
  String get dtfPlace => 'Joyi';

  @override
  String get dtfPlaceHint => 'Koʻkrak, Orqa';

  @override
  String get dtfPrice => 'DTF narxi';

  @override
  String get deleteDtfQuestion => 'DTF qatori oʻchirilsinmi?';

  @override
  String get wagePerSet => 'Ish haqi (komplekt)';

  @override
  String get dtfTotal => 'DTF jami';

  @override
  String get materialPerSet => 'Mato (komplekt)';

  @override
  String get costPriceSet => 'Tannarx (komplekt)';

  @override
  String get tarkibRequired =>
      'Narx uchun komplekt tarkibini tanlang (masalan, Kofta + Shim)';

  @override
  String get modelPrices => 'Narxlar';

  @override
  String get tarkibFirstHint =>
      'Avval model maʼlumotida komplekt tarkibini tanlang';

  @override
  String get openModelInfo => 'Model maʼlumoti';

  @override
  String get discardChangesQuestion => 'Saqlanmagan o‘zgarishlar o‘chsinmi?';

  @override
  String get discardChanges => 'Chiqish';
}

/// The translations for Uzbek, using the Cyrillic script (`uz_Cyrl`).
class AppL10nUzCyrl extends AppL10nUz {
  AppL10nUzCyrl() : super('uz_Cyrl');

  @override
  String get defectShort => 'Брак';

  @override
  String get fabricInShort => 'Келди';

  @override
  String chainTaken(int n) {
    return 'Кейинги бўлим бундан $n тасини олган: ундан кам қилиб бўлмайди';
  }

  @override
  String get onlyBossEdits => 'Фақат бос ёки админ ўзгартиради';

  @override
  String get fabricReturned => 'Қайтди';

  @override
  String get fabricTaken => 'Олинган мато';

  @override
  String get fabricName => 'Мато номи';

  @override
  String get appTitle => 'Mini BOSS';

  @override
  String get chooseAccount => 'Кириш учун ҳисобингизни танланг';

  @override
  String get addAccount => 'Бошқа ҳисоб';

  @override
  String get phone => 'Телефон';

  @override
  String get password => 'Парол';

  @override
  String get loginBtn => 'Кириш';

  @override
  String get serverAddress => 'Сервер манзили';

  @override
  String get language => 'Тил';

  @override
  String get appearance => 'Кўриниш';

  @override
  String get themeLight => 'Оқ';

  @override
  String get themeDark => 'Қора';

  @override
  String get themeBlackGold => 'Қора ва тилларанг';

  @override
  String get langCyrl => 'Ўзбекча (кирилл)';

  @override
  String get langLatn => 'Oʻzbekcha (lotin)';

  @override
  String get roleBos => 'Бошлиқ';

  @override
  String get roleAdmin => 'Асосий бошқарувчи';

  @override
  String get roleManager => 'Бошқарувчи';

  @override
  String branchN(Object n) {
    return '$n-филиал';
  }

  @override
  String get quickLogin => 'Намойиш режими — маълумот сақланмайди';

  @override
  String get byBranches => 'Филиаллар бўйича';

  @override
  String revenue(Object sum) {
    return 'Тушум: $sum сўм';
  }

  @override
  String get readyStock => 'Тайёр маҳсулот';

  @override
  String get newSale => 'Сотув ёзиш';

  @override
  String writer(Object name) {
    return 'Ёзган: $name';
  }

  @override
  String get roleSeller => 'Сотувчи';

  @override
  String get roleWarehouse => 'Омборчи';

  @override
  String get roleTailor => 'Ишчи';

  @override
  String get pinSet => 'PIN ўрнатинг';

  @override
  String get pinRepeat => 'PIN-ни такрорланг';

  @override
  String get pinEnter => 'PIN-ни киритинг';

  @override
  String pinWrong(Object n) {
    return 'PIN нотўғри. Қолган уриниш: $n';
  }

  @override
  String get pinMismatch => 'PIN-лар мос келмади';

  @override
  String get pinForgot => 'PIN-ни унутдим';

  @override
  String get pinSkip => 'Ҳозирча керак эмас';

  @override
  String get errNetwork => 'Интернет билан боғланиб бўлмади';

  @override
  String get errUnauthorized => 'Сессия тугади. Қайта киринг';

  @override
  String get errNotFound => 'Топилмади';

  @override
  String get errTooLarge => 'Ҳажм катта';

  @override
  String get errValidation => 'Маълумот нотўғри. Администраторга айтинг';

  @override
  String errServer(Object id) {
    return 'Сервер хатоси. Хато рақами: $id';
  }

  @override
  String get errDbDown => 'Сервер вақтинча ишламаяпти. Кейинроқ уриниб кўринг';

  @override
  String errTooMany(Object seconds) {
    return 'Жуда кўп уриниш. $seconds сония кутинг';
  }

  @override
  String get errUnknown => 'Номаълум хато';

  @override
  String get save => 'Сақлаш';

  @override
  String get cancel => 'Бекор қилиш';

  @override
  String get back => 'Орқага';

  @override
  String get retry => 'Қайта уриниш';

  @override
  String get loading => 'Юкланмоқда…';

  @override
  String get noData => 'Маълумот йўқ';

  @override
  String get logout => 'Чиқиш';

  @override
  String get yes => 'Ҳа';

  @override
  String get no => 'Йўқ';

  @override
  String get delete => 'Ўчириш';

  @override
  String get deleted => 'Ўчирилди';

  @override
  String get deleteModelQuestion => 'Модел ўчирилсинми?';

  @override
  String get holdToEdit => 'Ўзгартириш учун босиб туринг';

  @override
  String get tapToEdit => 'Ўзгартириш ёки ўчириш учун ёзувни босинг';

  @override
  String writtenByYou(Object n) {
    return 'Сиз ёзган: $n ёзув';
  }

  @override
  String get inStock => 'Омборда';

  @override
  String get models => 'Моделлар';

  @override
  String get otherDepartments => 'Бошқа бўлимлар';

  @override
  String get allDepartments => 'Барча бўлимлар';

  @override
  String deleteQuestionNamed(Object name) {
    return '«$name» ўчирилсинми?';
  }

  @override
  String get edit => 'Таҳрирлаш';

  @override
  String get search => 'Қидириш';

  @override
  String get today => 'Бугун';

  @override
  String get todayWorkVolume => 'Бугун киритилган иш';

  @override
  String get production => 'Ишлаб чиқариш';

  @override
  String get saved => 'Сақланди';

  @override
  String get queued => 'Навбатга қўшилди, интернет келганда юборилади';

  @override
  String get offline => 'Оффлайн';

  @override
  String rejectedBanner(Object n) {
    return '$n та ёзув серверга қабул қилинмади — босинг';
  }

  @override
  String logoutUnsent(Object n) {
    return '$n та ёзув серверга юборилмаган. Чиқсангиз улар ўчиб кетади. Барибир чиқилсинми?';
  }

  @override
  String get tapToCorrect => 'Қолдиқни тузатиш учун матони босинг';

  @override
  String get actualStock => 'ҳақиқий қолдиқ';

  @override
  String get correctReason => 'Тузатиш сабаби';

  @override
  String remainsAfter(Object v) {
    return 'Қолади: $v';
  }

  @override
  String get unsent => 'Юборилмаганлар';

  @override
  String get stageBichuv => 'Бичув';

  @override
  String get stageTikuv => 'Тикув';

  @override
  String get stageUpakovka => 'Упаковка';

  @override
  String get workerBichuv => 'Бичувчи';

  @override
  String get workerTikuv => 'Тикувчи';

  @override
  String get workerUpakovka => 'Упаковкачи';

  @override
  String get partKostyum => 'Костюм';

  @override
  String get partIshton => 'Иштон';

  @override
  String get partKofta => 'Кўйлак';

  @override
  String orderLeft(Object n) {
    return 'Қолди: $n';
  }

  @override
  String get orderComplete => 'Бажарилди';

  @override
  String get newEntry => 'Янги ёзув';

  @override
  String dayTotal(Object n) {
    return 'Кунлик жами: $n та';
  }

  @override
  String get entries => 'Ёзувлар';

  @override
  String get noEntriesDay => 'Бу кунда ёзув йўқ';

  @override
  String pcs(Object n) {
    return '$n та';
  }

  @override
  String pcsShort(Object n) {
    return '$n та';
  }

  @override
  String get mainStore => 'Кичик омбор';

  @override
  String get cutStock => 'Бичилган';

  @override
  String todayPlus(Object n) {
    return 'бугун +$n';
  }

  @override
  String notPassedTo(Object step) {
    return '$stepга ўтмаган';
  }

  @override
  String get packedTodayCaption => 'бугун қадоқланди';

  @override
  String get readyForSaleCaption => 'қадоқланган, сотувга тайёр';

  @override
  String get partLabelMulti => 'Қисмлар (бир нечтасини танлаш мумкин)';

  @override
  String get ringsTitle => 'Бичилганга нисбатан, бошидан бери';

  @override
  String leftPcs(Object n) {
    return 'қолди $n та';
  }

  @override
  String todayPcs(Object n) {
    return 'бугун $n та';
  }

  @override
  String activeCount(Object n) {
    return '$n та фаол';
  }

  @override
  String get todayPurchasesTitle => 'Бугунги бозорлик';

  @override
  String purchasesCountToday(Object n) {
    return 'бугун $n та харид';
  }

  @override
  String get profitExpense => 'Фойда ва харажат';

  @override
  String get ok => 'Тайёр';

  @override
  String get add => 'Қўшиш';

  @override
  String get confirm => 'Тасдиқлаш';

  @override
  String get close => 'Ёпиш';

  @override
  String get all => 'Ҳаммаси';

  @override
  String get more => 'Яна';

  @override
  String get profile => 'Профил';

  @override
  String get from => 'Дан';

  @override
  String get to => 'Гача';

  @override
  String get demoMode => 'Намойиш режими (сервер керак эмас)';

  @override
  String get som => 'сўм';

  @override
  String get kg => 'кг';

  @override
  String get meter => 'метр';

  @override
  String get dashboard => 'Бош саҳифа';

  @override
  String get warehouse => 'Омбор';

  @override
  String get staff => 'Ходимлар';

  @override
  String get reports => 'Ҳисоботлар';

  @override
  String get orders => 'Заказлар';

  @override
  String get salary => 'Ойлик';

  @override
  String get mySalary => 'Ойлигим';

  @override
  String get myWork => 'Менинг ишим';

  @override
  String get mySales => 'Менинг сотувларим';

  @override
  String get homeDepartments => 'Бўлимлар';

  @override
  String get toSales => 'Сотувга';

  @override
  String get saleHandoff => 'Сотувга бериш';

  @override
  String orderTitle(Object model) {
    return 'Заказ: $model';
  }

  @override
  String ordersLeft(Object n) {
    return '$n та қолди';
  }

  @override
  String overdueOrders(Object n) {
    return 'Кечиккан заказлар: $n';
  }

  @override
  String unpricedWork(Object n) {
    return 'Нархсиз ёзувлар: $n';
  }

  @override
  String get todayGiven => 'Бугун бердим';

  @override
  String get todayWritten => 'Бугун ёзганларим';

  @override
  String entriesSummary(Object entries, Object quantity) {
    return '$entries ёзув · $quantity та';
  }

  @override
  String get workWriteTitle => 'Иш ёзиш';

  @override
  String get department => 'Бўлим';

  @override
  String get worker => 'Ишчи';

  @override
  String workersCount(Object n) {
    return '$n ишчи';
  }

  @override
  String get model => 'Модель';

  @override
  String get itemType => 'Тури';

  @override
  String get color => 'Ранги';

  @override
  String get size => 'Размери';

  @override
  String get quantityQuestion => 'Нечта?';

  @override
  String get note => 'Изоҳ';

  @override
  String get chooseOrder => 'Заказ (ихтиёрий)';

  @override
  String get noOrder => 'Заказсиз';

  @override
  String get chooseWorkerFirst => 'Аввал ишчини танланг';

  @override
  String get chooseProductFirst => 'Аввал маҳсулотни танланг';

  @override
  String get editQuantity => 'Сонини ўзгартириш';

  @override
  String get deleteQuestion => 'Ёзув ўчирилсинми?';

  @override
  String get customerQuestion => 'Кимга берилди?';

  @override
  String get newCustomer => 'Янги мижоз';

  @override
  String get customerName => 'Мижоз номи';

  @override
  String get searchCustomer => 'Мижозни қидириш';

  @override
  String stockLeft(Object left, Object stock) {
    return 'Омборда: $stock та → Қолади: $left та';
  }

  @override
  String get stockEmpty => 'Омборда йўқ';

  @override
  String get notEnough => 'Омборда етарли эмас';

  @override
  String get unitPrice => 'Нархи (1 дона)';

  @override
  String get setPrice => '1 та маҳсулот иш ҳақи';

  @override
  String get setPriceAction => 'Маҳсулот нархини белгилаш';

  @override
  String get priceMustBePositive => 'Иш ҳақи 0 дан катта бўлиши керак.';

  @override
  String get setPriceHint =>
      'Ҳар бир босқич ишчиси 1 та маҳсулот (иштон + кофта + костюм) учун шу нархни олади. Нарх қисмларга ўзи бўлинади.';

  @override
  String get departmentsNeedBranch =>
      'Аввал ҳар бир бўлимни ўз филиалига бириктиринг, кейин нархни киритинг.';

  @override
  String get noPriceTargets =>
      'Нархни тақсимлаш учун бўлим ва маҳсулот қисмлари керак.';

  @override
  String totalSum(Object sum) {
    return 'Жами: $sum сўм';
  }

  @override
  String get customers => 'Мижозлар';

  @override
  String get fabricReceived => 'Мато келди';

  @override
  String get toCutting => 'Бичувга';

  @override
  String get defectWrite => 'Брак ёзиш';

  @override
  String get stockTab => 'Қолдиқ';

  @override
  String get fabricStock => 'Омборда бор:';

  @override
  String get fabricStep1 => '1. Қайси мато?';

  @override
  String fabricStep2(Object unit) {
    return '2. Неча $unit?';
  }

  @override
  String fabricStep3(Object unit) {
    return '3. 1 $unit нархи:';
  }

  @override
  String fabricCalc(Object price, Object qty, Object sum, Object unit) {
    return '$qty $unit × $price = $sum сўм';
  }

  @override
  String get stateInProgress => 'Жараёнда';

  @override
  String get stateDone => 'Қабул қилинди';

  @override
  String fabricPerPiece(String kg) {
    return '1 донага: $kg кг мато';
  }

  @override
  String get changeQty => 'Сонини ўзгартириш';

  @override
  String get noteOptional => 'Номи ёки изоҳ (ихтиёрий)';

  @override
  String get fabricQty => 'Миқдори';

  @override
  String get branchRequired => 'Сақлашдан олдин филиални танланг';

  @override
  String get branchNotAssigned => 'Аккаунтга филиал бириктирилмаган';

  @override
  String get branchUnavailable => 'Филиаллар рўйхати топилмади';

  @override
  String get specificDate => 'Аниқ сана';

  @override
  String get previousDay => 'Олдинги кун';

  @override
  String get nextDay => 'Кейинги кун';

  @override
  String get historySubtitle => '15 кунлик ойлик ва ҳисоб';

  @override
  String get partPrices => 'Қисм нархи (ҳамма бўлимга)';

  @override
  String get variesByDept => 'бўлимда ҳар хил';

  @override
  String get byDepartmentHint =>
      'Пастда — бўлим бўйича алоҳида нарх (босиб ўзгартиринг).';

  @override
  String partPriceAll(Object part) {
    return '$part — 1 дона нархи';
  }

  @override
  String get salaryEarned => 'Ҳисобланган ойлик';

  @override
  String get salaryLeft => 'Қолдиқ (берилмаган)';

  @override
  String get workersLabel => 'Ишчилар';

  @override
  String get piecesLabel => 'Жами дона';

  @override
  String get salaryNeedsServer =>
      'Сумма серверда рухсат очилгач кўринади; ҳозир дона сони.';

  @override
  String get noEntriesPeriod => 'Бу даврда ёзув йўқ';

  @override
  String get noMoneyPeriod => 'Бу даврда сотув ва чиқим йўқ';

  @override
  String get salePrice => 'Сотув нархи';

  @override
  String get byWorkers => 'Ишчилар бўйича';

  @override
  String get mainFabricStore => 'Асосий омбор (мато)';

  @override
  String get notGivenToCutting => 'бичувга берилмаган';

  @override
  String get transferQty => 'Нечта қўйилсин?';

  @override
  String inPackagingWaiting(Object n) {
    return 'Тикувда $n та мол турибди';
  }

  @override
  String get nothingToTransfer => 'Тикувда ўтказиладиган мол йўқ';

  @override
  String get transferAll => 'Ҳаммасини Кичик омборга ўтказиш';

  @override
  String transferAllAsk(Object n) {
    return 'Тикувдаги $n та мол Кичик омборга ўтказилсинми? Тикув 0 га тушади.';
  }

  @override
  String get fromPackaging => 'Тикувдан';

  @override
  String get fabricLength => 'Узунлиги';

  @override
  String get fabricWidth => 'Эни';

  @override
  String get fabricCount => 'Сони';

  @override
  String get pcsUnit => 'та';

  @override
  String get period => 'Давр';

  @override
  String get salaryTotal => 'Жами тўланади:';

  @override
  String balanceAmount(Object sum) {
    return 'Қолдиқ: $sum сўм';
  }

  @override
  String get excelDownload => 'Excelга юклаш';

  @override
  String get excelDone => 'Excel файл тайёр';

  @override
  String get earned => 'Ҳисобланган';

  @override
  String get bonus => 'Бонус';

  @override
  String get penalty => 'Жарима';

  @override
  String get paidLabel => 'Тўланган';

  @override
  String get balanceLabel => 'Берилиши керак';

  @override
  String get payNow => 'Тўланди';

  @override
  String get payAmount => 'Сумма';

  @override
  String get advance => 'Аванс';

  @override
  String get monthlyPay => 'Ойлик';

  @override
  String get cash => 'Нақд';

  @override
  String get card => 'Карта';

  @override
  String get closePeriod => 'Давр ёпилсин';

  @override
  String get reopenPeriod => 'Давр қайта очилсин';

  @override
  String get periodClosed => 'Давр ёпиқ';

  @override
  String get periodOpen => 'Давр очиқ';

  @override
  String unpricedWarning(Object n) {
    return 'Нархи қўйилмаган ёзувлар: $n';
  }

  @override
  String piecesWorked(Object n) {
    return '$n та';
  }

  @override
  String get noPeriods => 'Давр ёпилмаган';

  @override
  String get plan => 'Режа';

  @override
  String get ready => 'Тайёр';

  @override
  String get sold => 'Сотилган';

  @override
  String get deadline => 'Муддат';

  @override
  String get statusNew => 'Янги';

  @override
  String get statusActive => 'Жараёнда';

  @override
  String get statusDone => 'Тугади';

  @override
  String get statusCancelled => 'Бекор';

  @override
  String get overdue => 'Кечиккан';

  @override
  String get newOrder => 'Янги заказ';

  @override
  String get planQty => 'Режа сони';

  @override
  String get stagesTitle => 'Босқичлар бўйича';

  @override
  String get orderLabel => 'Заказ';

  @override
  String get planByColors => 'Режа сони (рангларнинг йиғиндиси)';

  @override
  String get composition => 'Таркиби';

  @override
  String get addStaff => 'Ходим қўшиш';

  @override
  String get fullName => 'Ф.И.Ш.';

  @override
  String get role => 'Лавозим';

  @override
  String get blocked => 'Блокланган';

  @override
  String get active => 'Фаол';

  @override
  String get block => 'Блоклаш';

  @override
  String get activate => 'Фаоллаштириш';

  @override
  String get resetPassword => 'Паролни тиклаш';

  @override
  String get forceLogout => 'Ҳамма қурилмадан чиқариш';

  @override
  String get monthlySalary => 'Белгиланган ойлик';

  @override
  String get newPassword => 'Янги парол';

  @override
  String get productionReport => 'Ишлаб чиқариш';

  @override
  String get salesReport => 'Сотув';

  @override
  String get fabricReport => 'Мато';

  @override
  String get totalPieces => 'Жами дона';

  @override
  String get byDays => 'Кунлар бўйича';

  @override
  String get firstName => 'Исм';

  @override
  String get lastName => 'Фамилия';

  @override
  String get birthDate => 'Туғилган сана';

  @override
  String get address => 'Манзил';

  @override
  String get extraPhone => 'Қўшимча телефон';

  @override
  String get changePassword => 'Паролни ўзгартириш';

  @override
  String get passwords => 'Пароллар';

  @override
  String get passwordsHint => 'Ходимни босинг ва янги парол беринг';

  @override
  String newPasswordFor(Object name) {
    return '$name: янги парол';
  }

  @override
  String get oldPassword => 'Эски парол';

  @override
  String get changePin => 'PIN-ни ўзгартириш';

  @override
  String get phoneReadonly => 'Телефонни фақат бошлиқ ўзгартиради';

  @override
  String get serverNotConnected => 'Бу амал серверга уланганда ишлайди';

  @override
  String get orderCancelQuestion => 'Заказ бекор қилинсинми?';

  @override
  String get orderDoneQuestion => 'Заказ тугади деб белгилансинми?';

  @override
  String get excel => 'Excel';

  @override
  String get mySalesShort => 'Сотувларим';

  @override
  String chooseMissing(Object fields) {
    return 'Танланг: $fields';
  }

  @override
  String savedEntry(Object n, Object name) {
    return 'Сақланди: $name · $n та';
  }

  @override
  String takeAll(Object n) {
    return 'Ҳаммаси: $n та';
  }

  @override
  String get addColor => 'Ранг қўшиш';

  @override
  String get addWork => 'Иш қўшиш';

  @override
  String get workName => 'Иш номи';

  @override
  String get addModel => 'Модел қўшиш';

  @override
  String get modelCodeOrName => 'Модел рақами ёки номи';

  @override
  String get modelCodeHint => 'Масалан: 1101 — Туяқушча';

  @override
  String get pickModel => 'Моделни танланг';

  @override
  String get pickColor => 'Рангни танланг';

  @override
  String get noWorkYet => 'Ҳали иш ёзилмаган';

  @override
  String pieceRate(Object price) {
    return '1 дона: $price сўм';
  }

  @override
  String workFormula(Object price, Object quantity, Object sum) {
    return '$quantity та × $price = $sum сўм';
  }

  @override
  String workTotal(Object quantity) {
    return 'Жами: $quantity та';
  }

  @override
  String get workDone => 'Қилган иши';

  @override
  String get onlyOwnTodayEntry =>
      'Фақат ўзингиз ёзган бугунги ёзувни ўзгартира оласиз';

  @override
  String get branchLabel => 'Филиал';

  @override
  String get addFabric => 'Мато қўшиш';

  @override
  String get otherCustomer => 'Бошқа харидор';

  @override
  String get pickCustomerFirst => 'Кимга берилганини танланг';

  @override
  String get partLabel => 'Қисми';

  @override
  String forceLogoutQuestion(Object name) {
    return '«$name» ҳамма қурилмадан чиқарилсинми?';
  }

  @override
  String get passwordMin8 => 'Парол камида 8 белги бўлсин';

  @override
  String get done => 'Бажарилди';

  @override
  String get pieceRates => 'Ишбай нархлар';

  @override
  String get pieceRateAsk => 'Нарх?';

  @override
  String get pieceRatesHint => '1 дона учун иш ҳақи. Ўзгартириш учун босинг';

  @override
  String get allBranches => 'Ҳамма филиал';

  @override
  String get addBranch => 'Филиал қўшиш';

  @override
  String get pickColorOptional => 'Ранги (ихтиёрий)';

  @override
  String modelNamed(Object name) {
    return 'Модель $name';
  }

  @override
  String sizeNamed(Object name) {
    return 'размер $name';
  }

  @override
  String get noRateYet => 'Нарх қўйилмаган';

  @override
  String get salesAll => 'Сотувлар';

  @override
  String get notSent => 'Юборилмаган';

  @override
  String get offlineCached => 'Интернет йўқ — охирги сақланган маълумот';

  @override
  String layersNote(Object layers, Object perLayer) {
    return '$perLayer × $layers қават';
  }

  @override
  String get addPart => 'Янги қисм';

  @override
  String get partNameHint => 'Масалан: кофта, иштон';

  @override
  String get pickPartFirst => 'Қисмни танланг';

  @override
  String get layerCalc => 'Қават ҳисоби';

  @override
  String get perLayer => '1 қаватда';

  @override
  String get layerCount => 'Қават сони';

  @override
  String estimateQty(Object count) {
    return 'Тахминан: $count та';
  }

  @override
  String get actualQty => 'Ҳақиқий сони';

  @override
  String qtyDiff(Object diff) {
    return 'Фарқ: $diff та';
  }

  @override
  String get modelPhoto => 'Модел расми';

  @override
  String get addPhoto => 'Расм қўшиш';

  @override
  String get changePhoto => 'Расмни алмаштириш';

  @override
  String get takePhoto => 'Камера';

  @override
  String get fromGallery => 'Галерея';

  @override
  String get photoSaved => 'Расм сақланди';

  @override
  String get photoTooBig => 'Расм 5 МБ дан катта';

  @override
  String get auditLog => 'Ўзгаришлар тарихи';

  @override
  String get auditEmpty => 'Ҳали ўзгариш йўқ';

  @override
  String get auditAdded => 'қўшди';

  @override
  String get auditChanged => 'ўзгартирди';

  @override
  String get auditDeleted => 'ўчирди';

  @override
  String get auditBefore => 'Олдин';

  @override
  String get auditAfter => 'Кейин';

  @override
  String get loadMore => 'Яна кўрсатиш';

  @override
  String get auditLogin => 'тизимга кирди';

  @override
  String get auditLoginFailed => 'кира олмади (парол хато)';

  @override
  String get auditLogout => 'тизимдан чиқди';

  @override
  String get auditExport => 'Excelга юклади';

  @override
  String get auditPayment => 'тўлов қилди';

  @override
  String get finance => 'Молия';

  @override
  String get bossManagement => 'Бошқарув';

  @override
  String get income => 'Тушум';

  @override
  String get expense => 'Чиқим';

  @override
  String get profit => 'Фойда';

  @override
  String get fabricPurchase => 'Мато харид';

  @override
  String get salaryPaid => 'Тўланган ойлик';

  @override
  String get customersDebt => 'Мижозлар қарзи';

  @override
  String get last7Days => '7 кун';

  @override
  String get thisMonth => 'Шу ой';

  @override
  String get staffPermissions => 'Ходимлар рухсатлари';

  @override
  String get changeCustomer => 'Мижозни алмаштириш';

  @override
  String get photos => 'Расмлар';

  @override
  String get yesterday => 'Кеча';

  @override
  String get thisYear => 'Шу йил';

  @override
  String get sales => 'Сотув';

  @override
  String get topCustomers => 'Мижозлар';

  @override
  String get writtenByManagers => 'Бошқарувчилар ёзган';

  @override
  String entriesCount(int n) {
    return '$n та ёзув';
  }

  @override
  String get expenseBreakdown => 'Чиқим таркиби';

  @override
  String get ledger => 'Кирим-чиқим дафтари';

  @override
  String get purchases => 'Бозорлик';

  @override
  String get addPurchase => 'Харажат ёзиш';

  @override
  String get purchaseName => 'Нима олинди';

  @override
  String get purchaseAmount => 'Тўланган пул';

  @override
  String get spentTotal => 'Жами сарф';

  @override
  String get cancelReason => 'Бекор қилиш сабаби';

  @override
  String get cancelledMark => 'бекор қилинган';

  @override
  String get thisWeekShort => 'Ҳафта';

  @override
  String get longPressCancel => 'Хато ёзилганини босиб туриб бекор қилинг';

  @override
  String get cutDetails => 'Қўшимча: қават, мато';

  @override
  String get layersCount => 'Қават сони';

  @override
  String get perLayerCount => '1 қаватда дона';

  @override
  String get fabricKg => 'Мато кг';

  @override
  String get fabricMeters => 'Мато метр';

  @override
  String get foldedWidth => 'Букланган эни';

  @override
  String get cm => 'см';

  @override
  String cutEstimate(int n) {
    return 'Тахмин: $n дона';
  }

  @override
  String cutDiff(String d) {
    return 'фарқ $d';
  }

  @override
  String get markerPhoto => 'Маркер (чизма) расми';

  @override
  String get addMarker => 'Маркер расмини қўшиш';

  @override
  String get markerLater =>
      'Ёзув навбатда: интернет келгач, ёзувни очиб маркер расмини қўшинг';

  @override
  String get markerFailed =>
      'Ёзув сақланди, лекин расм юкланмади. Ёзувни очиб расмни қайта қўшинг';

  @override
  String get noColorChoice => 'Рангсиз';

  @override
  String get noSizeChoice => 'Размерсиз';

  @override
  String get loginPhoneInvalid =>
      'Телефон рақамини +998 ва 9 рақам билан киритинг';

  @override
  String get loginPasswordEmpty => 'Паролни киритинг';

  @override
  String get workEntry => 'Иш ёзуви';

  @override
  String get closePeriodAsk =>
      'Давр ёпилсинми? Ёпилгандан кейин бонус ва жарима ўзгармайди.';

  @override
  String get reopenPeriodAsk => 'Давр қайта очилсинми?';

  @override
  String get reasonMin3 => 'Сабабни камида 3 ҳарф билан ёзинг';

  @override
  String get fileOpenFailed => 'Файл сақланди, лекин очиб бўлмади';

  @override
  String get invalidAmount => 'Сумма нотўғри: фақат рақам, масалан 1 500 000';

  @override
  String chainCame(Object came, Object done, Object from) {
    return '$fromдан $came та келди, $done та ёзилган';
  }

  @override
  String chainLeft(Object n) {
    return 'Яна $n та ёзиш мумкин';
  }

  @override
  String chainOnlyLeft(Object n) {
    return 'Фақат $n та қолди';
  }

  @override
  String chainNoneLeft(Object from) {
    return '$fromдан ҳаммаси ёзилган, қолмади';
  }

  @override
  String get addDepartment => 'Бўлим қўшиш';

  @override
  String get departmentName => 'Бўлим номи';

  @override
  String get otherName => 'Бошқа ном';

  @override
  String get createChain => 'Бичув → Упаковка занжирини яратиш';

  @override
  String get createChainAsk =>
      'Бу филиалда Бичув, Тикув, Чистка, Дазмол ва Упаковка бўлимлари яратилсинми?';

  @override
  String addDepartmentNamed(Object name) {
    return '«$name» бўлими қўшилсинми?';
  }

  @override
  String passedPart(Object n) {
    return '$n та ўтди';
  }

  @override
  String get passedLegend => 'Тўқ яшил — кейинги босқичга ўтказилган';

  @override
  String get history => 'Тарих';

  @override
  String get pcsTotal => 'Жами';

  @override
  String get workDays => 'Иш кунлари';

  @override
  String get perDayAvg => 'Кунига ўртача';

  @override
  String get sumTotal => 'Сумма';

  @override
  String get analytics => 'Таҳлил';

  @override
  String lastDays(Object n) {
    return '$n кун';
  }

  @override
  String get topWorkers => 'Энг фаол ишчилар';

  @override
  String get earnedForWork => 'Иш учун';

  @override
  String get excelProduction => 'Excel: ишлаб чиқариш';

  @override
  String get excelSales => 'Excel: сотув';

  @override
  String get excelFabric => 'Excel: мато';

  @override
  String unpricedSalesWarn(Object n) {
    return '$n та сотувда нарх йўқ — тушумга қўшилмади';
  }

  @override
  String get profitHint => 'Тушум − чиқим (мато, қилинган иш ҳақи, бозорлик)';

  @override
  String get debtNow => 'Мижозлар қарзи (ҳозирги ҳолат)';

  @override
  String ledgerSale(Object n) {
    return 'Сотув: $n та';
  }

  @override
  String get salaryPayment => 'Ойлик тўлови';

  @override
  String soldPieces(Object n) {
    return 'Сотилди: $n та';
  }

  @override
  String get stageHint =>
      'Ҳар босқич алоҳида саналади: битта маҳсулот ҳар босқичдан ўтади';

  @override
  String get excelFiles => 'Excel файллар';

  @override
  String get whAuto => 'авто';

  @override
  String get whInOut => 'Кириш ва чиқиш';

  @override
  String get whNoRows => 'Ҳали ёзув йўқ';

  @override
  String get whColDate => 'Сана /\nВақт';

  @override
  String get whColName => 'Номи';

  @override
  String get whColQty => 'Сони';

  @override
  String get whColPrice => 'Нархи';

  @override
  String get whNewFabric => 'Янги мато';

  @override
  String get whFabricName => 'Мато номи';

  @override
  String get whColor => 'Ранги';

  @override
  String get kpiSold => 'Сотилди';

  @override
  String get salaryDue => 'Ойлик берилиши керак';

  @override
  String get attention => 'Диққат';

  @override
  String get productionByBranch => 'Филиаллар бўйича иш';

  @override
  String get branch => 'Филиал';

  @override
  String get tapBranchHint => 'Филиални боссангиз — ҳамма бўлимлари чиқади';

  @override
  String get laborCost => 'Иш ҳақи (қилинган иш)';

  @override
  String get topModels => 'Энг кўп сотилган моделлар';

  @override
  String vsPrevious(Object change) {
    return '$change олдинги даврга нисбатан';
  }

  @override
  String get menuMain => 'Асосий ойна';

  @override
  String get menuSales => 'Сотув тарихи';

  @override
  String get menuFinance => 'Молия';

  @override
  String get menuProduction => 'Ишлаб чиқариш';

  @override
  String get menuSettings => 'Созламалар';

  @override
  String get financeReport => 'Ҳисобот: фойда, тушум, чиқим';

  @override
  String get expensesTitle => 'Харажатлар';

  @override
  String get overall => 'Умумий';

  @override
  String get usdRate => 'Доллар курси';

  @override
  String usdRateValue(Object rate) {
    return '1 \$ = $rate сўм';
  }

  @override
  String usdRateCbu(Object date) {
    return 'Марказий банк курси, $date';
  }

  @override
  String usdRateManual(Object date) {
    return 'Қўлда киритилган, $date';
  }

  @override
  String get usdRateMissing =>
      'Курс олинмади: интернетни текширинг ёки қўлда киритинг';

  @override
  String get usdRateEdit => 'Курсни ўзгартириш';

  @override
  String get profitHintExact => 'Тушум − сотилганлар таннархи − харажатлар';

  @override
  String get cashFlow => 'Пул оқими';

  @override
  String get cashFlowHint => 'Тушум − мато харид − тўланган ойлик − харажатлар';

  @override
  String get costOfSales => 'Сотилганлар таннархи';

  @override
  String get defectsCost => 'Брак мато';

  @override
  String get processTitle => 'Жараён (ҳозир)';

  @override
  String processInWork(Object n) {
    return 'ишда $n';
  }

  @override
  String processDone(Object n) {
    return 'тайёр $n';
  }

  @override
  String get processEmpty => 'Ҳозир ишда ҳеч нарса йўқ';

  @override
  String get cuttingNow => 'Бичиляпти';

  @override
  String uncostedWarn(Object n) {
    return '$n та сотувда таннарх номаълум (мато нархи ёки бичув ёзилмаган)';
  }

  @override
  String get expenseKind => 'Тури';

  @override
  String get expenseKindRent => 'Ижара';

  @override
  String get expenseKindUtilities => 'Свет, газ, сув';

  @override
  String get expenseKindMarket => 'Бозорлик';

  @override
  String get expenseKindOther => 'Бошқа';

  @override
  String get currencySom => 'сўм';

  @override
  String get currencyUsd => '\$';

  @override
  String inUsd(Object usd) {
    return '$usd \$';
  }

  @override
  String get materialPerPiece => 'Мато (1 донага)';

  @override
  String get laborPerPiece => 'Иш ҳақи (1 донага)';

  @override
  String get overheadPerPiece => 'Умумий харажат (1 донага, ўтган ой)';

  @override
  String get costPrice => 'Таннарх (1 дона)';

  @override
  String setCostPrice(Object n) {
    return 'Комплект таннархи ($n қисм)';
  }

  @override
  String get estimated => 'тахминий';

  @override
  String get costNotReady =>
      'Таннарх ҳали ҳисобланмади: мато нархи ва бичув керак';

  @override
  String get modelProfitTitle => 'Моделлар бўйича фойда';

  @override
  String soldPcs(Object n) {
    return 'сотилди $n';
  }

  @override
  String get stockValue => 'Омбордаги тайёр маҳсулот қиймати';

  @override
  String get fabricValue => 'Омбордаги мато қиймати';

  @override
  String get rawMaterials => 'Хомашё (мато)';

  @override
  String get productsTitle => 'Маҳсулотлар';

  @override
  String get whereWhat => 'Нима қаерда';

  @override
  String belowCostWarn(Object cost) {
    return 'Таннархдан арзон: $cost дан кам';
  }

  @override
  String get nastelKg => '1 настел, кг';

  @override
  String get nastelPcs => '1 настелда дона';

  @override
  String get nastelHint => 'Бичув ҳали йўқ бўлса — таннарх шу бўйича тахминан';

  @override
  String get extraService => 'Қўшимча хизмат';

  @override
  String get modelCode => 'Модел коди';

  @override
  String get overheadInfoHint =>
      'Маълумот учун: ўтган ой харажати ÷ қадоқланган дона. Таннархга қўшилмайди — фойдадан алоҳида айирилади.';

  @override
  String costPriceIs(String cost) {
    return 'Таннарх: $cost сўм';
  }

  @override
  String costAndProfit(String cost, String profit) {
    return 'Таннарх: $cost сўм · фойда: $profit сўм';
  }

  @override
  String get kitPriceEdit => 'Комплект нархи';

  @override
  String get defectsQuestion => 'Брак борми?';

  @override
  String get defectsPcs => 'Брак (дона)';

  @override
  String defectsTooMany(int n) {
    return 'Брак $n донадан кам бўлиши керак';
  }

  @override
  String get extraServicePrice => 'Хизмат нархи';

  @override
  String get nastelFabric => 'Настел матоси';

  @override
  String get nastelSection => 'Настел (таннарх учун)';

  @override
  String get notSelected => 'Танланмаган';

  @override
  String get stageBusyCaption => 'Жараёнда';

  @override
  String acceptedTodayCaption(int n) {
    return 'бугун қабул: $n';
  }

  @override
  String get acceptedTodayLabel => 'бугун қабул';

  @override
  String inWorkCount(int n) {
    return 'Ишда: $n';
  }

  @override
  String openDefectsCount(int n) {
    return 'Тузатилмаган брак: $n та';
  }

  @override
  String unsentEntries(int n) {
    return 'Юборилмаган ёзувлар: $n';
  }

  @override
  String get soldTodayCaption => 'бугун сотилди';

  @override
  String get stockNotUpdated => 'Қолдиқ янгиланмади';

  @override
  String get stockWillRefresh => 'Интернет келганда ўзи янгиланади';

  @override
  String get unsentInaccurate => 'Юборилмаган ёзувлар бор, сон аниқ эмас';

  @override
  String get branchTodayTotalCaption => 'бугун, барча бўлимлар жами';

  @override
  String get branchTableHint =>
      'Рақам — танланган даврда шу босқичда қабул қилинган комплект сони.';

  @override
  String get modelInfo => 'Модел маълумоти';

  @override
  String get noPricesYet => 'Нархлар ҳали белгиланмаган';

  @override
  String get defectsTitle => 'Браклар';

  @override
  String get defectsOpenTab => 'Тузатилмаган';

  @override
  String get defectsFixedTab => 'Тузатилган';

  @override
  String get defectsNone => 'Брак йўқ';

  @override
  String get defectsFixedNone => 'Тузатилган брак ҳали йўқ';

  @override
  String get markDefect => 'Брак деб белгилаш';

  @override
  String get markDefectAsk => 'Нечта дона брак?';

  @override
  String get markFixed => 'Тузатилди';

  @override
  String get markFixedAsk => 'Нечта дона тузатилди?';

  @override
  String get defectMarkedToast => 'Брак белгиланди';

  @override
  String get defectFixedToast => 'Тузатилди: дона яроқли бўлди';

  @override
  String get fixedNoPayNote => 'Тузатилган донага иш ҳақи ёзилмайди';

  @override
  String defectOpenCount(int n) {
    return 'Тузатилмаган брак: $n дона';
  }

  @override
  String defectFixedCount(int n) {
    return 'Тузатилган: $n дона';
  }

  @override
  String defectMax(int n) {
    return 'Энг кўпи $n дона';
  }

  @override
  String payConfirmAsk(String name, String sum) {
    return '«$name»: $sum тўлансинми?';
  }

  @override
  String get previousPeriod => 'Олдинги давр';

  @override
  String get nextPeriod => 'Кейинги давр';

  @override
  String get noOrders => 'Ҳозирча заказ йўқ';

  @override
  String get orderCancelAction => 'Бекор қилиш';

  @override
  String get outboxEmpty => 'Ҳаммаси серверга юборилган';

  @override
  String outboxRejectedHint(int n) {
    return '$n та ёзувни сервер қабул қилмади';
  }

  @override
  String get outboxOnlineHint => 'Интернет бор — «Қайта уриниш»ни босинг';

  @override
  String get branchesTitle => 'Филиаллар';

  @override
  String get moneyTitle => 'Пул';

  @override
  String get salesAndStock => 'Сотув ва омбор';

  @override
  String get duesTitle => 'Ойлик, қарз, заказлар';

  @override
  String get stageCutDone => 'Бичилди';

  @override
  String get stageSewnDone => 'Тикилди';

  @override
  String get stagePackedDone => 'Қадоқланди';

  @override
  String get fabricWarehouse => 'Мато омбори';

  @override
  String get overdueOrdersLabel => 'Кечиккан заказлар';

  @override
  String get customerDebts => 'Мижозлар қарзи';

  @override
  String dataMissing(Object parts) {
    return 'Юкланмади: $parts';
  }

  @override
  String get partSalesReport => 'сотув ҳисоботи';

  @override
  String get partFabricReport => 'мато ҳисоботи';

  @override
  String get partFabricMoves => 'мато кирими';

  @override
  String get partSalaryPayments => 'ойлик тўловлари';

  @override
  String get partDebts => 'қарзлар';

  @override
  String get partPurchases => 'бозорлик';

  @override
  String get staffAndSalary => 'Ходимлар ва ойлик';

  @override
  String get productionStagesHint =>
      'Ҳар босқич алоҳида: шу даврда қабул қилинган комплект сони.';

  @override
  String get stageAverlok => 'Аверлок';

  @override
  String get stageTikuvChok => 'Тикув (чок)';

  @override
  String get stageRaspa => 'Распа';

  @override
  String get stageChistka => 'Чистка';

  @override
  String get stagePiston => 'Пистон';

  @override
  String get stageDazmol => 'Дазмол';

  @override
  String get komplektParts => 'Комплект таркиби';

  @override
  String get stagePricesTitle => 'Босқич нархлари (1 комплект)';

  @override
  String stageEffective(String v) {
    return 'Ишчига: $v';
  }

  @override
  String get addDtf => '+ DTF қўшиш';

  @override
  String get dtfPlace => 'Жойи';

  @override
  String get dtfPlaceHint => 'Кўкрак, Орқа';

  @override
  String get dtfPrice => 'DTF нархи';

  @override
  String get deleteDtfQuestion => 'DTF қатори ўчирилсинми?';

  @override
  String get wagePerSet => 'Иш ҳақи (комплект)';

  @override
  String get dtfTotal => 'DTF жами';

  @override
  String get materialPerSet => 'Мато (комплект)';

  @override
  String get costPriceSet => 'Таннарх (комплект)';

  @override
  String get tarkibRequired =>
      'Нарх учун комплект таркибини танланг (масалан, Кофта + Шим)';

  @override
  String get modelPrices => 'Нархлар';

  @override
  String get tarkibFirstHint =>
      'Аввал модел маълумотида комплект таркибини танланг';

  @override
  String get openModelInfo => 'Модел маълумоти';

  @override
  String get discardChangesQuestion => 'Сақланмаган ўзгаришлар ўчсинми?';

  @override
  String get discardChanges => 'Чиқиш';
}
