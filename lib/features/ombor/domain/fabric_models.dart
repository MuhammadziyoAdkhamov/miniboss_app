import 'package:decimal/decimal.dart';

class Fabric {
  const Fabric({
    required this.id,
    required this.name,
    required this.unit,
    required this.stock,
    this.colorId,
    this.branchId,
  });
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

enum FabricAction { receive, toCutting, defect }
