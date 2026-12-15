import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database_provider.dart';
import '../sync/sync_tables.dart';

class ModelItem {
  const ModelItem({
    required this.id,
    required this.nomi,
    required this.faol,
    this.rasmUrl,
    this.rasmKichikUrl,
  });
  final int id;
  final String nomi;
  final bool faol;
  final String? rasmUrl;
  final String? rasmKichikUrl;

  factory ModelItem.fromJson(Map<String, dynamic> j) => ModelItem(
    id: j['id'] is int
        ? j['id'] as int
        : int.tryParse(j['id']?.toString() ?? '') ?? 0,
    nomi: j['nomi']?.toString() ?? '',
    faol: j['faol'] != false,
    rasmUrl: j['rasm_url']?.toString(),
    rasmKichikUrl: j['rasm_kichik_url']?.toString(),
  );
}

class ProductType {
  const ProductType({required this.id, required this.nomi, required this.faol});
  final int id;
  final String nomi;
  final bool faol;

  factory ProductType.fromJson(Map<String, dynamic> j) => ProductType(
    id: j['id'] is int
        ? j['id'] as int
        : int.tryParse(j['id']?.toString() ?? '') ?? 0,
    nomi: j['nomi']?.toString() ?? '',
    faol: j['faol'] != false,
  );
}

class ColorItem {
  const ColorItem({
    required this.id,
    required this.nomi,
    required this.hexKod,
    required this.faol,
  });
  final int id;
  final String nomi;
  final String? hexKod;
  final bool faol;

  factory ColorItem.fromJson(Map<String, dynamic> j) => ColorItem(
    id: j['id'] is int
        ? j['id'] as int
        : int.tryParse(j['id']?.toString() ?? '') ?? 0,
    nomi: j['nomi']?.toString() ?? '',
    hexKod: j['hex_kod']?.toString(),
    faol: j['faol'] != false,
  );
}

class SizeItem {
  const SizeItem({
    required this.id,
    required this.nomi,
    required this.tartib,
    required this.faol,
  });
  final int id;
  final String nomi;
  final int tartib;
  final bool faol;

  factory SizeItem.fromJson(Map<String, dynamic> j) => SizeItem(
    id: j['id'] is int
        ? j['id'] as int
        : int.tryParse(j['id']?.toString() ?? '') ?? 0,
    nomi: j['nomi']?.toString() ?? '',
    tartib: j['tartib'] is int
        ? j['tartib'] as int
        : int.tryParse(j['tartib']?.toString() ?? '') ?? 0,
    faol: j['faol'] != false,
  );
}

final referenceModelsProvider = StreamProvider<List<ModelItem>>(
  (ref) => ref
      .watch(databaseProvider)
      .watchTable(SyncTable.models)
      .map(
        (rows) =>
            rows
                .map(
                  (r) => ModelItem.fromJson(
                    jsonDecode(r.json) as Map<String, dynamic>,
                  ),
                )
                .where((m) => m.faol)
                .toList()
              ..sort((a, b) => a.nomi.compareTo(b.nomi)),
      ),
);

final referenceProductTypesProvider = StreamProvider<List<ProductType>>(
  (ref) => ref
      .watch(databaseProvider)
      .watchTable(SyncTable.productTypes)
      .map(
        (rows) =>
            rows
                .map(
                  (r) => ProductType.fromJson(
                    jsonDecode(r.json) as Map<String, dynamic>,
                  ),
                )
                .where((t) => t.faol)
                .toList()
              ..sort((a, b) => a.nomi.compareTo(b.nomi)),
      ),
);

final referenceColorsProvider = StreamProvider<List<ColorItem>>(
  (ref) => ref
      .watch(databaseProvider)
      .watchTable(SyncTable.colors)
      .map(
        (rows) =>
            rows
                .map(
                  (r) => ColorItem.fromJson(
                    jsonDecode(r.json) as Map<String, dynamic>,
                  ),
                )
                .where((c) => c.faol)
                .toList()
              ..sort((a, b) => a.nomi.compareTo(b.nomi)),
      ),
);

final referenceSizesProvider = StreamProvider<List<SizeItem>>(
  (ref) => ref
      .watch(databaseProvider)
      .watchTable(SyncTable.sizes)
      .map(
        (rows) =>
            rows
                .map(
                  (r) => SizeItem.fromJson(
                    jsonDecode(r.json) as Map<String, dynamic>,
                  ),
                )
                .where((s) => s.faol)
                .toList()
              ..sort((a, b) => a.tartib.compareTo(b.tartib)),
      ),
);
