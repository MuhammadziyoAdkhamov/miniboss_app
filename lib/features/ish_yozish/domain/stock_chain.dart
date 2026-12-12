import 'dart:math' as math;

import 'work_models.dart';

/// Mol o'tadigan bosqichlar, tartib bilan: Bichuv → Averlok (kichik ombor:
/// mol shu yerda biroz turib qolishi mumkin) → Chok → Raspa → Chistka →
/// Piston (ixtiyoriy) → Dazmol → Upakovka → sotuv.
enum ChainStep {
  cutting,
  averlok,
  sewing,
  raspa,
  cleaning,
  piston,
  ironing,
  packaging,
}

/// Ixtiyoriy bosqichlar: bo'limi bo'lmasa bosh sahifada kulrang "+" karta
/// chiqmaydi va "zanjirni yaratish" ularni qo'shmaydi.
const optionalChainSteps = {ChainStep.piston};

/// Bosqich bo'limi yo'q bo'lsa shu nom bilan qo'shiladi (boshqa bo'limlar
/// kabi kirillda saqlanadi; nomi [chainStepOf] bilan taniladi).
const chainStepNames = {
  ChainStep.cutting: 'Бичув',
  ChainStep.averlok: 'Аверлок',
  ChainStep.sewing: 'Чок',
  ChainStep.raspa: 'Распа',
  ChainStep.cleaning: 'Чистка',
  ChainStep.piston: 'Пистон',
  ChainStep.ironing: 'Дазмол',
  ChainStep.packaging: 'Упаковка',
};

final _patterns = {
  for (final (step, pattern) in [
    (ChainStep.cutting, stageNames[StageKind.cutting]!),
    (
      ChainStep.averlok,
      r'аверлок|оверлок|averlo|overlo|кичик\s*омбор|kichik\s*ombor',
    ),
    (ChainStep.raspa, r'распа|raspa'),
    (ChainStep.sewing, r'тикув|tikuv|чок|chok'),
    (ChainStep.cleaning, r'чистка|chistka'),
    (ChainStep.piston, r'пистон|piston'),
    (ChainStep.ironing, r'дазмол|dazmol'),
    (ChainStep.packaging, stageNames[StageKind.packaging]!),
  ])
    step: RegExp(pattern, caseSensitive: false),
};

/// Server `bosqich` ↔ zanjir bosqichi. Raspa serverda yo'q (`boshqa`).
const serverStages = {
  ChainStep.cutting: 'bichuv',
  ChainStep.averlok: 'averlok',
  ChainStep.sewing: 'tikuv',
  ChainStep.cleaning: 'chistka',
  ChainStep.piston: 'piston',
  ChainStep.ironing: 'dazmol',
  ChainStep.packaging: 'upakovka',
};

/// Bo'lim zanjirning qaysi bosqichi: avval nomidan; nomi tanilmasa server
/// `bosqich` maydonidan (qayta nomlangan bo'lim zanjirdan chiqmasin), u ham
/// bo'lmasa yakuniy bo'lim — upakovka (sotuvga shundan chiqadi).
ChainStep? chainStepOf(Department d) {
  for (final MapEntry(:key, :value) in _patterns.entries) {
    if (value.hasMatch(d.baseName)) return key;
  }
  for (final MapEntry(:key, :value) in serverStages.entries) {
    if (value == d.stage) return key;
  }
  return d.isFinal ? ChainStep.packaging : null;
}

/// [s] bosqich model zanjirida bormi: yozuvi bor yoki filialda bo'limi bor.
/// Ixtiyoriy bosqich (Piston) — faqat shu model uchun yozuvi bo'lsa (boshqa
/// modellar Chistkadan to'g'ri Dazmolga o'tadi).
bool _stepInChain(ChainStep s, Map<ChainStep, int> m, Set<ChainStep>? active) =>
    (m[s] ?? 0) > 0 ||
    (!optionalChainSteps.contains(s) && (active?.contains(s) ?? false));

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
    this._busy,
    this._busyType,
    this._busyColor,
  );

  /// "Jarayonda" turgan ish (model, qism, rang bo'yicha): hali o'tmagan, lekin
  /// oldingi bosqichdan kelganini band qiladi — ustiga qayta yozilmasin.
  final Map<_Key, Map<ChainStep, int>> _busy;
  final Map<_TypeKey, Map<ChainStep, int>> _busyType;
  final Map<_ColorKey, Map<ChainStep, int>> _busyColor;

  /// Yozuv id → keyingi bosqich qabul qilgan (o'tkazilgan) dona. Eng eski
  /// yozuvlar birinchi o'tadi; qism/rang bo'yicha, bo'lmasa model bo'yicha.
  final Map<int, int> _passed;

  /// [step] bosqich hammasi bo'lib (barcha model va filial) qilgan dona.
  int totalOf(ChainStep step) =>
      _done.values.fold(0, (a, m) => a + (m[step] ?? 0));

  /// [step] bosqich [branch] filialda hammasi bo'lib qilgan dona (filial
  /// hisobotlari uchun: boshqa filiallar qo'shilmaydi).
  int branchTotalOf(ChainStep step, int branch) => _done.entries
      .where((e) => e.key.$1 == branch)
      .fold(0, (a, e) => a + (e.value[step] ?? 0));

  /// [entryId] yozuvdan keyingi bosqichga o'tgan dona (0 — hali o'tmagan).
  int passedOf(int entryId) => _passed[entryId] ?? 0;

  /// Upakovkadan oldingi bosqichlar (faqat bo'limi borlari).
  final List<StepBalance> steps;

  /// Hammasi bo'lib qadoqlangan (sotuvga tayyor omborga tushgan) dona.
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
  /// (bosh sahifada kulrang karta: bosilsa bo'lim qo'shiladi).
  final List<ChainStep> missing;

  /// Upakovka bo'limi (bosh sahifa kartasining nomi uchun); yo'q bo'lsa null.
  Department? get packagingDepartment => _deps[ChainStep.packaging]?.first;

  /// [s] bosqich shu filial va model uchun zanjirda ishtirok etadimi: bo'limi
  /// bor yoki yozuvi bor.
  bool _inChain(int branch, ChainStep s, Map<ChainStep, int> m) =>
      _stepInChain(s, m, _active[branch]);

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

    // "Jarayonda" ish hali keyingi bosqichga o'tmagan — hisobga kirmaydi.
    final finished = [
      for (final e in entries)
        if (!e.inProgress) e,
    ];
    for (final e in collapseSets(finished)) {
      final (step, branch) = stepOf[e.departmentId] ?? (null, 0);
      if (step == null) continue;
      if (e.orderId case final o?) {
        final om = byOrder.putIfAbsent(o, () => {});
        om[step] = (om[step] ?? 0) + e.quantity;
      }
      if (e.date == today) todayBy[step] = (todayBy[step] ?? 0) + e.quantity;
    }
    for (final e in finished) {
      final (step, branch) = stepOf[e.departmentId] ?? (null, 0);
      if (step == null) continue;
      final type = typeOf?.call(e) ?? e.typeId;
      add(byType, (branch, e.modelId, type), step, e.quantity);
      if (e.colorId case final c?) {
        add(byColor, (branch, e.modelId, type, c), step, e.quantity);
      }
    }
    // Komplekt (dvoyka/troyka) tarkibi: modelning Bichuvda bichilgan qismlari
    // (bichuv yo'q bo'lsa — yozilgan hamma qism).
    final cutParts = <int, Set<int>>{};
    final anyParts = <int, Set<int>>{};
    for (final e in entries) {
      final type = typeOf?.call(e) ?? e.typeId;
      anyParts.putIfAbsent(e.modelId, () => {}).add(type);
      if (stepOf[e.departmentId]?.$1 == ChainStep.cutting) {
        cutParts.putIfAbsent(e.modelId, () => {}).add(type);
      }
    }
    // Bosqichdagi to'liq komplekt = tarkibdagi eng kam qism (kunlardan
    // qat'i nazar): Kofta 70 + Ishton 50 → 50 komplekt; qismlar turli kunda
    // yozilsa ham ikki marta sanalmaydi.
    for (final MapEntry(key: (branch, model, type), value: m)
        in byType.entries) {
      for (final step in m.keys) {
        final parts = cutParts[model] ?? anyParts[model] ?? {type};
        if (!parts.contains(type)) continue;
        final d = done.putIfAbsent((branch, model), () => {});
        if (d.containsKey(step)) continue;
        d[step] = parts
            .map((p) => byType[(branch, model, p)]?[step] ?? 0)
            .reduce(math.min);
      }
    }
    final busy = <_Key, Map<ChainStep, int>>{};
    final busyType = <_TypeKey, Map<ChainStep, int>>{};
    final busyColor = <_ColorKey, Map<ChainStep, int>>{};
    final open = [
      for (final e in entries)
        if (e.inProgress) e,
    ];
    for (final e in collapseSets(open)) {
      final (step, branch) = stepOf[e.departmentId] ?? (null, 0);
      if (step == null) continue;
      add(busy, (branch, e.modelId), step, e.quantity);
    }
    for (final e in open) {
      final (step, branch) = stepOf[e.departmentId] ?? (null, 0);
      if (step == null) continue;
      final type = typeOf?.call(e) ?? e.typeId;
      add(busyType, (branch, e.modelId, type), step, e.quantity);
      if (e.colorId case final c?) {
        add(busyColor, (branch, e.modelId, type, c), step, e.quantity);
      }
    }
    final balance = <ChainStep, int>{};
    // Keyingi bosqich oldingisidan ko'p yozgan bo'lsa — farqi o'shaniki.
    final over = <ChainStep, int>{};
    bool inChain(int branch, ChainStep s, Map<ChainStep, int> m) =>
        _stepInChain(s, m, active[branch]);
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
        if (left < 0) over[next] = (over[next] ?? 0) - left;
        if (left > 0) balance[s] = (balance[s] ?? 0) + left;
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
      // Keyingi bosqich olgani: "Jarayonda" ishi ham olingan hisoblanadi.
      final colorDone = e.colorId == null
          ? 0
          : (byColor[(branch, e.modelId, type, e.colorId!)]?[next] ?? 0) +
                (busyColor[(branch, e.modelId, type, e.colorId!)]?[next] ?? 0);
      final typeDone =
          (byType[(branch, e.modelId, type)]?[next] ?? 0) +
          (busyType[(branch, e.modelId, type)]?[next] ?? 0);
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
        pool = (m[next] ?? 0) + (busy[(branch, e.modelId)]?[next] ?? 0);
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
          if (deps[s] == null && !optionalChainSteps.contains(s)) s,
      ],
      passed,
      busy,
      busyType,
      busyColor,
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
      var open = _busy[(branch, modelId)];
      if (typeId != null) {
        final t = _byType[(branch, modelId, typeId)];
        if ((t?[prev] ?? 0) > 0) {
          src = t!;
          byPart = true;
          open = _busyType[(branch, modelId, typeId)];
          if (colorId != null) {
            final c = _byColor[(branch, modelId, typeId, colorId)];
            if ((c?[prev] ?? 0) > 0) {
              src = c!;
              byColor = true;
              open = _busyColor[(branch, modelId, typeId, colorId)];
            }
          }
        }
      }
      final came = src[prev] ?? 0;
      final done = (src[step] ?? 0) + (open?[step] ?? 0);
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
