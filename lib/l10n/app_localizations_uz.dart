// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppL10nUz extends AppL10n {
  AppL10nUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Tikuv sexi';

  @override
  String get commonSave => 'Saqlash';

  @override
  String get commonCancel => 'Bekor qilish';

  @override
  String get commonDelete => 'O\'chirish';

  @override
  String get commonEdit => 'Tahrirlash';

  @override
  String get commonRetry => 'Qayta urinish';

  @override
  String get commonAdd => 'Qo\'shish';

  @override
  String get commonSearch => 'Qidiruv';

  @override
  String get commonSaved => 'Saqlandi';

  @override
  String get commonYes => 'Ha';

  @override
  String get commonNo => 'Yo\'q';

  @override
  String get commonBack => 'Orqaga';

  @override
  String get commonRequired => 'Majburiy maydon';

  @override
  String get commonLoading => 'Yuklanmoqda…';

  @override
  String get commonEmpty => 'Hali hech narsa yo\'q';

  @override
  String get commonAll => 'Hammasi';

  @override
  String get commonMore => 'Yana';

  @override
  String get confirmDeleteTitle => 'O\'chirilsinmi?';

  @override
  String confirmDeleteBody(String what) {
    return '$what o\'chiriladi. Bu amalni qaytarib bo\'lmaydi.';
  }

  @override
  String get errorForbidden => 'Bu amalga ruxsatingiz yo\'q';

  @override
  String get errorServer => 'Serverda xato, keyinroq urinib ko\'ring';

  @override
  String get errorNetwork => 'Internet yo\'q';

  @override
  String get errorUnknown => 'Kutilmagan xato';

  @override
  String get errorNotFound => 'Topilmadi';

  @override
  String get offlineBanner => 'Internet yo\'q';

  @override
  String get readOnlyBanner => 'Faqat ko\'rish';

  @override
  String moneySum(String amount) {
    return '$amount so\'m';
  }

  @override
  String kgValue(String value) {
    return '$value kg';
  }

  @override
  String get loginTitle => 'Kirish';

  @override
  String get loginPhone => 'Telefon raqami';

  @override
  String get loginPhoneHint => '90 000 00 00';

  @override
  String get loginPassword => 'Parol';

  @override
  String get loginShowPassword => 'Parolni ko\'rsatish';

  @override
  String get loginHidePassword => 'Parolni yashirish';

  @override
  String get loginButton => 'Kirish';

  @override
  String get loginWrong => 'Login yoki parol noto\'g\'ri';

  @override
  String get loginBlocked => '15 daqiqadan keyin urinib ko\'ring';

  @override
  String get splashError => 'Serverga ulanib bo\'lmadi';

  @override
  String get roleBoss => 'Boshliq';

  @override
  String get roleHeadManager => 'Bosh manager';

  @override
  String get roleAssistantManager => 'Yordamchi manager';

  @override
  String get roleStorekeeper => 'Omborchi';

  @override
  String get roleSeller => 'Sotuvchi';

  @override
  String get filialAll => 'Hammasi';

  @override
  String get filialNone => 'Filialsiz';

  @override
  String get filialLabel => 'Filial';

  @override
  String get sectionHome => 'Bosh ekran';

  @override
  String get sectionStats => 'Statistika';

  @override
  String get sectionProduction => 'Ishlab chiqarish';

  @override
  String get sectionWarehouse => 'Ombor';

  @override
  String get sectionRawMaterials => 'Xomashyo';

  @override
  String get sectionExpenses => 'Xarajatlar';

  @override
  String get sectionStock => 'Tayyor mahsulot';

  @override
  String get sectionWorkers => 'Hodimlar';

  @override
  String get sectionModels => 'Modellar';

  @override
  String get sectionPayroll => 'Oylik';

  @override
  String get sectionSales => 'Sotuv';

  @override
  String get sectionSellerStock => 'Zaxiram';

  @override
  String get sectionClients => 'Mijozlar';

  @override
  String get sectionUsers => 'Foydalanuvchilar';

  @override
  String get sectionActivity => 'Faoliyat lentasi';

  @override
  String get sectionProfile => 'Profil';

  @override
  String get placeholderSoon => 'Bu bo\'lim keyingi bosqichda qo\'shiladi';

  @override
  String get homeOpenBatches => 'Ochiq ishlar';

  @override
  String get homeTodayDone => 'Bugun bajarilgan ish';

  @override
  String homeWaitingAt(String stage) {
    return '${stage}da kutayotgan';
  }

  @override
  String get homeWaiting => 'kutmoqda';

  @override
  String get homeBatchesWaiting => 'ta ish bichilmagan';

  @override
  String homeToday(String n) {
    return 'bugun: $n';
  }

  @override
  String get homeRawLeft => 'Xomashyo qoldig\'i';

  @override
  String get homeStockLeft => 'Tayyor mahsulot qoldig\'i';

  @override
  String get homeSellerStock => 'Zaxira';

  @override
  String get homeTodaySales => 'Bugungi sotuv';

  @override
  String qtyPcs(String n) {
    return '$n dona';
  }

  @override
  String homeGreeting(String name) {
    return 'Salom, $name';
  }

  @override
  String get profileChangePassword => 'Parolni o\'zgartirish';

  @override
  String get profileLogout => 'Chiqish';

  @override
  String get profileLogoutConfirm => 'Ilovadan chiqilsinmi?';

  @override
  String get profileOldPassword => 'Eski parol';

  @override
  String get profileNewPassword => 'Yangi parol';

  @override
  String get profilePasswordChanged => 'Parol o\'zgartirildi';

  @override
  String get passwordMin => 'Kamida 4 belgi';

  @override
  String get usersEmpty => 'Hali foydalanuvchi yo\'q';

  @override
  String get usersNew => 'Yangi foydalanuvchi';

  @override
  String get usersEditTitle => 'Foydalanuvchi';

  @override
  String get usersFullName => 'F.I.Sh.';

  @override
  String get usersPhone => 'Telefon';

  @override
  String get usersPhoneHelper => 'Shu raqam bilan ilovaga kiriladi';

  @override
  String get usersPassword => 'Parol';

  @override
  String get usersRole => 'Rol';

  @override
  String usersFilialAuto(String name) {
    return 'Avtomatik: $name';
  }

  @override
  String get usersActive => 'Faol';

  @override
  String get usersBlocked => 'Bloklangan';

  @override
  String get usersBlock => 'Bloklash';

  @override
  String get usersUnblock => 'Blokdan chiqarish';

  @override
  String usersBlockConfirm(String name) {
    return '$name bloklansinmi? U ilovaga kira olmaydi.';
  }

  @override
  String get usersResetPassword => 'Parolni tiklash';

  @override
  String get usersResetPasswordDone => 'Yangi parol o\'rnatildi';

  @override
  String get usersFilterActive => 'Faol';

  @override
  String get usersFilterBlocked => 'Bloklangan';

  @override
  String get batchAddLot => '+ Yana mato';

  @override
  String get batchChangeModel => 'Modelni o\'zgartirish';

  @override
  String get batchCut => 'Bichilgan';

  @override
  String get batchDone => 'Yakunlangan';

  @override
  String get batchEditNote => 'Izohni o\'zgartirish';

  @override
  String get batchEmptyDone => 'Yakunlangan ish yo\'q';

  @override
  String get batchEmptyOpen => 'Hozir ochiq bichuv yo\'q';

  @override
  String get batchHistory => 'Yozuvlar tarixi';

  @override
  String get batchHistoryEmpty => 'Hali yozuv yo\'q';

  @override
  String get batchKg => 'Hajmi (kg)';

  @override
  String batchKgLeft(String kg) {
    return 'Qoldiq: $kg';
  }

  @override
  String batchLeft(String kg) {
    return 'qoldiq $kg';
  }

  @override
  String get batchLot => 'Mato';

  @override
  String batchLotN(int n) {
    return 'Mato $n';
  }

  @override
  String get batchNew => 'Yangi bichuv';

  @override
  String get batchNoModel => 'Model tanlanmagan';

  @override
  String get batchNoRaw =>
      'Qoldig\'i bor mato yo\'q. Avval xomashyo qo\'shing.';

  @override
  String get batchOpen => 'Ochiq';

  @override
  String get batchSearch => 'Model bo\'yicha qidiruv';

  @override
  String get batchStatusCutting => 'Bichuvda';

  @override
  String get batchStatusDone => 'Yakunlangan';

  @override
  String get batchStatusProgress => 'Jarayonda';

  @override
  String batchWhat(String name) {
    return '$name ishi';
  }

  @override
  String get batchNewCut => 'Yangi bichuv';

  @override
  String get commonColor => 'Rangi';

  @override
  String get commonDate => 'Sana';

  @override
  String get commonName => 'Nomi';

  @override
  String get commonNote => 'Izoh';

  @override
  String get costAvailable => 'Omborda';

  @override
  String get costMaterialUnit => '1 dona mato';

  @override
  String get costOverhead => 'Qo\'shimcha xarajat';

  @override
  String get costOverheadHint => 'Qo\'shimcha xarajat, 1 dona uchun (so\'m)';

  @override
  String get costOverheadUnit => 'Qo\'shimcha xarajat (1 dona)';

  @override
  String get costProduced => 'Ishlab chiqarilgan';

  @override
  String get costSold => 'Sotilgan';

  @override
  String get costTitle => 'Tannarx';

  @override
  String get costUnit => '1 dona tannarxi';

  @override
  String get costWagesUnit => 'Bo\'limlar haqi (1 dona)';

  @override
  String defectWhat(int n) {
    return 'Brak: $n dona';
  }

  @override
  String get modelActive => 'Faol';

  @override
  String get modelAddPart => '+ Qism (nomini yozib Enter)';

  @override
  String get modelCamera => 'Kamera';

  @override
  String get modelDeactivated => 'Model ishlatilgan, nofaol qilindi';

  @override
  String get modelDtf => 'DTF narxi (ixtiyoriy)';

  @override
  String get modelEdit => 'Model';

  @override
  String get modelEmpty => 'Hali model yo\'q';

  @override
  String get modelExtra => 'Qo\'shimcha xizmat';

  @override
  String get modelExtraAll => 'Hammasiga bir xil';

  @override
  String get modelGallery => 'Galereya';

  @override
  String get modelInactive => 'Nofaol';

  @override
  String get modelLabel => 'Model';

  @override
  String get modelNew => 'Yangi model';

  @override
  String get modelParts => 'Qismlar';

  @override
  String get modelPrice => 'Narx (so\'m)';

  @override
  String get modelStages => 'Bosqichlar narxi';

  @override
  String get modelUnitTotal => 'Bir dona uchun jami ish haqi';

  @override
  String modelUnitWage(String sum) {
    return '1 dona: $sum';
  }

  @override
  String modelWhat(String name) {
    return '$name modeli';
  }

  @override
  String get qtyLabel => 'Dona';

  @override
  String get rawEdit => 'Xomashyo';

  @override
  String get rawEmpty => 'Hali xomashyo yo\'q';

  @override
  String get rawInStock => 'Qoldig\'i bor';

  @override
  String get rawKg => 'Hajmi (kg)';

  @override
  String get rawNew => 'Yangi xomashyo';

  @override
  String get rawPrice => '1 kg narxi';

  @override
  String rawRate(String rate) {
    return 'kurs $rate';
  }

  @override
  String get rawRateError => 'Kursni olib bo\'lmadi';

  @override
  String rawWhat(String name, String kg) {
    return '$name, $kg';
  }

  @override
  String get stageAddWorker => '+ Yana hodim';

  @override
  String get stageBrak => 'Brak';

  @override
  String get stageBrakButton => 'Brak';

  @override
  String get stageDone => 'Bajarildi';

  @override
  String get stageDoneButton => 'Bajarildi';

  @override
  String stageMax(String n) {
    return 'Ko\'pi bilan $n';
  }

  @override
  String stageNoWorkers(String position) {
    return 'Faol $position yo\'q. Avval Hodimlarga qo\'shing.';
  }

  @override
  String get stageSkipped => 'o\'tkazib yuboriladi';

  @override
  String stageToStock(String n) {
    return 'Omborga tushdi: $n dona';
  }

  @override
  String get stageWaiting => 'Kutmoqda';

  @override
  String workWhat(String name, int n) {
    return '$name: $n dona';
  }

  @override
  String get workerActive => 'Faol';

  @override
  String get workerEdit => 'Hodim';

  @override
  String get workerEmpty => 'Hali hodim yo\'q';

  @override
  String get workerFire => 'Ishdan bo\'shatish';

  @override
  String workerFireConfirm(String name) {
    return '$name ishdan bo\'shatilsinmi? Eski hisoblari saqlanadi.';
  }

  @override
  String get workerFired => 'Bo\'shagan';

  @override
  String workerFiredAt(String date) {
    return 'bo\'shagan: $date';
  }

  @override
  String get workerHired => 'Ishga kirgan sana';

  @override
  String get workerLabel => 'Hodim';

  @override
  String get workerNew => 'Yangi hodim';

  @override
  String get workerPosition => 'Lavozim';

  @override
  String get workerRestore => 'Ishga qaytarish';
}
