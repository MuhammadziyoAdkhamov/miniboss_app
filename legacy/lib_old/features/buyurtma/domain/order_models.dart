enum OrderStatus { yangi, jarayonda, tugadi, bekor }

class OrderLine {
  const OrderLine({
    required this.typeId,
    this.colorId,
    this.sizeId,
    required this.plan,
    required this.ready,
  });
  final int typeId;
  final int? colorId;
  final int? sizeId;
  final int plan;
  final int ready;
  double get percent => plan == 0 ? 0 : ready * 100 / plan;
}

class Order {
  const Order({
    required this.id,
    required this.modelId,
    this.customerName,
    required this.plan,
    required this.ready,
    required this.sold,
    this.deadline,
    required this.status,
    this.note,
    this.lines = const [],
    this.branchId,
  });

  /// Zakaz qaysi filialga (serverda `filial_id`).
  final int? branchId;
  final int id;
  final int modelId;
  final String? customerName;
  final int plan;
  final int ready;
  final int sold;
  final DateTime? deadline;
  final OrderStatus status;
  final String? note;
  final List<OrderLine> lines;

  double get percent => plan == 0 ? 0 : ready * 100 / plan;
  bool isOverdue(DateTime today) =>
      deadline != null &&
      deadline!.isBefore(today) &&
      (status == OrderStatus.yangi || status == OrderStatus.jarayonda);
}

/// [modelId] uchun faol (yangi/jarayonda) zakazlar, muddati yaqini birinchi.
List<Order> activeOrdersFor(List<Order> all, int modelId) =>
    [
      for (final o in all)
        if (o.modelId == modelId &&
            (o.status == OrderStatus.yangi ||
                o.status == OrderStatus.jarayonda))
          o,
    ]..sort((a, b) {
      final x = a.deadline, y = b.deadline;
      if (x == null || y == null) return x == null ? (y == null ? 0 : 1) : -1;
      return x.compareTo(y);
    });
