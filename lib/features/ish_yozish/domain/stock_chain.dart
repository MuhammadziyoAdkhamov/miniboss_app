import 'work_models.dart';

/// Mol o'tadigan bosqichlar, tartib bilan. Averlok, raspad, chok kabi
/// yordamchi ishlar zanjirga kirmaydi (ular faqat oylik uchun).
enum ChainStep { cutting, sewing, smallStore, cleaning, ironing, packaging }

final _patterns = {
  for (final (step, pattern) in [
    (ChainStep.cutting, stageNames[StageKind.cutting]!),
    (ChainStep.sewing, stageNames[StageKind.sewing]!),
    (ChainStep.smallStore, r'кичик\s*омбор|kichik\s*ombor'),
    (ChainStep.cleaning, r'чистка|chistka'),
    (ChainStep.ironing, r'дазмол|dazmol'),
    (ChainStep.packaging, stageNames[StageKind.packaging]!),
  ])
    step: RegExp(pattern, caseSensitive: false),
};

/// Bo'lim zanjirning qaysi bosqichi (nomidan; yakuniy bosqich — upakovka).
ChainStep? chainStepOf(Department d) {
  if (d.isFinal) return ChainStep.packaging;
  for (final MapEntry(:key, :value) in _patterns.entries) {
    if (value.hasMatch(d.baseName)) return key;
  }
  return null;
}

/// Bosqichda turgan mol: [balance] — shu bosqich qilgan, keyingisi hali
/// olmagan; [today] — bugun qilingani; [over] — oldingi bosqichdan
/// kelganidan ortiq yozilgani (xato); [department] — nomi uchun birinchisi.
class StepBalance {
  const StepBalance({
    required this.step,
    required this.department,
    required this.balance,
    required this.today,
    this.over = 0,
  });
  final ChainStep step;
  final Department department;
  final int balance;
  final int today;
  final int over;
}

typedef _Key = (int branch, int model);

class StockChain {
  StockChain._(
    this.steps,
    this.packed,
    this.packedToday,
    this.packedOver,
    this._done,
    this._deps,
    this._byOrder,
  );

  /// Upakovkadan oldingi bosqichlar (faqat bo'limi borlari).
  final List<StepBalance> steps;

  /// Hammasi bo'lib qadoqlangan (asosiy omborga tushgan) dona.
  final int packed;
  final int packedToday;

  /// Upakovkaga oldingi bosqichdan kelganidan ortiq yozilgani.
  final int packedOver;

  final Map<_Key, Map<ChainStep, int>> _done;
  final Map<ChainStep, List<Department>> _deps;

  /// Zakaz id → bosqich → yozilgan son (faqat zakazga bog'langan yozuvlar).
  final Map<int, Map<ChainStep, int>> _byOrder;

  /// Zakaz bosqichlar bo'yicha qancha bajarilgan (zanjirdagi bosqichlar,
  /// upakovka ham): [(bosqich bo'limi, bajarilgan son)].
  List<({Department department, int done})> orderStages(int orderId) {
    final m = _byOrder[orderId] ?? const <ChainStep, int>{};
    return [
      for (final s in ChainStep.values)
        if (_deps[s] case final d?) (department: d.first, done: m[s] ?? 0),
    ];
  }

  factory StockChain.from(
    List<Department> departments,
    List<WorkEntry> entries,
    DateTime today,
  ) {
    // Bo'lim id → (bosqich, filial): nom har yozuv uchun qayta tekshirilmaydi.
    final stepOf = <int, (ChainStep, int)>{};
    final deps = <ChainStep, List<Department>>{};
    for (final d in departments) {
      final step = chainStepOf(d);
      if (step == null) continue;
      stepOf[d.id] = (step, d.branchId ?? 0);
      deps.putIfAbsent(step, () => []).add(d);
    }
    final done = <_Key, Map<ChainStep, int>>{};
    final todayBy = <ChainStep, int>{};
    final byOrder = <int, Map<ChainStep, int>>{};
    for (final e in entries) {
      final (step, branch) = stepOf[e.departmentId] ?? (null, 0);
      if (step == null) continue;
      final m = done.putIfAbsent((branch, e.modelId), () => {});
      m[step] = (m[step] ?? 0) + e.quantity;
      if (e.orderId case final o?) {
        final om = byOrder.putIfAbsent(o, () => {});
        om[step] = (om[step] ?? 0) + e.quantity;
      }
      if (e.date == today) todayBy[step] = (todayBy[step] ?? 0) + e.quantity;
    }
    final balance = <ChainStep, int>{};
    // Keyingi bosqich oldingisidan ko'p yozgan bo'lsa — farqi o'shaniki.
    final over = <ChainStep, int>{};
    for (final m in done.values) {
      final present = [
        for (final s in ChainStep.values)
          if ((m[s] ?? 0) > 0) s,
      ];
      for (var i = 0; i < present.length; i++) {
        final s = present[i];
        if (i + 1 == present.length) {
          balance[s] = (balance[s] ?? 0) + m[s]!;
          break;
        }
        final next = present[i + 1];
        final left = m[s]! - m[next]!;
        if (left > 0) balance[s] = (balance[s] ?? 0) + left;
        if (left < 0) over[next] = (over[next] ?? 0) - left;
      }
    }
    return StockChain._(
      [
        for (final s in ChainStep.values)
          if (s != ChainStep.packaging && deps[s] != null)
            StepBalance(
              step: s,
              department: deps[s]!.first,
              balance: balance[s] ?? 0,
              today: todayBy[s] ?? 0,
              over: over[s] ?? 0,
            ),
      ],
      done.values.fold(0, (a, m) => a + (m[ChainStep.packaging] ?? 0)),
      todayBy[ChainStep.packaging] ?? 0,
      over[ChainStep.packaging] ?? 0,
      done,
      deps,
      byOrder,
    );
  }

  /// [department]ga [modelId]dan yana nechta yozish mumkin: oldingi
  /// bosqich bo'limidan ([from]) kelgani minus shu bosqich allaqachon
  /// qilgani. Zanjirdan tashqari bo'lim yoki oldingi bosqichda bu model
  /// yo'q bo'lsa — null (tekshirilmaydi: masalan, ilovadan oldin bor mol).
  ({Department from, int left})? available(Department department, int modelId) {
    final step = chainStepOf(department);
    if (step == null) return null;
    final branch = department.branchId ?? 0;
    final m = _done[(branch, modelId)];
    if (m == null) return null;
    for (var i = step.index - 1; i >= 0; i--) {
      final prev = ChainStep.values[i];
      final came = m[prev] ?? 0;
      if (came == 0) continue;
      final from = _deps[prev]!;
      return (
        from:
            from.where((d) => (d.branchId ?? 0) == branch).firstOrNull ??
            from.first,
        left: came - (m[step] ?? 0),
      );
    }
    return null;
  }
}
