import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../xodimlar/data/staff_repository.dart';
import '../../xodimlar/domain/staff_models.dart';
import '../data/work_repository.dart';
import '../domain/stock_chain.dart';
import '../domain/work_models.dart';

/// Kichik ombor: Upakovkada turgan molni (model · qism · rang) olib qo'yish.
/// Boshqaruvchi hammasini o'tkazadi — Upakovka 0 ga tushadi. Yozuv bo'limning
/// qabul qiluvchi xodimi nomidan (serverda ishchi majburiy).
class SmallStoreScreen extends ConsumerStatefulWidget {
  const SmallStoreScreen({super.key, required this.department});
  final Department department;

  @override
  ConsumerState<SmallStoreScreen> createState() => _SmallStoreScreenState();
}

class _SmallStoreScreenState extends ConsumerState<SmallStoreScreen> {
  bool _busy = false;

  /// Qabul qiluvchi: bo'limning birinchi ishchisi; yo'q bo'lsa ochiladi.
  Future<int> _receiver() async {
    final repo = ref.read(workRepositoryProvider);
    final d = widget.department;
    final list = await repo.workers(d.id);
    if (list.isNotEmpty) return list.first.id;
    await ref
        .read(staffRepositoryProvider)
        .save(
          StaffMember(
            id: 0,
            fio: 'Кичик омбор',
            phone: '',
            role: Role.tikuvchi,
            departmentId: d.id,
            branch: d.branchId,
          ),
        );
    final again = await repo.workers(d.id);
    return again.first.id;
  }

  /// [lots] ni kichik omborga yozadi (internet bo'lmasa — navbatga).
  Future<void> _put(List<TransferLot> lots) async {
    if (lots.isEmpty) return;
    setState(() => _busy = true);
    var queued = false;
    try {
      final worker = await _receiver();
      final repo = ref.read(workRepositoryProvider);
      for (final lot in lots) {
        try {
          await repo.addEntry(
            WorkDraft(
              workerId: worker,
              departmentId: widget.department.id,
              modelId: lot.modelId,
              typeId: lot.typeId,
              colorId: lot.colorId,
              quantity: lot.left,
            ),
          );
        } on QueuedWrite {
          queued = true;
        }
      }
      ref
        ..invalidate(allEntriesProvider)
        ..invalidate(stockChainProvider);
      if (mounted) {
        context.toast(queued ? context.l10n.queued : context.l10n.saved);
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _putOne(TransferLot lot, String name) async {
    final l = context.l10n;
    final text = await askText(
      context,
      title: name,
      label: l.transferQty,
      initial: '${lot.left}',
      keyboardType: TextInputType.number,
      digitsOnly: true,
    );
    final n = int.tryParse(text ?? '') ?? 0;
    if (!mounted || n <= 0) return;
    if (n > lot.left) {
      context.toast(l.leftPcs(lot.left));
      return;
    }
    await _put([
      (modelId: lot.modelId, typeId: lot.typeId, colorId: lot.colorId, left: n),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final deps = ref.watch(departmentsProvider);
    final entries = ref.watch(allEntriesProvider);
    final catalog = ref.watch(catalogProvider).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(widget.department.baseName)),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AsyncValueView(
        value: entries,
        onRetry: () => ref.invalidate(allEntriesProvider),
        builder: (list) {
          final lots = transferLots(
            deps.value ?? const [],
            list,
            branch: widget.department.branchId,
          );
          final perProduct = <(int, int?), int>{};
          for (final x in lots) {
            final key = (x.modelId, x.colorId);
            if (x.left > (perProduct[key] ?? 0)) perProduct[key] = x.left;
          }
          final total = perProduct.values.fold<int>(0, (a, b) => a + b);
          String nameOf(TransferLot x) => catalog == null
              ? '#${x.modelId}'
              : [
                  context.tr(catalog.model(x.modelId)),
                  context.tr(catalog.type(x.typeId)),
                  if (x.colorId != null) context.tr(catalog.color(x.colorId)),
                ].join(' · ');
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l.inPackagingWaiting(total),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (lots.isEmpty)
                Text(l.nothingToTransfer, style: const TextStyle(fontSize: 17))
              else ...[
                GoldButton(
                  label: l.transferAll,
                  icon: CupertinoIcons.arrow_down_doc,
                  onPressed: _busy
                      ? null
                      : () async {
                          if (await confirmDialog(
                            context,
                            l.transferAllAsk(total),
                          )) {
                            await _put(lots);
                          }
                        },
                ),
                const SizedBox(height: 16),
                GroupSection(
                  title: l.fromPackaging,
                  children: [
                    for (final x in lots)
                      GroupRow(
                        title: nameOf(x),
                        value: l.leftPcs(x.left),
                        onTap: _busy ? null : () => _putOne(x, nameOf(x)),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
