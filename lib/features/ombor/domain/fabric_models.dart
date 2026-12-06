import 'package:decimal/decimal.dart';

class Fabric {
  const Fabric({
    required this.id,
    required this.name,
    required this.unit,
    required this.stock,
  });
  final int id;
  final String name;
  final String unit;
  final Decimal stock;
}

enum FabricAction { receive, toCutting, defect }
