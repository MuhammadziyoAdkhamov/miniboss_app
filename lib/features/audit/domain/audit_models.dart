import '../../../core/network/api_mode.dart';
import '../../../core/utils/format.dart';

/// Audit jurnalidagi bitta yozuv (`GET /audit-jurnali` → AuditOut).
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.action,
    required this.at,
    this.fio,
    this.table,
    this.before,
    this.after,
  });

  factory AuditEntry.fromJson(Map<String, dynamic> j) => AuditEntry(
    id: asInt(j['id']) ?? 0,
    fio: j['fio']?.toString(),
    action: j['amal']?.toString() ?? '',
    table: j['jadval']?.toString(),
    before: _values(j['eski_qiymat']),
    after: _values(j['yangi_qiymat']),
    at: parseUtc(j['yaratilgan'].toString()),
  );

  final int id;
  final String? fio;

  /// AuditAmal: qoshish, ozgartirish, ochirish, kirish, kirish_xato, chiqish,
  /// eksport, tolov.
  final String action;
  final String? table;
  final Map<String, dynamic>? before;
  final Map<String, dynamic>? after;

  /// Mahalliy vaqt (server UTC beradi).
  final DateTime at;

  bool get hasValues => before != null || after != null;

  /// Ikkalasi ham bo'lsa — faqat o'zgargan kalitlar, aks holda borining hammasi.
  List<String> get changedKeys {
    final b = before;
    final a = after;
    if (b != null && a != null) {
      return [
        for (final k in {...b.keys, ...a.keys})
          if ('${b[k]}' != '${a[k]}') k,
      ];
    }
    return (b ?? a)?.keys.toList() ?? const [];
  }
}

Map<String, dynamic>? _values(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

/// Audit ro'yxatining yuklangan qismi (yangilari birinchi).
class AuditPage {
  const AuditPage(this.items, {required this.hasMore});
  final List<AuditEntry> items;

  /// Oxirgi so'rov to'liq keldi — eskiroq yozuvlar bo'lishi mumkin.
  final bool hasMore;
}
