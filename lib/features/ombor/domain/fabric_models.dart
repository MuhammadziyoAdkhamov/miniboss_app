import 'package:decimal/decimal.dart';

class Fabric {
  const Fabric({
    required this.id,
    required this.name,
    required this.unit,
    required this.stock,
    this.colorId,
  });
  final int id;
  final String name;
  final String unit;
  final Decimal stock;

  /// /ombor/mato-qoldigi `rang_id` (bo'lmasligi mumkin).
  final int? colorId;
}

enum FabricAction { receive, toCutting, defect }
