import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sync/sync_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../../data/local/database.dart';
import '../../../data/local/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';

/// Navbatdagi amalning tushunarli nomi: "Сотув · Қўшиш".
String outboxTitle(AppL10n l, OutboxData op) {
  final p = op.path;
  final what = p.startsWith('/ish-yozuvlari')
      ? l.workEntry
      : p.startsWith('/sotuvlar')
      ? l.sales
      : p.startsWith('/xarajatlar')
      ? l.purchases
      : p.startsWith('/ombor/mato-kirim')
      ? l.fabricReceived
      : p.startsWith('/ombor/qaytdi')
      ? l.fabricReturned
      : p.startsWith('/ombor/bichuvga')
      ? l.toCutting
      : p.startsWith('/ombor/brak')
      ? l.defectWrite
      : p;
  final how = switch (op.method.toUpperCase()) {
    'POST' => l.add,
    'PUT' || 'PATCH' => l.edit,
    'DELETE' => l.delete,
    _ => op.method,
  };
  return '$what · $how';
}

class OutboxScreen extends ConsumerStatefulWidget {
  const OutboxScreen({super.key});

  @override
  ConsumerState<OutboxScreen> createState() => _OutboxScreenState();
}

class _OutboxScreenState extends ConsumerState<OutboxScreen> {
  // Har qayta chizishda yangi so'rov ochilmasin.
  late final Stream<List<OutboxData>> rows = ref
      .read(databaseProvider)
      .watchOutbox();

  /// "Qayta urinish" bosilib, yuborish davom etmoqda.
  bool _sending = false;

  /// Hammasini qayta yuborish: rad etilganlar ham navbatga qaytariladi
  /// (har qatordagi "Qayta urinish" bilan bir xil), so'ng yuboriladi.
  Future<void> _sendAll(List<OutboxData> items) async {
    setState(() => _sending = true);
    try {
      final db = ref.read(databaseProvider);
      for (final op in items.where((o) => o.status == 'rad_etildi')) {
        await db.requeueOp(op.opId);
      }
      await ref.read(syncProvider.notifier).requestSync();
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _onAction(OutboxData op, String value) async {
    final l = context.l10n;
    final db = ref.read(databaseProvider);
    if (value == 'retry') {
      await db.requeueOp(op.opId);
      await ref.read(syncProvider.notifier).requestSync();
      if (mounted) context.toast(l.queued);
    } else if (value == 'delete') {
      final ok = await confirmDialog(
        context,
        l.deleteQuestion,
        confirmLabel: l.delete,
      );
      if (ok) await db.removeOp(op.opId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sync = ref.watch(syncProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.unsent),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          iconSize: AppIcon.xl,
          icon: const Icon(CupertinoIcons.back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: StreamBuilder<List<OutboxData>>(
            stream: rows,
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const LoadingState();
              final items = snapshot.data!;
              if (items.isEmpty) {
                return EmptyState(
                  icon: CupertinoIcons.checkmark_circle,
                  message: l.outboxEmpty,
                );
              }
              final rejected = items
                  .where((o) => o.status == 'rad_etildi')
                  .length;
              return Column(
                children: [
                  Expanded(
                    // Pastki tizim chekkasini tugma o'zi hisobga oladi.
                    child: MediaQuery.removePadding(
                      context: context,
                      removeBottom: true,
                      child: PageList(
                        onRefresh: () =>
                            ref.read(syncProvider.notifier).requestSync(),
                        children: [
                          _StatusCard(
                            count: items.length,
                            rejected: rejected,
                            online: sync.online,
                          ),
                          GroupSection(
                            children: [
                              for (final op in items)
                                _OpRow(
                                  op: op,
                                  onSelected: (v) => _onAction(op, v),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Asosiy amal pastda, bosh barmoq yetadigan joyda.
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.lg,
                        AppSpace.sm,
                        AppSpace.lg,
                        AppSpace.lg,
                      ),
                      child: AppButton(
                        label: l.retry,
                        icon: CupertinoIcons.arrow_clockwise,
                        busy: _sending,
                        onPressed: sync.online ? () => _sendAll(items) : null,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Yuqoridagi holat: nechta yozuv yuborilmagan va nega (internet yo'q yoki
/// server qabul qilmagan).
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.count,
    required this.rejected,
    required this.online,
  });
  final int count;
  final int rejected;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    return SectionCard(
      child: Row(
        children: [
          IconBadge(
            icon: !online
                ? CupertinoIcons.wifi_slash
                : rejected > 0
                ? CupertinoIcons.exclamationmark_triangle_fill
                : CupertinoIcons.cloud_upload,
            color: !online
                ? AppColors.gray
                : rejected > 0
                ? AppColors.red
                : AppColors.orange,
            size: kMinTap,
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.entriesCount(count),
                  style: TextStyle(
                    fontSize: AppFont.titleLarge,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  !online
                      ? l.errNetwork
                      : rejected > 0
                      ? l.outboxRejectedHint(rejected)
                      : l.outboxOnlineHint,
                  style: TextStyle(fontSize: AppFont.label, color: p.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Navbatdagi bitta amal: nima (sarlavha), holati yoki server xatosi,
/// qachon yozilgani va "…" menyusi (qayta urinish / o'chirish).
class _OpRow extends StatelessWidget {
  const _OpRow({required this.op, required this.onSelected});
  final OutboxData op;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final rejected = op.status == 'rad_etildi';
    final at = DateTime.fromMillisecondsSinceEpoch(op.createdAt);
    final when =
        '${shortDate(at)}  ${at.hour.toString().padLeft(2, '0')}:'
        '${at.minute.toString().padLeft(2, '0')}';
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.lg),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.md,
          AppSpace.xs,
          AppSpace.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(
              icon: rejected
                  ? CupertinoIcons.exclamationmark_triangle_fill
                  : CupertinoIcons.cloud_upload,
              color: rejected ? AppColors.red : AppColors.orange,
              size: AppIcon.xl + AppSpace.xs,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    outboxTitle(l, op),
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      fontWeight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                  if (rejected)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.xxs),
                      child: Text(
                        op.error?.isNotEmpty == true ? op.error! : l.retry,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFont.label,
                          color: p.danger,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xxs),
                    child: Text(
                      when,
                      style: TextStyle(
                        fontSize: AppFont.caption,
                        color: p.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: l.more,
              iconSize: AppIcon.lg,
              icon: Icon(CupertinoIcons.ellipsis_circle, color: p.accent),
              onSelected: onSelected,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'retry',
                  height: kMinTap,
                  child: Text(
                    l.retry,
                    style: const TextStyle(fontSize: AppFont.body),
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  height: kMinTap,
                  child: Text(
                    l.delete,
                    style: TextStyle(fontSize: AppFont.body, color: p.danger),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
