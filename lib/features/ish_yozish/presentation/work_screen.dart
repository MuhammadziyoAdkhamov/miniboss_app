import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show IconButton, OutlinedButton;
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/data/branch_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/router/routes.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../catalog/presentation/models_screen.dart';
import '../../catalog/data/piece_rate_repository.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/work_repository.dart';
import '../domain/work_models.dart';
import 'model_work_card.dart';

class WorkScreen extends ConsumerStatefulWidget {
  const WorkScreen({super.key, this.departmentId, this.initialWorker});
  final int? departmentId;

  /// Ishchi sahifasini to'g'ridan-to'g'ri ochish (test va havolalar uchun).
  final Worker? initialWorker;

  @override
  ConsumerState<WorkScreen> createState() => _WorkScreenState();
}

class _WorkScreenState extends ConsumerState<WorkScreen> {
  int? _dept;
  late Worker? _worker = widget.initialWorker;

  @override
  void initState() {
    super.initState();
    final s = ref.read(authProvider);
    _dept =
        widget.departmentId ?? (s is AuthLoggedIn ? s.user.departmentId : null);
  }

  bool get _isBos {
    final s = ref.read(authProvider);
    return s is AuthLoggedIn && s.user.role.seesMoney;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final departments =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final departmentName = departments
        .where((d) => d.id == _dept)
        .map((d) => d.displayName)
        .firstOrNull;
    return AppShell(
      title: _worker == null
          ? (departmentName == null
                ? l.workWriteTitle
                : context.tr(departmentName))
          : context.tr(_worker!.fio),
      activePath: Routes.work,
      actions: [
        if (_worker != null)
          IconButton(
            tooltip: l.history,
            onPressed: () =>
                context.push(Routes.workerHistory(_worker!.id, _worker!.fio)),
            icon: const Icon(CupertinoIcons.time, size: 26),
          ),
      ],
      onBack: _worker != null
          ? _clear
          : (widget.departmentId == null && _dept != null
                ? () => setState(() => _dept = null)
                : null),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: _worker == null
              ? _pickWorker(context)
              : _WorkerDay(worker: _worker!, showMoney: _isBos),
        ),
      ),
    );
  }

  void _clear() => setState(() => _worker = null);

  /// Katta bosqich ichidagi qo'shimcha bo'limlar ishchilari ham shu yerda:
  /// tikuvda — raspad, chok, averlok; upakovkada — dazmol, piston, chistka,
  /// vishivka, ombor va boshqalar (bo'lim nomi bo'yicha, [stageGroupOf]).
  List<Department> _extraDepartments(List<Department> all) {
    final stages = mainStages(all);
    final kind = stages.entries
        .where((e) => e.value.id == widget.departmentId)
        .firstOrNull
        ?.key;
    if (kind == null) return const [];
    return [
      for (final d in all)
        if (d.id != widget.departmentId && stageGroupOf(d, stages) == kind) d,
    ];
  }

  Widget _deptWorkers(BuildContext context, int dept, {String? title}) {
    final l = context.l10n;
    return AsyncValueView(
      value: ref.watch(workersProvider(dept)),
      onRetry: () => ref.invalidate(workersProvider(dept)),
      builder: (workers) {
        if (workers.isEmpty) {
          return title != null ? const SizedBox.shrink() : const EmptyState();
        }
        final day = ref.watch(departmentDayProvider(dept)).value;
        final done = {
          for (final w in day?.workers ?? const <WorkerDay>[])
            w.worker.id: w.quantity,
        };
        return GroupSection(
          title: title,
          children: [
            for (final w in workers)
              GroupRow(
                title: context.tr(w.fio),
                value: (done[w.id] ?? 0) > 0 ? l.todayPcs(done[w.id]!) : null,
                onTap: () => setState(() => _worker = w),
              ),
          ],
        );
      },
    );
  }

  /// Bo'lim nomini so'raydi: tayyor nomlar (hali yo'qlari) yoki o'z nomi.
  Future<void> _addDepartment(
    BuildContext context,
    List<Department> all,
  ) async {
    final l = context.l10n;
    final presets = [for (final names in missingPresets(all).values) ...names];
    String? name;
    if (presets.isNotEmpty) {
      final picked = await showCupertinoModalPopup<String>(
        context: context,
        builder: (ctx) => CupertinoActionSheet(
          actions: [
            for (final p in presets)
              CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(ctx, p),
                child: Text(ctx.tr(p)),
              ),
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(ctx, ''),
              child: Text(l.otherName),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
        ),
      );
      if (picked == null || !context.mounted) return;
      name = picked.isEmpty ? null : picked;
      if (picked.isEmpty) {
        name = await askText(
          context,
          title: l.addDepartment,
          label: l.departmentName,
        );
      }
    } else {
      name = await askText(
        context,
        title: l.addDepartment,
        label: l.departmentName,
      );
    }
    if (name == null || name.trim().length < 2 || !context.mounted) return;
    final auth = ref.read(authProvider);
    var branchId = auth is AuthLoggedIn ? auth.user.branch : null;
    if (auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin)) {
      try {
        final branches = await ref.read(branchesProvider.future);
        if (!context.mounted || branches.isEmpty) return;
        branchId = await showCupertinoModalPopup<int>(
          context: context,
          builder: (ctx) => CupertinoActionSheet(
            title: Text(ctx.l10n.branchLabel),
            actions: [
              for (final branch in branches)
                CupertinoActionSheetAction(
                  onPressed: () => Navigator.pop(ctx, branch.id),
                  child: Text(branchName(ctx, branch.id, branches)),
                ),
            ],
            cancelButton: CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(ctx),
              child: Text(ctx.l10n.cancel),
            ),
          ),
        );
        if (branchId == null || !context.mounted) return;
      } catch (e) {
        if (context.mounted) context.toastError(e);
        return;
      }
    }
    try {
      await ref
          .read(workRepositoryProvider)
          .createDepartment(name, branchId: branchId);
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  /// Bo'limlar oddiy ro'yxatda (filial bo'yicha bo'limlarga ajratilgan).
  Widget _departmentList(BuildContext context, List<Department> list) {
    final days = ref.watch(allDepartmentDaysProvider).value;
    final totals = {
      for (final d in days ?? const <DepartmentDay>[]) d.department.id: d.total,
    };
    final l = context.l10n;
    final groups = <String?, List<Department>>{};
    for (final d in list) {
      groups.putIfAbsent(d.branchName, () => []).add(d);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(:key, :value) in groups.entries) ...[
          GroupSection(
            title: key == null ? null : context.tr(key),
            children: [
              for (final d in value)
                GroupRow(
                  title: context.tr(d.displayName),
                  value: (totals[d.id] ?? 0) > 0
                      ? l.todayPcs(totals[d.id]!)
                      : null,
                  onTap: () => setState(() => _dept = d.id),
                ),
            ],
          ),
          const SizedBox(height: 22),
        ],
        OutlinedButton.icon(
          onPressed: () => _addDepartment(context, list),
          icon: const Icon(CupertinoIcons.add),
          label: Text(l.addDepartment),
        ),
      ],
    );
  }

  Widget _pickWorker(BuildContext context) {
    final depts = ref.watch(departmentsProvider);
    return PageList(
      children: [
        if (widget.departmentId == null && _dept == null)
          AsyncValueView(
            value: depts,
            onRetry: () => ref.invalidate(departmentsProvider),
            builder: (list) => _departmentList(context, list),
          ),
        if (_dept != null) _deptWorkers(context, _dept!),
        for (final d in _extraDepartments(depts.value ?? const []))
          _deptWorkers(context, d.id, title: context.tr(d.displayName)),
      ],
    );
  }
}

class _WorkerDay extends ConsumerWidget {
  const _WorkerDay({required this.worker, required this.showMoney});
  final Worker worker;
  final bool showMoney;

  WorkerRange get _range {
    final t = tashkentToday();
    return (workerId: worker.id, from: t, to: t);
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(WorkRepository r) f,
  ) async {
    try {
      await f(ref.read(workRepositoryProvider));
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  List<Department> _departments(WidgetRef ref) =>
      ref.read(departmentsProvider).value ?? const <Department>[];

  Department? _dept(List<Department> all) =>
      all.where((d) => d.id == worker.departmentId).firstOrNull;

  Future<bool> _askMissingPieceRates(
    BuildContext context,
    WidgetRef ref,
    Catalog catalog,
    int modelId,
    Department? department,
    List<int> typeIds,
  ) async {
    if (department == null) return true;
    bool allowed;
    try {
      allowed = await ref.read(ratesAllowedProvider.future);
    } on Object {
      // Narx tekshiruvi vaqtincha ishlamasa, ish yozish davom etadi.
      return true;
    }
    if (!allowed || !context.mounted) return true;

    List<PieceRate> rates;
    try {
      rates = await ref.read(pieceRatesProvider(modelId).future);
    } catch (e) {
      if (context.mounted) context.toastError(e);
      return false;
    }
    for (final typeId in typeIds.toSet()) {
      if (rates.any(
        (r) => r.typeId == typeId && r.departmentId == department.id,
      )) {
        continue;
      }
      if (!context.mounted) return false;
      final raw = await askText(
        context,
        title: context.l10n.pieceRateAsk,
        label: '${context.tr(catalog.type(typeId))} · ${context.tr(department.displayName)} · ${context.l10n.som}',
        keyboardType: TextInputType.number,
        digitsOnly: true,
      );
      if (raw == null || raw.trim().isEmpty) continue;
      final price = int.tryParse(raw.trim());
      if (price == null) continue;
      try {
        await setPieceRate(
          ref,
          modelId: modelId,
          typeId: typeId,
          departmentId: department.id,
          price: price,
        );
        rates.add(
          PieceRate(
            typeId: typeId,
            departmentId: department.id,
            price: Decimal.fromInt(price),
          ),
        );
      } catch (e) {
        if (context.mounted) context.toastError(e);
        return false;
      }
    }
    return true;
  }

  /// Bichuv bosqichidagi bo'limda model rasmi ham ko'rsatiladi.
  bool _isCutting(WidgetRef ref) {
    final all = _departments(ref);
    final dept = _dept(all);
    return dept != null &&
        stageGroupOf(dept, mainStages(all)) == StageKind.cutting;
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    Catalog c,
    int modelId,
  ) async {
    final r = await askWorkItem(
      context,
      catalog: c,
      modelId: modelId,
      cutting: _isCutting(ref),
      department: _dept(_departments(ref)),
    );
    if (r == null || !context.mounted) return;
    final department = _dept(_departments(ref));
    final ratesReady = await _askMissingPieceRates(
      context,
      ref,
      c,
      modelId,
      department,
      [r.typeId, ...r.extraTypeIds],
    );
    if (!ratesReady || !context.mounted) return;
    await _run(context, ref, (repo) async {
      WorkDraft draft(int typeId, {CutDetails? cut}) => WorkDraft(
        workerId: worker.id,
        departmentId: worker.departmentId,
        modelId: modelId,
        typeId: typeId,
        colorId: r.colorId,
        quantity: r.quantity,
        note: r.note,
        orderId: r.orderId,
        cut: cut,
      );
      int? id;
      QueuedWrite? queued;
      try {
        id = await repo.addEntry(draft(r.typeId, cut: r.cut));
      } on QueuedWrite catch (q) {
        queued = q;
      }
      // Bichuvda bir nechta qism tanlangan bo'lsa (ishton, kostyum...) — har
      // biriga xuddi shu son va rang. Qavat/mato va marker faqat birinchisida
      // (mato sarfi ikki marta hisoblanmasin).
      for (final t in r.extraTypeIds) {
        try {
          await repo.addEntry(draft(t));
        } on QueuedWrite catch (q) {
          queued ??= q;
        }
      }
      if (queued != null) {
        // Yozuv navbatda, rasmni hozir biriktirib bo'lmaydi (server id yo'q).
        if (r.markerPath != null && context.mounted) {
          context.toast(context.l10n.markerLater);
          return;
        }
        throw queued;
      }
      if (r.markerPath != null && id == null) {
        // Yozuv saqlandi, lekin server id'sini qaytarmadi: rasm biriktirilmadi.
        if (context.mounted) context.toast(context.l10n.markerFailed);
        return;
      }
      if (r.markerPath case final p? when id != null) {
        try {
          await repo.setMarker(id, p);
        } on Object {
          // Yozuv saqlangan: qayta yozib yubormasin, faqat rasmni qo'shsin.
          if (context.mounted) context.toast(context.l10n.markerFailed);
        }
      }
    });
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Catalog c,
    int modelId,
    ColorQty item,
    List<WorkEntry> entries,
  ) async {
    final auth = ref.read(authProvider);
    final entry = entries.where((e) => e.id == item.entryId).firstOrNull;
    if (entry?.pending ?? false) {
      context.toast(context.l10n.queued);
      return;
    }
    if (auth is AuthLoggedIn &&
        auth.user.role == Role.boshqaruvchi &&
        entry != null &&
        entry.writerId != auth.user.id) {
      context.toast(context.l10n.onlyOwnTodayEntry);
      return;
    }
    final r = await askWorkItem(
      context,
      catalog: c,
      modelId: modelId,
      initial: item,
      cutting: _isCutting(ref),
      department: _dept(_departments(ref)),
    );
    if (r == null || item.entryId == null || !context.mounted) return;
    if (r.delete &&
        (!await confirmDialog(
              context,
              context.l10n.deleteQuestion,
              confirmLabel: context.l10n.delete,
            ) ||
            !context.mounted)) {
      return;
    }
    // Oyna qismni shu qiymatdan boshlaydi (eski yozuvda izohdagi nom bo'yicha):
    // qism tanlanmagan bo'lsa yozuv almashtirilmasin.
    final initialType = item.typeId == null
        ? null
        : partTypeId(c, item.typeId!, item.componentName);
    await _run(
      context,
      ref,
      (repo) => r.delete
          ? repo.deleteEntry(item.entryId!)
          : repo.updateEntry(
              item.entryId!,
              quantity: r.quantity,
              // Qism va rang o'zgarmasa — yozuv almashtirilmaydi (oddiy PUT,
              // internetsiz ham navbatga tushadi).
              typeId: r.typeId == initialType ? null : r.typeId,
              colorId: r.colorId == item.colorId ? null : r.colorId,
              note: r.note,
              clearColor: r.colorId == null && item.colorId != null,
            ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider);
    final entries = ref.watch(workerEntriesProvider(_range));
    final chain = ref.watch(stockChainProvider).value;

    return AsyncValueView(
      value: catalog,
      onRetry: () => ref.invalidate(catalogProvider),
      builder: (c) => AsyncValueView(
        value: entries,
        onRetry: () => ref.invalidate(workerEntriesProvider(_range)),
        builder: (list) {
          final pendingIds = {
            for (final e in list)
              if (e.pending) e.id,
          };
          // Keyingi bosqichga o'tgan qismlar (to'q yashil).
          final passed = {
            if (chain != null)
              for (final e in list)
                if (chain.passedOf(e.id) > 0) e.id: chain.passedOf(e.id),
          };
          final works = groupByModel(list, c.rate);
          final qty = works.fold<int>(0, (a, w) => a + w.quantity);
          final sum = works.fold(
            Decimal.zero,
            (a, w) => a + (w.sum ?? Decimal.zero),
          );
          return PageList(
            children: [
              Row(
                children: [
                  Avatar(name: context.tr(worker.fio), radius: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l.today} · ${shortDate(tashkentToday())}',
                          style: TextStyle(
                            fontSize: 16,
                            color: context.appPalette.muted,
                          ),
                        ),
                        Text(
                          showMoney && sum > Decimal.zero
                              ? '${l.pcs(qty)} · ${somText(context, sum)}'
                              : l.pcs(qty),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: context.appPalette.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (passed.isNotEmpty)
                Text(
                  l.passedLegend,
                  style: TextStyle(
                    fontSize: 15,
                    color: context.appPalette.muted,
                  ),
                ),
              if (works.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l.noWorkYet,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: context.appPalette.muted,
                    ),
                  ),
                ),
              for (final w in works)
                ModelWorkCard(
                  work: w,
                  catalog: c,
                  showMoney: showMoney,
                  pendingIds: pendingIds,
                  passed: passed,
                  onAdd: () => _add(context, ref, c, w.modelId),
                  onTapItem: (item) =>
                      _edit(context, ref, c, w.modelId, item, list),
                  onEditModel: () {
                    final model =
                        c.models.where((m) => m.id == w.modelId).firstOrNull ??
                        CatalogItem(w.modelId, c.model(w.modelId));
                    openModelForm(context, ref, model: model);
                  },
                ),
              GoldButton(
                label: works.isEmpty ? l.addWork : l.addModel,
                icon: CupertinoIcons.add,
                onPressed: () async {
                  final m = await askModel(
                    context,
                    showMoney: showMoney,
                    department: _dept(_departments(ref)),
                  );
                  if (m != null && context.mounted) {
                    await _add(context, ref, c, m);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// /bichuv, /tikuv, /upakovka: bo'lim serverdagi ro'yxatdan topiladi
/// (filialga qarab ID har xil).
class StageWorkScreen extends ConsumerWidget {
  const StageWorkScreen({super.key, required this.kind});
  final StageKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final depts = ref.watch(departmentsProvider);
    return depts.when(
      data: (list) => WorkScreen(departmentId: mainStages(list)[kind]?.id),
      error: (_, _) => const WorkScreen(),
      loading: () => AppShell(
        title: context.l10n.workWriteTitle,
        activePath: Routes.work,
        child: const Center(child: CupertinoActivityIndicator()),
      ),
    );
  }
}
