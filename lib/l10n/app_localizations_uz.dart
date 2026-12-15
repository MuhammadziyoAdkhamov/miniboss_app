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
  String get homeOpenBatches => 'Ochiq partiyalar';

  @override
  String get homeTodayDone => 'Bugun bajarilgan ish';

  @override
  String homeWaitingAt(String stage) {
    return '${stage}da kutayotgan';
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
}
