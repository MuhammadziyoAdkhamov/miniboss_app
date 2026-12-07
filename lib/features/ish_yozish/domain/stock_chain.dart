import 'dart:math' as math;

import 'work_models.dart';

/// Mol o'tadigan bosqichlar, tartib bilan. Averlok, raspad, chok kabi
/// yordamchi ishlar zanjirga kirmaydi (ular faqat oylik uchun).
enum ChainStep { cutting, sewing, smallStore, cleaning, ironing, packaging }

/// Bosqich bo'limi yo'q bo'lsa shu nom bilan qo'shiladi (boshqa bo'limlar
/// kabi kirillda saqlanadi; nomi [chainStepOf] bilan taniladi).
const chainStepNames = {
  ChainStep.cutting: 'Бичув',
  ChainStep.sewing: 'Тикув',
  ChainStep.smallStore: 'Кичик омбор',
  ChainStep.cleaning: 'Чистка',
  ChainStep.ironing: 'Дазмол',
  ChainStep.packaging: 'Упаковка',
};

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
typedef _TypeKey = (int branch, int model, int type);
typedef _ColorKey = (int branch, int model, int type, int color);

/// Bo'limga yana nechta yozish mumkin: [from] bo'limidan [came] ta kelgan,
/// shu bosqich [done] ta qilgan, [left] ta qolgan. [byPart] — hisob qism
/// (Kofta, Ishton) bo'yicha, [byColor] — rang bo'yicha ham.
typedef Availability = ({
  Department from,
  int came,
  int done,
  int left,
  bool byPart,
  bool byColor,
});

class StockChain {
  StockChain._(
    this.steps,
    this.packed,
    this.packedToday,
    this.packedOver,
    this._done,
    this._deps,
    this._byOrder,
    this._byType,
    this._byColor,
    this._active,
    this.missing,
    this._passed,
  );

  /// Yozuv id → keyingi bosqich qabul qilgan (o'tkazilgan) dona. Eng eski
  /// yozuvlar birinchi o'tadi; qism/rang bo'yicha, bo'lmasa model bo'yicha.
  final Map<int, int> _passed;

  /// [step] bosqich hammasi bo'lib (barcha model va filial) qilgan dona.
  int totalOf(ChainStep step) =>
      _done.values.fold(0, (a, m) => a + (m[step] ?? 0));

  /// [entryId] yozuvdan keyingi bosqichga o'tgan dona (0 — hali o'tmagan).
  int passedOf(int entryId) => _passed[entryId] ?? 0;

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

  /// Filial → shu filialda bo'limi bor bosqichlar.
  final Map<int, Set<ChainStep>> _active;

  /// Zanjirning kerakli bosqichlari, lekin hech bir filialda bo'limi yo'q
  /// (bosh sahifada kulrang karta: bosilsa bo'lim qo'shiladi). Kichik ombor
  /// ixtiyoriy: bo'limi yoki yozuvi bo'lmasa zanjirdan tushib qoladi.
  final List<ChainStep> missing;

  /// [s] bosqich shu filial va model uchun zanjirda ishtirok etadimi: bo'limi
  /// bor yoki yozuvi bor (kichik ombor — faqat yozuvi bo'lsa).
  bool _inChain(int branch, ChainStep s, Map<ChainStep, int> m) =>
      (m[s] ?? 0) > 0 ||
      (s != ChainStep.smallStore && (_active[branch]?.contains(s) ?? false));

  /// Qism bo'yicha va qism + rang bo'yicha yozilgan son.
  final Map<_TypeKey, Map<ChainStep, int>> _byType;
  final Map<_ColorKey, Map<ChainStep, int>> _byColor;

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
    DateTime today, {
    int Function(WorkEntry e)? typeOf,
  }) {
    // Bo'lim id → (bosqich, filial): nom har yozuv uchun qayta tekshirilmaydi.
    final stepOf = <int, (ChainStep, int)>{};
    final deps = <ChainStep, List<Department>>{};
    final active = <int, Set<ChainStep>>{};
    for (final d in departments) {
      final step = chainStepOf(d);
      if (step == null) continue;
      stepOf[d.id] = (step, d.branchId ?? 0);
      deps.putIfAbsent(step, () => []).add(d);
      active.putIfAbsent(d.branchId ?? 0, () => {}).add(step);
    }
    final done = <_Key, Map<ChainStep, int>>{};
    final todayBy = <ChainStep, int>{};
    final byOrder = <int, Map<ChainStep, int>>{};
    final byType = <_TypeKey, Map<ChainStep, int>>{};
    final byColor = <_ColorKey, Map<ChainStep, int>>{};
    void add<K>(Map<K, Map<ChainStep, int>> to, K key, ChainStep s, int n) {
      final m = to.putIfAbsent(key, () => {});
      m[s] = (m[s] ?? 0) + n;
    }

    for (final e in entries) {
      final (step, branch) = stepOf[e.departmentId] ?? (null, 0);
      if (step == null) continue;
      final m = done.putIfAbsent((branch, e.modelId), () => {});
      m[step] = (m[step] ?? 0) + e.quantity;
      final type = typeOf?.call(e) ?? e.typeId;
      add(byType, (branch, e.modelId, type), step, e.quantity);
      if (e.colorId case final c?) {
        add(byColor, (branch, e.modelId, type, c), step, e.quantity);
      }
      if (e.orderId case final o?) {
        final om = byOrder.putIfAbsent(o, () => {});
        om[step] = (om[step] ?? 0) + e.quantity;
      }
      if (e.date == today) todayBy[step] = (todayBy[step] ?? 0) + e.quantity;
    }
    final balance = <ChainStep, int>{};
    // Keyingi bosqich oldingisidan ko'p yozgan bo'lsa — farqi o'shaniki.
    final over = <ChainStep, int>{};
    bool inChain(int branch, ChainStep s, Map<ChainStep, int> m) =>
        (m[s] ?? 0) > 0 ||
        (s != ChainStep.smallStore && (active[branch]?.contains(s) ?? false));
    for (final MapEntry(key: (branch, _), value: m) in done.entries) {
      final present = [
        for (final s in ChainStep.values)
          if (inChain(branch, s, m)) s,
      ];
      for (var i = 0; i < present.length; i++) {
        final s = present[i];
        if (i + 1 == present.length) {
          balance[s] = (balance[s] ?? 0) + (m[s] ?? 0);
          break;
        }
        final next = present[i + 1];
        final left = (m[s] ?? 0) - (m[next] ?? 0);
        if (left > 0) balance[s] = (balance[s] ?? 0) + left;
        if (left < 0) over[next] = (over[next] ?? 0) - left;
      }
    }
    final passed = <int, int>{};
    final remaining = <Object, int>{};
    final sorted = [...entries]
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    for (final e in sorted) {
      final (step, branch) = stepOf[e.departmentId] ?? (null, 0);
      if (step == null) continue;
      final m = done[(branch, e.modelId)] ?? const <ChainStep, int>{};
      ChainStep? next;
      for (var i = step.index + 1; i < ChainStep.values.length; i++) {
        if (inChain(branch, ChainStep.values[i], m)) {
          next = ChainStep.values[i];
          break;
        }
      }
      if (next == null) continue;
      final type = typeOf?.call(e) ?? e.typeId;
      final colorDone = e.colorId == null
          ? 0
          : (byColor[(branch, e.modelId, type, e.colorId!)]?[next] ?? 0);
      final typeDone = byType[(branch, e.modelId, type)]?[next] ?? 0;
      final Object key;
      final int pool;
      if (colorDone > 0) {
        key = (0, step, branch, e.modelId, type, e.colorId);
        pool = colorDone;
      } else if (typeDone > 0) {
        key = (1, step, branch, e.modelId, type);
        pool = typeDone;
      } else {
        key = (2, step, branch, e.modelId);
        pool = m[next] ?? 0;
      }
      final left = remaining.putIfAbsent(key, () => pool);
      final take = math.min(e.quantity, left);
      remaining[key] = left - take;
      if (take > 0) passed[e.id] = take;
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
      byType,
      byColor,
      active,
      [
        for (final s in ChainStep.values)
          if (s != ChainStep.smallStore && deps[s] == null) s,
      ],
      passed,
    );
  }

  /// [department]ga [modelId]dan yana nechta yozish mumkin — qism ([typeId])
  /// va rang ([colorId]) berilsa, oldingi bosqich ham shu qism/rangni yozgan
  /// bo'lsa, o'shalar bo'yicha; aks holda model bo'yicha (masalan, bichuv
  /// rangsiz yozgan bo'lsa — qism bo'yicha). Birinchi bosqich (bichuv) va
  /// zanjirdan tashqari bo'lim (averlok, raspad) uchun — null (cheklov yo'q).
  Availability? availableFor(
    Department department,
    int modelId, {
    int? typeId,
    int? colorId,
  }) {
    final step = chainStepOf(department);
    if (step == null) return null;
    final branch = department.branchId ?? 0;
    final m = _done[(branch, modelId)] ?? const <ChainStep, int>{};
    // Oldingi bosqich: bo'limi bor eng yaqini. Unda yozuv bo'lmasa — 0 ta
    // kelgan (o'tkazish avtomatik: oldingi bosqich yozgani shu yerga keladi).
    for (var i = step.index - 1; i >= 0; i--) {
      final prev = ChainStep.values[i];
      if (!_inChain(branch, prev, m)) continue;
      final deps = _deps[prev]!;
      final from =
          deps.where((d) => (d.branchId ?? 0) == branch).firstOrNull ??
          deps.first;
      var src = m;
      var byPart = false;
      var byColor = false;
      if (typeId != null) {
        final t = _byType[(branch, modelId, typeId)];
        if ((t?[prev] ?? 0) > 0) {
          src = t!;
          byPart = true;
          if (colorId != null) {
            final c = _byColor[(branch, modelId, typeId, colorId)];
            if ((c?[prev] ?? 0) > 0) {
              src = c!;
              byColor = true;
            }
          }
        }
      }
      final came = src[prev] ?? 0;
      final done = src[step] ?? 0;
      return (
        from: from,
        came: came,
        done: done,
        left: came - done,
        byPart: byPart,
        byColor: byColor,
      );
    }
    return null;
  }

  /// Model bo'yicha umumiy qoldiq ([availableFor] qism/rangsiz).
  ({Department from, int left})? available(
    Department department,
    int modelId,
  ) => switch (availableFor(department, modelId)) {
    final a? => (from: a.from, left: a.left),
    _ => null,
  };
}
