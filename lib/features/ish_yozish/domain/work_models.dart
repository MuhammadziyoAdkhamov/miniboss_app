import 'package:decimal/decimal.dart';

class Department {
  const Department(
    this.id,
    this.name, {
    this.isFinal = false,
    this.branchId,
    this.branchName,
    this.stage,
  });
  final int id;
  final String name;
  final bool isFinal;

  /// Server `bosqich` (bichuv, averlok, dtf, tikuv, chistka, dazmol,
  /// upakovka); `boshqa` yoki yo'q bo'lsa null.
  final String? stage;

  /// Bo'lim qaysi filialniki (serverda `filial_id`; demo'da null).
  final int? branchId;

  /// Filial nomi — faqat bir nechta filialni ko'radiganlarga (bos, asosiy
  /// boshqaruvchi); o'z filialidagilar uchun null.
  final String? branchName;

  /// Aralash ro'yxatlar uchun: "Тикув · Филиал 2".
  String get fullName => branchName == null || branchName!.trim().isEmpty
      ? displayName
      : '$displayName · ${branchName!.trim()}';

  String get displayName => name
      .replaceFirst(
        RegExp(
          r'\s*(?:\(\s*)?(?:birlashgan|бирлашган)(?:\s*\))?\s*$',
          caseSensitive: false,
        ),
        '',
      )
      .trim();

  /// Filial qo'shimchasisiz nom: "Распад · Чилонзор" → "Распад".
  String get baseName => displayName.split(' · ').first.trim();
}

class Worker {
  const Worker({
    required this.id,
    required this.fio,
    required this.departmentId,
    this.branch = 1,
    this.active = true,
  });
  final int id;
  final String fio;
  final int departmentId;
  final int branch;

  /// Bloklangan ishchi ish yozishda chiqmaydi, eski yozuvlari saqlanadi.
  final bool active;
}

const progressMark = '[J]';

/// Bichuvda olingan mato izoh oxirida: `[M:mato_id:kg]`. Server yozuvni
/// matoga bog'lamaydi — yozuv o'chirilsa, mato shu belgi bo'yicha omborga
/// avtomatik qaytariladi.
String fabricTag(int fabricId, Decimal kg) => '[M:$fabricId:$kg]';
final _fabricTagRe = RegExp(r'\s*\[M:(\d+):([0-9.]+)\]\s*$');

/// Qo'lda yozilgan izoh belgisi (eski yozuvlardagi qism nomidan ajratish uchun).
const userNoteMark = '✎';

/// Bitta mahsulot = bitta son: kostyum, kofta, ishton qo'shilmaydi. Guruh
/// (bo'lim, model, rang, razmer, kun, holat) ichida qismlar bo'yicha eng katta
/// son olinadi. Pul hisobida ISHLATILMAYDI.
List<WorkEntry> collapseSets(
  Iterable<WorkEntry> entries, {
  bool byWorker = false,
}) {
  final groups = <Object, Map<int, int>>{};
  final first = <Object, WorkEntry>{};
  for (final e in entries) {
    final key = (
      byWorker ? e.workerId : 0,
      e.departmentId,
      e.modelId,
      e.colorId,
      e.sizeId,
      e.date,
      e.inProgress,
    );
    first.putIfAbsent(key, () => e);
    final types = groups.putIfAbsent(key, () => {});
    types[e.typeId] = (types[e.typeId] ?? 0) + e.quantity;
  }
  return [
    for (final MapEntry(:key, :value) in groups.entries)
      first[key]!.copyWith(
        quantity: value.values.reduce((a, b) => a > b ? a : b),
      ),
  ];
}

int setCount(Iterable<WorkEntry> entries) =>
    collapseSets(entries).fold(0, (a, e) => a + e.quantity);

/// "+" bilan qo'shilayotgan ish ([d]) qaysi mavjud yozuvga qo'shilishi kerak:
/// shu kuni ([day]) xuddi shu ishchi, bo'lim, model, qism, rang, razmer,
/// zakaz, izoh va holatdagi yozuv — yangi katak ochilmaydi, soni oshadi.
/// Birlashmaydi: navbatdagi (serverga hali yetmagan), brakli/tuzatilgan,
/// bichuv tafsiloti, mato yoki marker rasmi bor yozuv va bichuv kesishi
/// ([WorkDraft.cutGroup] — mato tannarxi shu kesish bo'yicha taqsimlanadi).
/// [writerId] berilsa — faqat shu foydalanuvchi yozgani (boshqaruvchi
/// boshqaning yozuvini o'zgartira olmaydi).
WorkEntry? mergeTarget(
  Iterable<WorkEntry> entries,
  WorkDraft d, {
  required DateTime day,
  int? writerId,
}) {
  if (d.cut != null || d.fabricId != null || d.cutGroup != null) return null;
  // Holat va izoh yozuvdagidek o'qilsin ([WorkEntry.inProgress], [note]).
  final draft = WorkEntry(
    id: 0,
    date: day,
    workerId: d.workerId,
    departmentId: d.departmentId,
    modelId: d.modelId,
    typeId: d.typeId,
    quantity: d.quantity,
    note: d.note,
  );
  for (final e in entries) {
    if (!e.pending &&
        e.date == day &&
        e.workerId == d.workerId &&
        e.departmentId == d.departmentId &&
        e.modelId == d.modelId &&
        e.typeId == d.typeId &&
        e.colorId == d.colorId &&
        e.sizeId == d.sizeId &&
        e.orderId == d.orderId &&
        e.inProgress == draft.inProgress &&
        (e.note ?? '') == (draft.note ?? '') &&
        e.cut == null &&
        e.fabricUse == null &&
        e.marker == null &&
        e.defects == 0 &&
        e.repaired == 0 &&
        (writerId == null || e.writerId == writerId)) {
      return e;
    }
  }
  return null;
}

/// Kartadagi bitta qism yozuvlariga yangi jami [target]: bitta yozuv bo'lsa —
/// o'shanga. Bir nechta bo'lsa (eski takrorlar, masalan 30 + 90), farq eng
/// yangisiga qo'shiladi yoki eng yangisidan boshlab ayriladi; 0 ga tushgani
/// o'chiriladi (qiymati null). Faqat o'zgaradigan yozuvlar qaytadi.
Map<int, int?> splitPartQty(List<WorkEntry> part, int target) {
  if (part.isEmpty) return const {};
  if (part.length == 1) {
    return part.single.quantity == target ? const {} : {part.single.id: target};
  }
  final newest = [...part]..sort((a, b) => b.id.compareTo(a.id));
  final total = part.fold(0, (a, e) => a + e.quantity);
  final delta = target - total;
  if (delta == 0) return const {};
  if (delta > 0) return {newest.first.id: newest.first.quantity + delta};
  final out = <int, int?>{};
  var cut = -delta;
  for (final e in newest) {
    if (cut <= 0) break;
    final take = cut < e.quantity ? cut : e.quantity;
    final left = e.quantity - take;
    out[e.id] = left == 0 ? null : left;
    cut -= take;
  }
  return out;
}

class WorkEntry {
  const WorkEntry({
    required this.id,
    required this.date,
    required this.workerId,
    required this.departmentId,
    required this.modelId,
    required this.typeId,
    this.colorId,
    this.sizeId,
    required this.quantity,
    this.recordedAt,
    String? note,
    this.orderId,
    this.writerId,
    this.pending = false,
    this.marker,
    this.cut,
    this.price,
    this.amount,
    this.defects = 0,
    this.repaired = 0,
    this.repairedOn,
  }) : rawNote = note;
  final int id;
  final DateTime date;
  final int workerId;

  /// 1 dona narxi va summa (server `narx`/`summa`): faqat bos va admin ko'radi,
  /// narx qo'yilmagan bo'lsa 0.
  final Decimal? price;
  final Decimal? amount;

  /// Qabulda brak chiqqan va hali tuzatilmagan dona (`brak_soni`), tuzatilgani (`tuzatilgan_soni`).
  /// [quantity] yaroqli donani o'z ichiga oladi (tuzatilgani ham), ish haqi esa tuzatilganga yozilmaydi.
  final int defects;
  final int repaired;
  final DateTime? repairedOn;

  /// Kim yozgan (boshqaruvchi id).
  final int? writerId;
  final int departmentId;
  final int modelId;
  final int typeId;
  final int? colorId;
  final int? sizeId;
  final int quantity;
  final DateTime? recordedAt;

  /// Serverdagi izoh: boshida holat belgisi ([progressMark]) bo'lishi mumkin —
  /// serverda alohida holat maydoni yo'q.
  final String? rawNote;

  bool get inProgress => rawNote?.startsWith(progressMark) ?? false;

  /// Bichuvda olingan mato (izohdagi [fabricTag] belgisidan).
  ({int fabricId, Decimal kg})? get fabricUse {
    final m = _fabricTagRe.firstMatch(rawNote ?? '');
    if (m == null) return null;
    final kg = Decimal.tryParse(m.group(2)!);
    return kg == null ? null : (fabricId: int.parse(m.group(1)!), kg: kg);
  }

  /// Mato belgisi o'zgarmasdan saqlanishi uchun (holat almashtirilganda).
  String get fabricSuffix =>
      _fabricTagRe.firstMatch(rawNote ?? '')?.group(0)?.trim() ?? '';

  /// Izoh holat va mato belgilarisiz.
  String? get note {
    if (!inProgress && !_fabricTagRe.hasMatch(rawNote ?? '')) return rawNote;
    var t = (rawNote ?? '').replaceFirst(_fabricTagRe, '');
    if (inProgress) t = t.substring(progressMark.length);
    t = t.trim();
    return t.isEmpty ? null : t;
  }

  final int? orderId;

  /// Bichuv marker rasmi: server `marker_rasm` (`markerlar/NOM`), demo'da fayl.
  final String? marker;

  /// Bichuv tafsiloti (qavat, mato) — yozuv almashtirilganda saqlanib qoladi.
  final CutDetails? cut;

  /// Internet yo'qligida navbatga tushgan, serverga hali yetmagan yozuv:
  /// server id'si yo'q, shuning uchun tahrirlab/o'chirib bo'lmaydi.
  final bool pending;

  WorkEntry copyWith({
    int? quantity,
    int? typeId,
    int? colorId,
    bool clearColorId = false,
    String? note,
  }) => WorkEntry(
    id: id,
    date: date,
    workerId: workerId,
    departmentId: departmentId,
    modelId: modelId,
    typeId: typeId ?? this.typeId,
    colorId: clearColorId ? null : colorId ?? this.colorId,
    sizeId: sizeId,
    quantity: quantity ?? this.quantity,
    recordedAt: recordedAt,
    note: note ?? rawNote,
    orderId: orderId,
    writerId: writerId,
    pending: pending,
    marker: marker,
    cut: cut,
    price: price,
    amount: amount,
    defects: defects,
    repaired: repaired,
    repairedOn: repairedOn,
  );
}

/// Bichuv qavat hisobi: 1 qavatda [perLayer] dona × [layers] qavat = taxmin.
/// Serverda alohida maydon yo'q — `izoh`ga "20×25=500" ko'rinishida yoziladi.
class LayerCalc {
  const LayerCalc(this.perLayer, this.layers);
  final int perLayer;
  final int layers;

  int get estimate => perLayer * layers;

  String get note => '$perLayer×$layers=$estimate';

  static final _re = RegExp(r'^\s*(\d+)\s*[×xXхХ*]\s*(\d+)\s*(?:=\s*\d+)?\s*$');

  static LayerCalc? parse(String? note) {
    final m = _re.firstMatch(note ?? '');
    if (m == null) return null;
    final perLayer = int.parse(m.group(1)!);
    final layers = int.parse(m.group(2)!);
    return perLayer > 0 && layers > 0 ? LayerCalc(perLayer, layers) : null;
  }
}

/// Bichuv tafsiloti (hammasi ixtiyoriy, server > 0 ni qabul qiladi).
/// Taxmin = bir qavatdagi dona × qavat soni; farq = haqiqiy son − taxmin.
class CutDetails {
  const CutDetails({
    this.layers,
    this.perLayer,
    this.kg,
    this.meters,
    this.width,
  });
  final int? layers;
  final int? perLayer;
  final Decimal? kg;
  final Decimal? meters;

  /// Buklangan eni, sm.
  final Decimal? width;

  int? get estimate =>
      layers != null && perLayer != null ? layers! * perLayer! : null;

  bool get isEmpty =>
      layers == null &&
      perLayer == null &&
      kg == null &&
      meters == null &&
      width == null;

  Map<String, Object?> toApi() => {
    'qavat_soni': ?layers,
    'qavatdagi_dona': ?perLayer,
    'mato_kg': ?kg?.toString(),
    'mato_metr': ?meters?.toString(),
    'mato_eni': ?width?.toString(),
  };
}

class WorkDraft {
  const WorkDraft({
    required this.workerId,
    required this.departmentId,
    required this.modelId,
    required this.typeId,
    this.colorId,
    this.sizeId,
    required this.quantity,
    this.note,
    this.orderId,
    this.cut,
    this.cutGroup,
    this.fabricId,
  });
  final int workerId;
  final int departmentId;
  final int modelId;
  final int typeId;
  final int? colorId;
  final int? sizeId;
  final int quantity;
  final String? note;
  final int? orderId;
  final CutDetails? cut;

  /// Bitta kesishdagi hamma yozuvlar (qism, rang) uchun bir xil uuid —
  /// server matoni shu guruhdagi qismlarga bo'ladi (tannarx).
  final String? cutGroup;

  /// Kesishda olingan mato (faqat birinchi yozuvda, kg bilan birga).
  final int? fabricId;

  WorkDraft withNote(String note) => WorkDraft(
    workerId: workerId,
    departmentId: departmentId,
    modelId: modelId,
    typeId: typeId,
    colorId: colorId,
    sizeId: sizeId,
    quantity: quantity,
    note: note.trim(),
    orderId: orderId,
    cut: cut,
    cutGroup: cutGroup,
    fabricId: fabricId,
  );
}

class WorkerDay {
  const WorkerDay({required this.worker, required this.quantity, this.last});
  final Worker worker;
  final int quantity;
  final WorkEntry? last;
}

class DepartmentDay {
  const DepartmentDay({
    required this.department,
    required this.total,
    required this.workers,
    this.stale = false,
  });
  final Department department;
  final int total;
  final List<WorkerDay> workers;

  /// Internet yo'qligi sababli soni olinmadi.
  final bool stale;
}

class TodayEntries {
  const TodayEntries({required this.entries});
  final List<WorkEntry> entries;
  int get count => entries.length;
  int get total => setCount(entries);
}

/// Bitta tarkib yozuvi: nom + rang + soni. [entryId] bo'lsa — tahrirlanadi.
class ColorQty {
  const ColorQty({
    this.typeId,
    this.componentName,
    this.colorId,
    required this.quantity,
    this.entryId,
    this.marker,
  });
  final int? typeId;
  final String? componentName;
  final int? colorId;
  final int quantity;
  final int? entryId;
  final String? marker;
}

/// Bir model bo'yicha ish: tarkib yozuvlari, jami dona va summa.
class ModelWork {
  const ModelWork({
    required this.modelId,
    required this.items,
    this.rate,
    this.earned,
  });
  final int modelId;
  final List<ColorQty> items;
  final Decimal? rate;
  final Decimal? earned;

  int get quantity {
    final byColor = <int?, Map<int?, int>>{};
    for (final i in items) {
      final types = byColor.putIfAbsent(i.colorId, () => {});
      types[i.typeId] = (types[i.typeId] ?? 0) + i.quantity;
    }
    return byColor.values.fold(
      0,
      (a, t) => a + t.values.reduce((x, y) => x > y ? x : y),
    );
  }

  Decimal? get sum =>
      earned ?? (rate == null ? null : rate! * Decimal.fromInt(quantity));
}

/// Yozuvlarni model bo'yicha guruhlaydi. [merge] bir xil tarkib/rangni jamlaydi.
List<ModelWork> groupByModel(
  Iterable<WorkEntry> entries,
  Decimal? Function(int modelId) rate, {
  bool merge = false,
}) {
  final byModel = <int, List<WorkEntry>>{};
  for (final e in entries) {
    byModel.putIfAbsent(e.modelId, () => []).add(e);
  }
  final models = <ModelWork>[];
  for (final model in byModel.entries) {
    final items = <ColorQty>[];
    if (merge) {
      final totals =
          <({int typeId, String? componentName, int? colorId}), int>{};
      for (final entry in model.value) {
        totals.update(
          (
            typeId: entry.typeId,
            componentName: entry.note?.trim().isNotEmpty == true
                ? entry.note!.trim()
                : null,
            colorId: entry.colorId,
          ),
          (quantity) => quantity + entry.quantity,
          ifAbsent: () => entry.quantity,
        );
      }
      items.addAll([
        for (final total in totals.entries)
          ColorQty(
            typeId: total.key.typeId,
            componentName: total.key.componentName,
            colorId: total.key.colorId,
            quantity: total.value,
          ),
      ]);
    } else {
      items.addAll([
        for (final entry in model.value)
          ColorQty(
            typeId: entry.typeId,
            componentName: entry.note,
            colorId: entry.colorId,
            quantity: entry.quantity,
            entryId: entry.id,
            marker: entry.marker,
          ),
      ]);
    }
    models.add(
      ModelWork(
        modelId: model.key,
        rate: rate(model.key),
        earned: model.value.every((entry) => entry.amount != null)
            ? model.value.fold<Decimal>(
                Decimal.zero,
                (sum, entry) => sum + entry.amount!,
              )
            : null,
        items: items,
      ),
    );
  }
  return models;
}

enum StageKind { cutting, sewing, packaging }

/// Asosiy uch bosqich bo'limini ID bo'yicha emas, ma'nosi bo'yicha topadi
/// (har filialda ID boshqacha): bichuv — nomi yoki tartibda birinchi,
/// upakovka — serverdagi yakuniy bosqich yoki nomi, tikuv — nomi bo'yicha.
Map<StageKind, Department> mainStages(List<Department> ordered) {
  Department? byName(String pattern, {Department? except}) => ordered
      .where(
        (d) =>
            d != except &&
            RegExp(pattern, caseSensitive: false).hasMatch(d.name),
      )
      .firstOrNull;
  // Avval nomi (Упаковка). Yakuniy bo'lim endi Kichik ombor — u upakovka
  // emas, faqat nomi tanilmasa yakuniy (kichik ombordan tashqari) olinadi.
  final packaging =
      byName(stageNames[StageKind.packaging]!) ??
      ordered
          .where((d) => d.isFinal && !_smallStoreName.hasMatch(d.name))
          .firstOrNull;
  final cutting =
      byName(stageNames[StageKind.cutting]!, except: packaging) ??
      ordered.where((d) => d != packaging).firstOrNull;
  final sewing = byName(stageNames[StageKind.sewing]!, except: cutting);
  return {
    StageKind.cutting: ?cutting,
    if (sewing != packaging) StageKind.sewing: ?sewing,
    StageKind.packaging: ?packaging,
  };
}

final _smallStoreName = RegExp(
  r'кичик\s*омбор|kichik\s*ombor',
  caseSensitive: false,
);

final _sewingGroup = RegExp(
  r'тикув|tikuv|распад|raspad|чок|chok|аверлок|оверлок|averlo|overlo',
  caseSensitive: false,
);
final _cuttingGroup = RegExp(
  stageNames[StageKind.cutting]!,
  caseSensitive: false,
);

/// Bo'lim qaysi katta tugmaga (bosqichga) tegishli. Asosiy uchtasi ([mains])
/// — o'zi; qolganlari nomidan: tikuv, raspad, chok, averlok — tikuv;
/// bichuv — bichuv; dazmol, piston, chistka, vishivka, ombor va boshqa
/// hammasi — upakovka.
StageKind stageGroupOf(Department d, Map<StageKind, Department> mains) {
  for (final MapEntry(:key, :value) in mains.entries) {
    if (value.id == d.id) return key;
  }
  // "Распад · Чилонзор": filial nomi hisobga olinmaydi.
  final name = d.baseName;
  if (_sewingGroup.hasMatch(name)) return StageKind.sewing;
  if (_cuttingGroup.hasMatch(name)) return StageKind.cutting;
  return StageKind.packaging;
}

/// Bo'limlar uch bosqich bo'yicha: tartib saqlanadi, asosiy bo'lim boshida.
Map<StageKind, List<Department>> departmentsByStage(List<Department> ordered) {
  final mains = mainStages(ordered);
  final groups = {for (final kind in StageKind.values) kind: <Department>[]};
  for (final d in ordered) {
    groups[stageGroupOf(d, mains)]!.add(d);
  }
  mains.forEach(
    (kind, main) => groups[kind]!
      ..remove(main)
      ..insert(0, main),
  );
  return groups;
}

/// Asosiy bosqichni nomidan taniydigan so'zlar ([mainStages], zanjir va
/// [namesStage] shu bitta jadvaldan foydalanadi).
const stageNames = {
  StageKind.cutting: r'бичув|bichuv',
  StageKind.sewing: r'тикув|tikuv',
  StageKind.packaging: r'упаков|upakov|қадоқ|qadoq',
};

/// Nom shu bosqichni bildiradimi ("Тикув 2" — tikuv). Asosiy bo'lim nomidan
/// bu so'z olib tashlansa, bosh sahifadagi katta tugma uni topa olmaydi.
bool namesStage(String name, StageKind kind) =>
    RegExp(stageNames[kind]!, caseSensitive: false).hasMatch(name);

/// Standart bo'lim taklifi: nomi — ma'lumot (boshqa bo'limlar kabi kirillda
/// saqlanadi), [pattern] — shunday bo'lim borligini nomidan topadi.
typedef DepartmentPreset = ({String name, String pattern});

const departmentPresets = <StageKind, List<DepartmentPreset>>{
  StageKind.sewing: [
    (name: 'Распад', pattern: r'распад|raspad'),
    (name: 'Чок', pattern: r'чок|chok'),
  ],
  StageKind.packaging: [
    (name: 'Дазмол', pattern: r'дазмол|dazmol'),
    (name: 'Пистон', pattern: r'пистон|piston'),
    (name: 'Чистка', pattern: r'чистка|chistka'),
    (name: 'Вишивка', pattern: r'вишивка|вышивка|vishivka'),
    (name: 'Омбор', pattern: r'омбор|ombor'),
  ],
};

/// [departments]da hali yo'q standart bo'limlar nomi, bosqich bo'yicha.
Map<StageKind, List<String>> missingPresets(List<Department> departments) => {
  for (final MapEntry(:key, :value) in departmentPresets.entries)
    key: [
      for (final p in value)
        if (!departments.any(
          (d) => RegExp(p.pattern, caseSensitive: false).hasMatch(d.name),
        ))
          p.name,
    ],
};
