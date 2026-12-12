import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../data/audit_repository.dart';
import '../domain/audit_models.dart';
import '../../../core/theme/tokens.dart';

/// "O'zgarishlar tarixi": kim, nima qildi, qachon (yangilari birinchi).
class AuditScreen extends ConsumerStatefulWidget {
  const AuditScreen({super.key});

  @override
  ConsumerState<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends ConsumerState<AuditScreen> {
  bool _loadingMore = false;

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    Object? error;
    try {
      await ref.read(auditLogProvider.notifier).loadMore();
    } catch (e) {
      error = e;
    }
    if (!mounted) return;
    setState(() => _loadingMore = false);
    if (error != null) context.toastError(error);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppShell(
      title: l.auditLog,
      activePath: Routes.audit,
      child: AsyncValueView(
        value: ref.watch(auditLogProvider),
        onRetry: () => ref.invalidate(auditLogProvider),
        builder: (page) {
          final byDay = <DateTime, List<AuditEntry>>{};
          for (final e in page.items) {
            byDay
                .putIfAbsent(
                  DateTime(e.at.year, e.at.month, e.at.day),
                  () => [],
                )
                .add(e);
          }
          return PageList(
            onRefresh: () => ref.invalidate(auditLogProvider),
            children: [
              if (byDay.isEmpty) const _AuditEmpty(),
              for (final MapEntry(key: day, value: rows) in byDay.entries)
                GroupSection(
                  title: dayHeading(context, day),
                  children: [for (final e in rows) _AuditRow(e)],
                ),
              if (page.hasMore)
                AppButton(
                  label: l.loadMore,
                  icon: CupertinoIcons.arrow_down,
                  busy: _loadingMore,
                  onPressed: _loadMore,
                ),
            ],
          );
        },
      ),
    );
  }
}

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String _who(BuildContext c, AuditEntry e) =>
    e.fio == null || e.fio!.trim().isEmpty ? '—' : c.tr(e.fio!);

String _actionLabel(BuildContext c, String amal) {
  final l = c.l10n;
  return switch (amal) {
    'qoshish' => l.auditAdded,
    'ozgartirish' => l.auditChanged,
    'ochirish' => l.auditDeleted,
    'kirish' => l.auditLogin,
    'kirish_xato' => l.auditLoginFailed,
    'chiqish' => l.auditLogout,
    'eksport' => l.auditExport,
    'tolov' => l.auditPayment,
    _ => c.tr(amal),
  };
}

/// Server jadval nomi → odam tushunadigan nom (noma'lumi o'zicha).
String? _tableLabel(BuildContext c, String? jadval) {
  if (jadval == null || jadval.isEmpty) return null;
  final l = c.l10n;
  return switch (jadval) {
    'ish_yozuvlari' => l.workWriteTitle,
    'sotuvlar' => l.salesReport,
    'modellar' => l.model,
    'mahsulot_turlari' => l.itemType,
    'ranglar' => l.color,
    'razmerlar' => l.size,
    'mijozlar' => l.customers,
    'foydalanuvchilar' => l.staff,
    'bolimlar' => l.department,
    'buyurtmalar' => l.orders,
    'matolar' => l.fabricReport,
    'ishbay_narxlar' => l.pieceRates,
    _ => c.tr(jadval),
  };
}

(IconData, Color) _actionIcon(String amal) => switch (amal) {
  'qoshish' => (CupertinoIcons.plus, AppColors.green),
  'ozgartirish' => (CupertinoIcons.pencil, AppColors.orange),
  'ochirish' => (CupertinoIcons.trash, AppColors.red),
  'kirish' => (CupertinoIcons.person_fill, AppColors.blue),
  'kirish_xato' => (
    CupertinoIcons.exclamationmark_triangle_fill,
    AppColors.red,
  ),
  'chiqish' => (CupertinoIcons.square_arrow_right, AppColors.gray),
  'eksport' => (CupertinoIcons.doc_text_fill, AppColors.teal),
  'tolov' => (CupertinoIcons.money_dollar, AppColors.indigo),
  _ => (CupertinoIcons.clock, AppColors.gray),
};

class _AuditRow extends StatelessWidget {
  const _AuditRow(this.entry);
  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _actionIcon(entry.action);
    return GroupRow(
      icon: icon,
      iconColor: color,
      title: _who(context, entry),
      subtitle: [
        _actionLabel(context, entry.action),
        ?_tableLabel(context, entry.table),
      ].join(' · '),
      value: _hm(entry.at),
      onTap: entry.hasValues ? () => _showDetails(context, entry) : null,
    );
  }
}

Future<void> _showDetails(BuildContext context, AuditEntry e) {
  final l = context.l10n;
  final keys = e.changedKeys;
  final table = _tableLabel(context, e.table);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            0,
            AppSpace.lg,
            AppSpace.xl,
          ),
          children: [
            Text(
              '${_who(ctx, e)} ${_actionLabel(ctx, e.action)}',
              style: TextStyle(
                fontSize: AppFont.titleLarge,
                fontWeight: FontWeight.w700,
                color: ctx.appPalette.text,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              [?table, '${dayHeading(ctx, e.at)}, ${_hm(e.at)}'].join(' · '),
              style: TextStyle(
                fontSize: AppFont.body,
                color: ctx.appPalette.muted,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            if (keys.isEmpty)
              Text(
                l.noData,
                style: TextStyle(
                  fontSize: AppFont.body,
                  color: ctx.appPalette.muted,
                ),
              ),
            if (keys.isNotEmpty && e.before != null)
              _ValuesCard(title: l.auditBefore, keys: keys, values: e.before!),
            if (keys.isNotEmpty && e.before != null && e.after != null)
              const SizedBox(height: AppSpace.md),
            if (keys.isNotEmpty && e.after != null)
              _ValuesCard(title: l.auditAfter, keys: keys, values: e.after!),
          ],
        ),
      ),
    ),
  );
}

/// "kalit: qiymat" qatorlari.
class _ValuesCard extends StatelessWidget {
  const _ValuesCard({
    required this.title,
    required this.keys,
    required this.values,
  });
  final String title;
  final List<String> keys;
  final Map<String, dynamic> values;

  String _value(BuildContext c, Object? v) => switch (v) {
    null => '—',
    bool b => b ? c.l10n.yes : c.l10n.no,
    num n => fmtNum(n),
    String s => c.tr(s),
    _ => c.tr(v.toString()),
  };

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface2,
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            for (final k in keys)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${context.tr(k.replaceAll('_', ' '))}: ',
                        style: TextStyle(color: context.appPalette.muted),
                      ),
                      TextSpan(
                        text: _value(context, values[k]),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: AppFont.bodyLarge,
                    color: context.appPalette.text,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _AuditEmpty extends StatelessWidget {
  const _AuditEmpty();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpace.xxl),
    child: Column(
      children: [
        Icon(CupertinoIcons.clock, size: 48, color: context.appPalette.chevron),
        const SizedBox(height: AppSpace.md),
        Text(
          context.l10n.auditEmpty,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppFont.bodyLarge,
            color: context.appPalette.muted,
          ),
        ),
      ],
    ),
  );
}
