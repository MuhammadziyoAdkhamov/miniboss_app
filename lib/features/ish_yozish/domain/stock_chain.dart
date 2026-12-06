import 'work_models.dart';

/// Mol o'tadigan bosqichlar, tartib bilan. Averlok, raspad, chok kabi
/// yordamchi ishlar zanjirga kirmaydi (ular faqat oylik uchun).
enum ChainStep { cutting, sewing, smallStore, cleaning, ironing, packaging }

final _patterns = <ChainStep, RegExp>{
  ChainStep.cutting: RegExp(r'бичув|bichuv', caseSensitive: false),
  ChainStep.sewing: RegExp(r'тикув|tikuv', caseSensitive: false),
  ChainStep.smallStore: RegExp(
    r'кичик\s*омбор|kichik\s*ombor',
    caseSensitive: false,
  ),
  ChainStep.cleaning: RegExp(r'чистка|chistka', caseSensitive: false),
  ChainStep.ironing: RegExp(r'дазмол|dazmol', caseSensitive: false),
  ChainStep.packaging: RegExp(
    r'упаков|upakov|қадоқ|qadoq',
    caseSensitive: false,
  ),
};

/// Bo'lim zanjirning qaysi bosqichi (nomidan; yakuniy bosqich — upakovka).
ChainStep? chainStepOf(Department d) {
  if (d.isFinal) return ChainStep.packaging;
  final name = d.name.split(' · ').first;
  for (final MapEntry(:key, :value) in _patterns.entries) {
    if (value.hasMatch(name)) return key;
  }
  return null;
}

/// Bosqichda turgan mol: [balance] — shu bosqich qilgan, keyingisi hali
/// olmagan; [today] — bugun qilingani.
class StepBalance {
  const StepBalance({
    required this.step,
    required this.departments,
    required this.balance,
    required this.today,
  });
  final ChainStep step;
  final List<Department> departments;
  final int balance;
  final int today;
}

typedef _Key = (int branch, int model);

class StockChain {
  StockChain._(this.steps, this.packed, this.packedToday, this._done);

  /// Upakovkadan oldingi bosqichlar (faqat bo'limi borlari).
  final List<StepBalance> steps;

  /// Hammasi bo'lib qadoqlangan (asosiy omborga tushgan) dona.
  final int packed;
  final int packedToday;

  final Map<_Key, Map<ChainStep, int>> _done;

  factory StockChain.from(
    List<Department> departments,
    List<WorkEntry> entries,
    DateTime today,
  ) {
    final byId = {for (final d in departments) d.id: d};
    final deps = <ChainStep, List<Department>>{};
    for (final d in departments) {
      final step = chainStepOf(d);
      if (step != null) deps.putIfAbsent(step, () => []).add(d);
    }
    final done = <_Key, Map<ChainStep, int>>{};
    final todayBy = <ChainStep, int>{};
    for (final e in entries) {
      final d = byId[e.departmentId];
      final step = d == null ? null : chainStepOf(d);
      if (step == null) continue;
      final m = done.putIfAbsent((d!.branchId ?? 0, e.modelId), () => {});
      m[step] = (m[step] ?? 0) + e.quantity;
      if (e.date == today) todayBy[step] = (todayBy[step] ?? 0) + e.quantity;
    }
    final balance = <ChainStep, int>{};
    for (final m in done.values) {
      final present = [
        for (final s in ChainStep.values)
          if ((m[s] ?? 0) > 0) s,
      ];
      for (var i = 0; i < present.length; i++) {
        final s = present[i];
        final next = i + 1 < present.length ? m[present[i + 1]]! : 0;
        final left = m[s]! - next;
        if (left > 0) balance[s] = (balance[s] ?? 0) + left;
      }
    }
    return StockChain._(
      [
        for (final s in ChainStep.values)
          if (s != ChainStep.packaging && deps[s] != null)
            StepBalance(
              step: s,
              departments: deps[s]!,
              balance: balance[s] ?? 0,
              today: todayBy[s] ?? 0,
            ),
      ],
      done.values.fold(0, (a, m) => a + (m[ChainStep.packaging] ?? 0)),
      todayBy[ChainStep.packaging] ?? 0,
      done,
    );
  }

  /// [department]ga [modelId]dan yana nechta yozish mumkin: oldingi
  /// bosqichdan kelgani minus shu bosqich allaqachon qilgani. Zanjirdan
  /// tashqari bo'lim yoki oldingi bosqichda bu model yo'q bo'lsa — null
  /// (tekshirilmaydi: masalan, ilovadan oldin bor bo'lgan mol).
  ({ChainStep from, int left})? available(Department department, int modelId) {
    final step = chainStepOf(department);
    if (step == null) return null;
    final m = _done[(department.branchId ?? 0, modelId)];
    if (m == null) return null;
    for (var i = step.index - 1; i >= 0; i--) {
      final prev = ChainStep.values[i];
      final came = m[prev] ?? 0;
      if (came > 0) return (from: prev, left: came - (m[step] ?? 0));
    }
    return null;
  }
}
