/// "Bo'limlar va ma'lumotnomalar" (TZ 2-versiya, 14-ekran) ma'lumotlari.
///
/// DEMO: serverda hali yo'q (kategoriyalar, bo'limlar sozlamasi). Qurilmada
/// saqlanadi; backend qo'shgach shu provayderlar API ga ulanadi.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/domain/stage.dart';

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

/// Bitta bo'lim sozlamasi (demo): ko'rinadigan nom va faolligi.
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

/// Qurilmadagi saqlash joyi (flutter_secure_storage, JSON).
class ReferenceStorage {
  ReferenceStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _categoriesKey = 'ref_expense_categories';
  static const _departmentsKey = 'ref_departments';

  final FlutterSecureStorage _storage;

  Future<ExpenseCategories> loadCategories() async {
    try {
      final raw = await _storage.read(key: _categoriesKey);
      if (raw == null) return ExpenseCategories.defaults;
      return ExpenseCategories.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } on Object catch (e) {
      debugPrint("Kategoriyalarni o'qib bo'lmadi: $e");
      return ExpenseCategories.defaults;
    }
  }

  Future<void> saveCategories(ExpenseCategories c) =>
      _storage.write(key: _categoriesKey, value: jsonEncode(c.toJson()));

  Future<List<DepartmentSetting>> loadDepartments() async {
    try {
      final raw = await _storage.read(key: _departmentsKey);
      if (raw == null) return _defaultDepartments();
      final list = (jsonDecode(raw) as List).cast<Map<String, Object?>>();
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
    } on Object catch (e) {
      debugPrint("Bo'limlarni o'qib bo'lmadi: $e");
      return _defaultDepartments();
    }
  }

  Future<void> saveDepartments(List<DepartmentSetting> list) => _storage.write(
    key: _departmentsKey,
    value: jsonEncode([for (final d in list) d.toJson()]),
  );
}

final referenceStorageProvider = Provider<ReferenceStorage>(
  (ref) => ReferenceStorage(),
);

/// Xarajat kategoriyalari (demo, qurilmada).
class ExpenseCategoriesNotifier extends AsyncNotifier<ExpenseCategories> {
  @override
  Future<ExpenseCategories> build() =>
      ref.read(referenceStorageProvider).loadCategories();

  Future<void> _set(ExpenseCategories c) async {
    state = AsyncData(c);
    await ref.read(referenceStorageProvider).saveCategories(c);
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

/// Bo'limlar sozlamasi (demo, qurilmada): nom, tartib, faollik.
class DepartmentsNotifier extends AsyncNotifier<List<DepartmentSetting>> {
  @override
  Future<List<DepartmentSetting>> build() =>
      ref.read(referenceStorageProvider).loadDepartments();

  Future<void> _set(List<DepartmentSetting> list) async {
    state = AsyncData(List.unmodifiable(list));
    await ref.read(referenceStorageProvider).saveDepartments(list);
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
