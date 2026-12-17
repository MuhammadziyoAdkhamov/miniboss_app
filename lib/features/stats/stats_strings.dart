/// Statistika va faoliyat lentasi matnlari (o'zbek lotin).
abstract final class StatsStrings {
  static const today = 'Bugun';
  static const week = 'Hafta';
  static const month = 'Oy';
  static const range = 'Sana';

  static const tabOverview = 'Umumiy';
  static const tabProfit = 'Foyda';
  static const tabProduction = 'Ishlab chiqarish';
  static const tabWorkers = 'Faol hodimlar';
  static const tabStock = 'Ombor';
  static const tabSales = 'Sotuv';
  static const tabFinance = 'Moliya';

  static const costs = 'Tannarx';
  static const empty = "Ma'lumot yo'q";
  static const allFilials = 'Barcha filiallar';
  static const filial = 'Filial';
  static const simpleProfitCaption = 'shu davrda kirgan − chiqqan pul';
  static const netProfit = 'Sof foyda';
  static const netProfitHint = 'sotilgan narx − tannarx';
  static const soldCost = 'Tannarx';
  static const marginShort = 'Marja';
  static const markupShort = 'Ustama';
  static const marginLong = 'Marja (foyda ÷ tushum)';
  static const markupLong = 'Ustama (foyda ÷ tannarx)';
  static const profitHow = 'Sof foyda qanday chiqdi';
  static const drillMatches = 'yuqoridagi son bilan teng';
  static const drillDiff = 'Farq';
  static const drillParent = 'yuqoridagi son';
  static const noClient = 'Mijozsiz';
  static const salesWord = 'ta sotuv';
  static const entries = 'ta yozuv';
  static const filials = 'ta filial';
  static const advance = 'avans';
  static const cut = 'Bichildi';
  static const brak = 'Brak';
  static const wagesNote =
      'Shu davrda yozilgan ishlar haqi (dona × stavka). Avans va berilgan '
      "oylik bu songa ta'sir qilmaydi.";
  static const daily = 'Ishlab chiqarish va sotuv';
  static const dailyProduced = 'Omborga tushdi';
  static const dailySold = 'Sotildi';

  // "Umumiy" tab (TZ 2-versiya, 6-band).
  static const kpiProduced = 'Ishlab chiqarildi';
  static const kpiSold = 'Sotildi';
  static const kpiInProcess = 'Jarayonda';
  static const kpiInStock = 'Omborda';
  static const kpiRaw = 'Xomashyo xaridi';
  static const kpiExpenses = 'Xarajatlar';
  static const kpiWages = 'Ish haqi';
  static const kpiProfit = 'Kirim − chiqim';
  static const now = 'Hozir';
  static const pcs = 'dona';
  static const sum = "so'm";
  static const updatedAt = 'Yangilangan';
  static const loading = 'Yuklanmoqda';
  static const loadFailed = "Yuklab bo'lmadi";
  static const retry = 'Qayta urinish';
  static const vsPrevious = 'oldingi davrga nisbatan';
  static const stageMap = 'Jarayon xaritasi';
  static const stageMapHint =
      "Olinmagan + jarayonda (dona). Bosqichni bosing — ishlar ro'yxati ochiladi";
  static const noStages = "Bosqichlarda ish yo'q";
  static const costStructure = 'Pul qayerga ketdi';
  static const topModels = 'Top modellar';
  static const model = 'Model';
  static const producedShort = 'Tayyor';
  static const soldShort = 'Sotilgan';
  static const details = 'Tafsilot';
  static const total = 'Jami';
  static const totalCosts = 'Jami xarajatlar';
  static const shareOfCosts = 'Xarajatlardagi ulushi';
  static const currentPeriod = 'Tanlangan davr';
  static const previousPeriod = 'Oldingi davr';
  static const revenue = 'Tushum';
  static const waiting = 'Olinmagan';

  // Faoliyat lentasi.
  static const activityEmpty = "Hozircha faoliyat yo'q";
  static const anyDate = 'Istalgan sana';
  static const clear = 'Tozalash';
  static const changes = "O'zgarishlar";
  static const noChanges = "O'zgargan maydon yo'q";
  static const before = 'Oldin';
  static const after = 'Keyin';

  /// Ma'lum kalitlar uchun nomlar.
  static const labels = <String, String>{
    'produced_qty': 'Ishlab chiqarildi',
    'sold_qty': 'Sotildi (dona)',
    'revenue_uzs': 'Tushum',
    'raw_purchase_uzs': 'Xomashyo xaridi',
    'expenses_uzs': 'Xarajatlar',
    'wages_uzs': 'Ish haqi',
    'simple_profit_uzs': 'Kirim − chiqim',
    'net_profit_uzs': 'Sof foyda',
    'profit_uzs': 'Foyda',
    'cost_uzs': 'Tannarx',
    'unit_cost_uzs': 'Bir dona tannarxi',
    'total_cost_uzs': 'Jami tannarx',
    'advances_uzs': 'Avans',
    'paid_uzs': "To'langan",
    'debt_uzs': 'Qarz',
    'balance_uzs': 'Qoldiq',
    'income_uzs': 'Kirim',
    'outcome_uzs': 'Chiqim',
    'price_uzs': 'Narx',
    'avg_price_uzs': "O'rtacha narx",
    'amount_uzs': 'Summa',
    'total_uzs': 'Jami',
    'qty': 'Dona',
    'total_qty': 'Jami (dona)',
    'quantity': 'Miqdor',
    'count': 'Soni',
    // Server qaytaradigan, ilgari inglizcha chiqib qolgan kalitlar.
    'available_qty': 'Mavjud (dona)',
    'cost_of_goods_uzs': 'Sotilgan tovar tannarxi',
    'cut': 'Bichildi',
    'cut_qty': 'Bichildi (dona)',
    'produced': 'Ishlab chiqarildi',
    'finished': 'Tayyor',
    'finished_qty': 'Tayyor (dona)',
    'finished_value_uzs': 'Tayyor mahsulot qiymati',
    'earned_uzs': 'Ishlagan',
    'margin_percent': 'Marja %',
    'markup_percent': 'Ustama %',
    'rank': "O'rin",
    'material_unit_uzs': 'Mato (1 dona)',
    'wages_unit_uzs': 'Ish haqi (1 dona)',
    'production_unit_uzs': 'Ishlab chiqarish (1 dona)',
    'overhead_unit_uzs': "Qo'shimcha xarajat (1 dona)",
    'raw_kg': 'Xomashyo (kg)',
    'remaining_kg': 'Qoldiq (kg)',
    'remaining_uzs': 'Qoldiq qiymati',
    'value_uzs': 'Qiymati',
    'avg_cost_uzs': "O'rtacha tannarx",
    'raw_materials': 'Xomashyo',
    'open_batches': 'Ochiq bichuvlar',
    'idle_active_workers': 'Ishsiz hodimlar',
    'done_all_stages': 'Hamma bosqich tugagan',
    'waiting_by_stage': "Bo'limlarda kutilayotgan",
    'expenses_by_name': "Xarajatlar (nomi bo'yicha)",
    'by_client': "Mijozlar bo'yicha",
    'by_filial': "Filiallar bo'yicha",
    'by_filial_month': "Filial va oy bo'yicha",
    'by_position': "Lavozim bo'yicha",
    'ranking': 'Reyting',
    'position': 'Lavozim',
    'status': 'Holati',
    'is_active': 'Faol',
    'lots': 'Ishlar',
    'sales': 'Sotuvlar',
    'waiting': 'Olinmagan',
    'in_progress': 'Jarayonda',
    'accepted': 'Qabul qilindi',
    'brak': 'Brak',
    'brak_qty': 'Brak (dona)',
    'done': 'Bajarildi',
    'done_qty': 'Bajarildi (dona)',
    'in_stock': 'Omborda',
    'stock_qty': 'Qoldiq (dona)',
    'kg': 'Kg',
    'weight_kg': "Og'irlik",
    'stock_kg': 'Qoldiq (kg)',
    'date': 'Sana',
    'day': 'Kun',
    'month': 'Oy',
    'stage': 'Bosqich',
    'model': 'Model',
    'model_name': 'Model',
    'model_id': 'Model',
    'batch': 'Ish',
    'batch_code': 'Ish',
    'batch_id': 'Ish',
    'code': 'Ish',
    'worker': 'Hodim',
    'worker_name': 'Hodim',
    'full_name': 'Ism',
    'name': 'Nomi',
    'filial': 'Filial',
    'filial_id': 'Filial',
    'filial_name': 'Filial',
    'category': 'Turi',
    'material': 'Xomashyo',
    'color': 'Rang',
    'size': "O'lcham",
    'buyer': 'Xaridor',
    'client': 'Mijoz',
    'workers': 'Hodimlar',
    'active_workers': 'Faol hodimlar',
    'stages': 'Bosqichlar',
    'by_stage': 'Bosqichlar bo\'yicha',
    'by_day': 'Kunlar bo\'yicha',
    'by_model': 'Modellar bo\'yicha',
    'by_worker': 'Hodimlar bo\'yicha',
    'items': "Ro'yxat",
    'rows': "Ro'yxat",
    'totals': 'Jami',
    'summary': 'Umumiy',
    'from': 'Dan',
    'to': 'Gacha',
    // Bosqich kodlari.
    'bichuv': 'Bichuv',
    'overlok': 'Overlok',
    'tikuv': 'Tikuv',
    'raspa': 'Raspa',
    'chistka': 'Chistka',
    'dtf': 'DTF',
    'piston': 'Piston',
    'dazmol': 'Dazmol',
    'upakovka': 'Upakovka',
  };
}
