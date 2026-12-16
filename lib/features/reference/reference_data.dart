/// Xarajat turlari va kategoriyalari (TZ 2-versiya, 8-band).
///
/// Serverda saqlanadi (`/shared/...`), hamma telefonda bir xil.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
