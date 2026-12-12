import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sync/sync_controller.dart';
import '../../../core/theme/app_colors.dart';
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sync = ref.watch(syncProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.unsent),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        actions: [
          IconButton(
            tooltip: l.retry,
            onPressed: sync.online
                ? () => ref.read(syncProvider.notifier).requestSync()
                : null,
            icon: const Icon(CupertinoIcons.refresh),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: StreamBuilder<List<OutboxData>>(
            stream: rows,
            builder: (context, snapshot) {
              final items = snapshot.data ?? const [];
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    l.saved,
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      color: context.appPalette.muted,
                    ),
                  ),
                );
              }
              return PageList(
                onRefresh: () => ref.read(syncProvider.notifier).requestSync(),
                children: [
                  SectionCard(
                    title: '${l.unsent} · ${items.length}',
                    child: Column(
                      children: [
                        for (final op in items)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              op.status == 'rad_etildi'
                                  ? CupertinoIcons.exclamationmark_triangle
                                  : CupertinoIcons.cloud_upload,
                              color: op.status == 'rad_etildi'
                                  ? context.appPalette.danger
                                  : context.appPalette.accent,
                            ),
                            title: Text(outboxTitle(l, op)),
                            subtitle: Text(
                              op.status == 'rad_etildi'
                                  ? (op.error?.isNotEmpty == true
                                        ? op.error!
                                        : l.retry)
                                  : (sync.online ? l.queued : l.offline),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                final db = ref.read(databaseProvider);
                                if (value == 'retry') {
                                  await db.requeueOp(op.opId);
                                  await ref
                                      .read(syncProvider.notifier)
                                      .requestSync();
                                } else if (value == 'delete') {
                                  final ok = await confirmDialog(
                                    context,
                                    l.deleteQuestion,
                                    confirmLabel: l.delete,
                                  );
                                  if (ok) await db.removeOp(op.opId);
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'retry',
                                  child: Text(l.retry),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l.delete),
                                ),
                              ],
                            ),
                          ),
                      ],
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
