/// Server sahifali javobi: `{ "items": [...], "total": N }`.
class PageOut<T> {
  const PageOut({required this.items, required this.total});

  factory PageOut.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromItem,
  ) {
    final raw = (json['items'] as List<dynamic>?) ?? const [];
    return PageOut(
      items: [for (final e in raw) fromItem(e as Map<String, dynamic>)],
      total: (json['total'] as num?)?.toInt() ?? raw.length,
    );
  }

  final List<T> items;
  final int total;
}
