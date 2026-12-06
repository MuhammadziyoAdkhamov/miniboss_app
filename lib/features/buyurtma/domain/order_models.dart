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
  });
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
