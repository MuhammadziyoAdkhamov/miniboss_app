import 'dart:ui';

import 'package:decimal/decimal.dart';

class CatalogItem {
  const CatalogItem(
    this.id,
    this.name, {
    this.color,
    this.rate,
    this.photo,
    this.photoFull,
    this.branchId,
  });
  final int id;
  final String name;
  final Color? color;

  /// Model qaysi filialniki (serverda `filial_id`); null — hamma filialga umumiy.
  final int? branchId;

  /// Model rasmi (bichuv markeri): serverda `/rasmlar/...` yo'li (kichik nusxa), demo'da fayl.
  final String? photo;

  /// To'liq o'lchamdagi rasm (kattalashtirib ko'rish uchun); yo'q bo'lsa [photo].
  final String? photoFull;

  /// Model uchun 1 dona ish haqi (so'm).
  final Decimal? rate;
}

class Catalog {
  const Catalog({
    required this.models,
    required this.types,
    required this.colors,
    required this.sizes,
  });
  final List<CatalogItem> models;
  final List<CatalogItem> types;
  final List<CatalogItem> colors;
  final List<CatalogItem> sizes;

  static String _n(List<CatalogItem> l, int? id) {
    if (id == null) return '';
    for (final i in l) {
      if (i.id == id) return i.name;
    }
    return '';
  }

  String model(int? id) {
    final name = _n(models, id);
    return name.isNotEmpty ? name : (id?.toString() ?? '');
  }

  Decimal? rate(int modelId) =>
      models.where((m) => m.id == modelId).firstOrNull?.rate;
  Color? colorValue(int? id) =>
      colors.where((c) => c.id == id).firstOrNull?.color;
  String type(int? id) => _n(types, id);
  String color(int? id) => _n(colors, id);
  String size(int? id) => _n(sizes, id);

  String describe(int? modelId, int? typeId, int? colorId, int? sizeId) {
    final head = [
      model(modelId),
      type(typeId),
      color(colorId),
    ].where((e) => e.isNotEmpty).join(' · ');
    final s = size(sizeId);
    return s.isEmpty ? head : '$head $s';
  }
}
