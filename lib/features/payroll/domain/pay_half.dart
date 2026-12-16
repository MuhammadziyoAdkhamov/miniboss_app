import '../../../core/format/date.dart';
import 'payroll.dart';

/// Oylik har 15 kunda beriladi: 1–15 va 16–oy oxiri. `full` — butun oy.
enum PayHalf {
  first,
  second,
  full;

  /// Bugun [month] ichida bo'lsa — shu kun turgan davr, aks holda butun oy.
  static PayHalf forMonth(DateTime month) {
    final now = today();
    if (month.year != now.year || month.month != now.month) return full;
    return now.day <= 15 ? first : second;
  }

  /// "1–15", "16–31", "Butun oy".
  String label(DateTime month) => switch (this) {
    first => '1–15',
    second => '16–${DateTime(month.year, month.month + 1, 0).day}',
    full => 'Butun oy',
  };

  /// "1–15-dekabr", "16–31-dekabr", "Dekabr 2026".
  String title(DateTime month) => this == full
      ? monthYear(month)
      : '${label(month)}-${monthName(month.month)}';
}

/// Oyning 1–15 kunlari yig'indisi (bitta hodim).
class FirstHalf {
  int qty = 0;
  int earned = 0;
  int advances = 0;
  int paid = 0;
}

/// Sana 1–15 kunlarga kiradimi.
bool inFirstHalf(String date) => (parseApiDate(date)?.day ?? 31) <= 15;

/// [p] — [month] (`YYYY-MM`) uchun 15-sanagacha berilgan oylikmi. Keyingi
/// oyda berilgani 16–oy oxiriga kiradi.
bool paidInFirstHalf(String period, String date, String month) =>
    period == month && date.compareTo('$month-15') <= 0;

/// Hodimning tanlangan davrdagi hisobi.
class PayView {
  const PayView(this.row, {this.laterPaid = 0});

  final PayrollRow row;

  /// 1–15 uchun: shu davr qoldig'idan 16-sanadan keyin berilgani.
  final int laterPaid;

  /// Hozir qolgan summa (manfiy — hodim qarzi).
  int get left => row.closingUzs - laterPaid;
}

/// Oy hisobini davrga ajratadi. 16–oy oxiri = server bergan oy jami − 1–15,
/// shuning uchun ikki davr yig'indisi doim oy jamiga teng.
PayView payView(PayrollRow m, FirstHalf? f, PayHalf half) {
  if (half == PayHalf.full) return PayView(m);
  final a = f ?? FirstHalf();
  final closing15 = m.openingUzs + a.earned - a.advances - a.paid;
  if (half == PayHalf.second) {
    return PayView(
      m.copyWith(
        openingUzs: closing15,
        qty: m.qty - a.qty,
        earnedUzs: m.earnedUzs - a.earned,
        advancesUzs: m.advancesUzs - a.advances,
        paidUzs: m.paidUzs - a.paid,
      ),
    );
  }
  // 16-sanadan keyin berilgan oylik avval 1–15 qoldig'ini yopadi.
  final later = closing15 <= 0
      ? 0
      : (m.paidUzs - a.paid).clamp(0, closing15).toInt();
  return PayView(
    m.copyWith(
      qty: a.qty,
      earnedUzs: a.earned,
      advancesUzs: a.advances,
      paidUzs: a.paid,
      closingUzs: closing15,
    ),
    laterPaid: later,
  );
}

/// Hodim tafsilotidagi yozuvlardan 1–15 qismi.
FirstHalf firstHalfOf(WorkerPayroll w) {
  final f = FirstHalf();
  for (final x in w.works) {
    if (!inFirstHalf(x.date)) continue;
    f.qty += x.qty;
    f.earned += x.amountUzs;
  }
  for (final x in w.advances) {
    if (inFirstHalf(x.date)) f.advances += x.amountUzs;
  }
  for (final x in w.payments) {
    if (paidInFirstHalf(x.period, x.date, w.month)) f.paid += x.amountUzs;
  }
  return f;
}

/// "Oylik berish"da taklif qilinadigan summa: davr qoldig'i, lekin oy
/// qoldig'idan oshmaydi (keyin olingan avans hisobga olinsin).
int payable(PayrollRow m, FirstHalf? f, PayHalf half) {
  final left = payView(m, f, half).left;
  return left < m.closingUzs ? left : m.closingUzs;
}
