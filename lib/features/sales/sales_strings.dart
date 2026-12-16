import '../../core/format/money.dart';

/// Sotuv, ombor va mijozlar bo'limlari matnlari (o'zbek lotin).
class SalesStrings {
  const SalesStrings._();

  static const noClient = 'Mijozsiz';

  // Sotuvlar tarixi
  static const sell = 'Sotish';
  static const salesEmpty = "Hali sotuv yo'q";
  static const saleCancel = 'Bekor qilish';
  static const saleCancelTitle = 'Sotuvni bekor qilish';
  static const saleCancelled = 'Bekor qilingan';
  static const saleCancelDone = 'Sotuv bekor qilindi, mahsulot zaxiraga qaytdi';
  static String saleCancelBody(String client, String total) =>
      '$client — $total. Mahsulot zaxiraga qaytadi. Davom etasizmi?';
  static const saleDetail = 'Sotuv';
  static const statusAll = 'Hammasi';
  static const statusActive = 'Faol';
  static const cost = 'Tannarx';
  static const profit = 'Foyda';
  static const loss = 'Zarar';
  static const total = 'Jami';
  static const items = 'Mahsulotlar';
  static const client = 'Mijoz';
  static const filial = 'Filial';
  static const rate = 'Kurs';

  // Yangi sotuv
  static const newSale = 'Yangi sotuv';
  static const step1 = '1/3 · Mijoz';
  static const step2 = '2/3 · Mahsulotlar';
  static const step3 = '3/3 · Tasdiqlash';
  static const next = 'Keyingi';
  static const newClient = '+ Yangi mijoz';
  static const pickClient = 'Mijozni tanlang';
  static const model = 'Model';
  static const qty = 'Soni';
  static const price = 'Narx';
  static const currency = 'Valyuta';
  static const filialAuto = 'Avtomatik';
  static const addRow = "+ Yana model qo'shish";
  static String available(int n) => 'Zaxirada: ${pcs(n)}';
  static String overStock(int n) => 'Zaxiradan oshdi (bor: ${pcs(n)})';
  static const noPriceCannotSell =
      "Narx qo'yilmagan — avval \"Zaxiram\"da narx qo'ying";
  static const noStock = "Zaxirada sotiladigan mahsulot yo'q";
  static const rateLoading = 'Kurs yuklanmoqda...';
  static String rateLine(String rate, String date) =>
      "1 \$ = $rate so'm ($date)";
  static const rateError = 'Dollar kursini olib bo\'lmadi';
  static const saleSaved = 'Sotuv saqlandi';

  // Zaxiram
  static const noPrice = "Narx qo'yilmagan";
  static const setPrice = "Narx qo'yish";
  static const priceSaved = 'Narx saqlandi';
  static const stockEmpty = "Zaxira bo'sh";

  // Mijozlar
  static const clientsEmpty = "Hali mijoz yo'q";
  static const clientNew = 'Yangi mijoz';
  static const clientEdit = 'Mijozni tahrirlash';
  static const clientName = 'Ism';
  static const phone = 'Telefon';
  static const note = 'Izoh';
  static const clientSalesEmpty = "Bu mijozga hali sotuv yo'q";

  // Tayyor mahsulot ombori
  static const finishedEmpty = "Omborda tayyor mahsulot yo'q";
  static const movesEmpty = "Harakatlar yo'q";
  static const reasonProduction = 'Upakovkadan kirim';
  static const reasonSale = 'Sotuv';
  static const reasonSaleCancel = 'Sotuv bekor qilindi';

  static String reason(String r) => switch (r) {
    'production' => reasonProduction,
    'sale' => reasonSale,
    'sale_cancel' => reasonSaleCancel,
    _ => r,
  };

  static String pcs(int n) => '${groupDigits(n)} dona';
}
