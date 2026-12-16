/// "Bo'limlar va ma'lumotnomalar" (TZ 2-versiya, 14-ekran) ma'lumotlari.
///
/// Serverda saqlanadi (`/shared/...`), hamma telefonda bir xil.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/stage.dart';
import '../../core/shared/shared_docs.dart';

/// Xarajat turi (TZ 2-versiya, 8-band).
enum ExpenseKind {
  market('Bozor xaridi'),
  other('Boshqa xarajat');

  const ExpenseKind(this.label);

  final String label;
}

/// Bozor xaridi o'lchov birliklari.
const kMarketUnits = ['dona', 'kg', 'metr', 'pachka', "g'altak"];

const _defaultCategories = <ExpenseKind, List<String>>{
  ExpenseKind.market: ['Ip', 'Furnitura', 'Boshqa material'],
  ExpenseKind.other: [
    'Ijara',
    'Kommunal',
    'Transport',
    'Ovqat',
    "Ta'mir",
    'Boshqa',
  ],
};

/// Xarajat kategoriyalari: tur → nomlar ro'yxati.
@immutable
class ExpenseCategories {
  const ExpenseCategories(this.byKind);

  final Map<ExpenseKind, List<String>> byKind;

  List<String> of(ExpenseKind kind) => byKind[kind] ?? const [];

  ExpenseCategories copyWithKind(ExpenseKind kind, List<String> list) =>
      ExpenseCategories({...byKind, kind: List.unmodifiable(list)});

  Map<String, Object?> toJson() => {
    for (final e in byKind.entries) e.key.name: e.value,
  };

  static ExpenseCategories fromJson(Map<String, Object?> json) =>
      ExpenseCategories({
        for (final k in ExpenseKind.values)
          k: [
            for (final v in (json[k.name] as List<Object?>? ?? const []))
              if (v is String && v.trim().isNotEmpty) v,
          ],
      });

  static const defaults = ExpenseCategories(_defaultCategories);
}

/// Bitta bo'lim sozlamasi: ko'rinadigan nom va faolligi.
@immutable
class DepartmentSetting {
  const DepartmentSetting({
    required this.stage,
    required this.name,
    this.isActive = true,
  });

  final Stage stage;
  final String name;
  final bool isActive;

  /// Bichuv doim birinchi, Upakovka doim oxirgi: o'chirib bo'lmaydi.
  bool get isFixed => stage == Stage.bichuv || stage == Stage.upakovka;

  DepartmentSetting copyWith({String? name, bool? isActive}) =>
      DepartmentSetting(
        stage: stage,
        name: name ?? this.name,
        isActive: isActive ?? this.isActive,
      );

  Map<String, Object?> toJson() => {
    'stage': stage.api,
    'name': name,
    'active': isActive,
  };
}

List<DepartmentSetting> _defaultDepartments() => [
  for (final s in Stage.values) DepartmentSetting(stage: s, name: s.title),
];

List<DepartmentSetting> _parseDepartments(Object? raw) {
  if (raw is! List || raw.isEmpty) return _defaultDepartments();
  final list = [for (final e in raw) (e as Map).cast<String, Object?>()];
  final byStage = <Stage, DepartmentSetting>{};
  for (final m in list) {
    final s = Stage.tryParse(m['stage'] as String?);
    if (s == null) continue;
    byStage[s] = DepartmentSetting(
      stage: s,
      name: (m['name'] as String?) ?? s.title,
      isActive: (m['active'] as bool?) ?? true,
    );
  }
  // Tartib saqlanadi; yangi bosqich bo'lsa oxiriga (Upakovkadan oldin).
  final ordered = [
    for (final m in list) ?byStage[Stage.tryParse(m['stage'] as String?)],
  ];
  for (final s in Stage.values) {
    if (!byStage.containsKey(s)) {
      ordered.insert(
        ordered.length - (ordered.isNotEmpty ? 1 : 0),
        DepartmentSetting(stage: s, name: s.title),
      );
    }
  }
  return ordered;
}

/// Xarajat kategoriyalari.
class ExpenseCategoriesNotifier extends AsyncNotifier<ExpenseCategories> {
  @override
  Future<ExpenseCategories> build() async {
    final docs = ref.read(sharedDocsProvider);
    final value = await docs.load(
      _doc,
      legacy: docs.legacyKey('ref_expense_categories'),
    );
    return value is Map
        ? ExpenseCategories.fromJson(value.cast<String, Object?>())
        : ExpenseCategories.defaults;
  }

  static final _doc = docRef('expense_categories');

  Future<void> _set(ExpenseCategories c) async {
    try {
      await ref.read(sharedDocsProvider).save(_doc, c.toJson());
      state = AsyncData(c);
    } on Object {
      ref.invalidateSelf();
      rethrow;
    }
  }

  Future<void> add(ExpenseKind kind, String name) async {
    final c = state.value ?? ExpenseCategories.defaults;
    final n = name.trim();
    if (n.isEmpty || c.of(kind).contains(n)) return;
    await _set(c.copyWithKind(kind, [...c.of(kind), n]));
  }

  Future<void> rename(ExpenseKind kind, String from, String to) async {
    final c = state.value ?? ExpenseCategories.defaults;
    final n = to.trim();
    if (n.isEmpty) return;
    await _set(
      c.copyWithKind(kind, [for (final x in c.of(kind)) x == from ? n : x]),
    );
  }

  Future<void> remove(ExpenseKind kind, String name) async {
    final c = state.value ?? ExpenseCategories.defaults;
    await _set(
      c.copyWithKind(kind, [
        for (final x in c.of(kind))
          if (x != name) x,
      ]),
    );
  }
}

final expenseCategoriesProvider =
    AsyncNotifierProvider<ExpenseCategoriesNotifier, ExpenseCategories>(
      ExpenseCategoriesNotifier.new,
    );

/// Bo'limlar sozlamasi: nom, tartib, faollik.
class DepartmentsNotifier extends AsyncNotifier<List<DepartmentSetting>> {
  @override
  Future<List<DepartmentSetting>> build() async {
    final docs = ref.read(sharedDocsProvider);
    return _parseDepartments(
      await docs.load(_doc, legacy: docs.legacyKey('ref_departments')),
    );
  }

  static final _doc = docRef('departments');

  Future<void> _set(List<DepartmentSetting> list) async {
    try {
      await ref.read(sharedDocsProvider).save(_doc, [
        for (final d in list) d.toJson(),
      ]);
      state = AsyncData(List.unmodifiable(list));
    } on Object {
      ref.invalidateSelf();
      rethrow;
    }
  }

  Future<void> rename(Stage stage, String name) async {
    final n = name.trim();
    if (n.isEmpty) return;
    await _set([
      for (final d in state.value ?? _defaultDepartments())
        d.stage == stage ? d.copyWith(name: n) : d,
    ]);
  }

  /// Bichuv va Upakovkani nofaol qilib bo'lmaydi.
  Future<void> setActive(Stage stage, bool active) async {
    await _set([
      for (final d in state.value ?? _defaultDepartments())
        d.stage == stage && !d.isFixed ? d.copyWith(isActive: active) : d,
    ]);
  }

  /// O'rtadagi bo'limni bir pog'ona yuqoriga/pastga suradi. Birinchi
  /// (Bichuv) va oxirgi (Upakovka) joyidan qo'zg'almaydi.
  Future<void> move(Stage stage, int delta) async {
    final list = [...?state.value];
    final i = list.indexWhere((d) => d.stage == stage);
    final j = i + delta;
    if (i <= 0 || i >= list.length - 1 || j <= 0 || j >= list.length - 1) {
      return;
    }
    final d = list.removeAt(i);
    list.insert(j, d);
    await _set(list);
  }
}

final departmentsProvider =
    AsyncNotifierProvider<DepartmentsNotifier, List<DepartmentSetting>>(
      DepartmentsNotifier.new,
    );
