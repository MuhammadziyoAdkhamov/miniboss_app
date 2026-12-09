import 'package:decimal/decimal.dart';

class Fabric {
  const Fabric({
    required this.id,
    required this.name,
    required this.unit,
    required this.stock,
    this.colorId,
    this.branchId,
    this.received,
    this.toCutting,
    this.defect,
  });

  /// Balans (server /ombor/mato-qoldigi): kelgan (qaytgani ham), bichuvga
  /// berilgan, brak. Qoldiq = kelgan − bichuvga − brak ± tuzatish.
  final Decimal? received;
  final Decimal? toCutting;
  final Decimal? defect;
  final int id;
  final String name;
  final String unit;
  final Decimal stock;

  /// /ombor/mato-qoldigi `rang_id` (bo'lmasligi mumkin).
  final int? colorId;

  /// Filial: server `filial_id` bermaydi — nomdagi "[N]" belgisidan olinadi.
  /// null — umumiy (eski) mato.
  final int? branchId;
}

final _branchTag = RegExp(r'\s*\[(\d+)\]\s*$');

/// "Хлопок [2]" → ("Хлопок", 2).
(String, int?) splitBranchTag(String raw) {
  final m = _branchTag.firstMatch(raw);
  if (m == null) return (raw, null);
  return (raw.substring(0, m.start), int.parse(m.group(1)!));
}

enum FabricAction {
  receive,
  toCutting,
  defect,

  /// Bichuvdan ortib qolgan mato omborga qaytdi (qoldiqqa qo'shiladi).
  returned;

  /// Qoldiqqa qo'shiladimi (kirim yoki qaytish).
  bool get incoming => this == receive || this == returned;
}
