import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show FilledButton, IconButton, OutlinedButton, showModalBottomSheet;
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/data/branch_repository.dart';
import '../../../core/network/api_mode.dart';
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
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../data/fabric_link.dart';
import '../data/work_repository.dart';
import '../domain/stock_chain.dart';
import '../domain/work_models.dart';
import 'model_work_card.dart';
import 'work_day_parts.dart';
import '../../../core/theme/tokens.dart';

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
            icon: const Icon(CupertinoIcons.time, size: AppIcon.lg),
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
  // Har bo'limning bosh sahifada o'z kartasi bor: ekran faqat o'z
  // ishchilarini ko'rsatadi (boshqa bo'lim takrorlanmasin).
  List<Department> _extraDepartments(List<Department> all) => const [];

  Widget _deptWorkers(BuildContext context, int dept, {String? title}) {
    final l = context.l10n;
    return AsyncValueView(
      value: ref.watch(workersProvider(dept)),
      onRetry: () => ref.invalidate(workersProvider(dept)),
      builder: (workers) {
        if (workers.isEmpty) {
          return title != null ? const SizedBox.shrink() : const EmptyState();
        }
        // Yangi ish "Jarayonda" bo'lib saqlanadi: u ham ishchi qatorida
        // ko'rinsin (sanasidan qat'i nazar), bugun qabul qilingani bilan.
        final all = ref.watch(allEntriesProvider).value ?? const <WorkEntry>[];
        final date = tashkentToday();
        // Holat yorliqlari: jarayonda — to'q sariq, bugun qabul qilingani —
        // yashil (ish kartalaridagi ranglar bilan bir xil).
        List<Widget> status(int workerId) {
          final mine = all.where(
            (e) => e.departmentId == dept && e.workerId == workerId,
          );
          final busy = setCount(mine.where((e) => e.inProgress));
          final done = setCount(
            mine.where((e) => e.date == date && !e.inProgress),
          );
          return [
            if (busy > 0)
              WorkStatePill(
                text: '${l.stateInProgress} ${l.pcsShort(busy)}',
                inProgress: true,
              ),
            if (done > 0)
              WorkStatePill(text: l.todayPcs(done), inProgress: false),
          ];
        }

        // Nom to'liq kenglikda, holati ostida.
        return GroupSection(
          title: title,
          children: [
            for (final w in workers)
              WorkerLine(
                name: context.tr(w.fio),
                below: status(w.id),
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
    final all = ref.watch(allEntriesProvider).value ?? const <WorkEntry>[];
    final date = tashkentToday();
    final totals = {
      for (final d in list)
        d.id: setCount(
          all.where(
            (e) => e.departmentId == d.id && e.date == date && !e.inProgress,
          ),
        ),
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
                  // Filial sarlavhada bor — nomda takrorlanmaydi.
                  title: context.tr(key == null ? d.displayName : d.baseName),
                  // Bugun qabul qilingani — yashil (holat rangi).
                  value: (totals[d.id] ?? 0) > 0
                      ? l.todayPcs(totals[d.id]!)
                      : null,
                  valueColor: workStateColor(context, inProgress: false),
                  onTap: () => setState(() => _dept = d.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
        ],
        // Yagona amal — ro'yxat oxirida.
        AppButton(
          label: l.addDepartment,
          icon: CupertinoIcons.add,
          kind: AppButtonKind.secondary,
          onPressed: () => _addDepartment(context, list),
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

class _WorkerDay extends ConsumerStatefulWidget {
  const _WorkerDay({required this.worker, required this.showMoney});
  final Worker worker;
  final bool showMoney;

  @override
  ConsumerState<_WorkerDay> createState() => _WorkerDayState();
}

/// Bitta karta: bir model, bir rang — tarkib birga, soni bitta.
class _Job {
  _Job(this.entries);
  final List<WorkEntry> entries;
  WorkEntry get first => entries.first;
  int get quantity => setCount(entries);

  /// Qism (va razmer) bo'yicha yozuvlar; rang kartada bitta. Bir qismda bir
  /// nechta yozuv bo'lishi mumkin (eski takrorlar, bichuvda alohida
  /// kesishlar): kartada ular bitta son.
  Map<(int, int?), List<WorkEntry>> get byPart {
    final out = <(int, int?), List<WorkEntry>>{};
    for (final e in entries) {
      out.putIfAbsent((e.typeId, e.sizeId), () => []).add(e);
    }
    return out;
  }

  /// Brak yoziladigan yozuv: har qismning eng kattasi (takrorlarda brak bir
  /// marta ayrilsin).
  Set<int> get defectCarriers => {
    for (final part in byPart.values)
      part.reduce((a, b) => b.quantity > a.quantity ? b : a).id,
  };
}

class _WorkerDayState extends ConsumerState<_WorkerDay> {
  bool _showDone = false;

  Worker get worker => widget.worker;
  bool get showMoney => widget.showMoney;

  /// Jarayondagi ish tugaguncha ko'rinsin: oxirgi 60 kun.
  WorkerRange get _range {
    final t = tashkentToday();
    return (
      workerId: worker.id,
      from: t.subtract(const Duration(days: 60)),
      to: t,
    );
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
        label:
            '${context.tr(catalog.type(typeId))} · ${context.tr(department.displayName)} · ${context.l10n.som}',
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
  /// Holat nomlari: bichuvda "Bichilyapti / Bichilgan", qolganida
  /// "Jarayonda / Qabul qilindi".
  String _busyLabel(WidgetRef ref) =>
      _isCutting(ref) ? context.l10n.cuttingNow : context.l10n.stateInProgress;
  String _doneLabel(WidgetRef ref) =>
      _isCutting(ref) ? context.l10n.cutStock : context.l10n.stateDone;

  bool _isCutting(WidgetRef ref) {
    final all = _departments(ref);
    final dept = _dept(all);
    return dept != null &&
        stageGroupOf(dept, mainStages(all)) == StageKind.cutting;
  }

  /// Yangi ish. [colorId] — kartadagi "+" dan: shu kartaning rangi oldindan
  /// tanlanadi. Shu kuni xuddi shunday qism va rangli yozuv bo'lsa, yangisi
  /// ochilmaydi — o'shaning soni oshadi ([mergeTarget]).
  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    Catalog c,
    int modelId, {
    int? colorId,
  }) async {
    final r = await askWorkItem(
      context,
      catalog: c,
      modelId: modelId,
      cutting: _isCutting(ref),
      department: _dept(_departments(ref)),
      colorId: colorId,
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
    // Bitta kesish — bitta guruh (tannarx: mato shu kesishdagi qismlarga).
    final cutGroup = _isCutting(ref) ? const Uuid().v4() : null;
    await _run(context, ref, (repo) async {
      WorkDraft draft(
        int typeId, {
        CutDetails? cut,
        int? fabricId,
        ({int colorId, int quantity})? color,
      }) => WorkDraft(
        workerId: worker.id,
        departmentId: worker.departmentId,
        modelId: modelId,
        typeId: typeId,
        colorId: color?.colorId ?? r.colorId,
        quantity: color?.quantity ?? r.quantity,
        // Yangi ish doim "Jarayonda" bo'lib saqlanadi.
        note: '$progressMark ${r.note ?? ''}'.trim(),
        orderId: r.orderId,
        cut: cut,
        cutGroup: cutGroup,
        fabricId: fabricId,
      );
      // Bir xil qism + rang + holat (shu kun, shu ishchi): mavjud yozuv soni
      // oshadi, yangi katak ochilmaydi. Qoldiq tekshiruvi o'zgarmaydi: mavjud
      // yozuv qoldiqda allaqachon hisoblangan, oynada faqat qo'shilgani
      // tekshiriladi. Ish haqini server har yozuv bo'yicha hisoblaydi —
      // 30 + 90 bitta 120 bilan bir xil.
      final day = tashkentToday();
      final auth = ref.read(authProvider);
      final ownOnly =
          auth is AuthLoggedIn && auth.user.role == Role.boshqaruvchi
          ? auth.user.id
          : null;
      final current = [...?ref.read(workerEntriesProvider(_range)).value];
      Future<int?> save(WorkDraft d) async {
        final same = mergeTarget(current, d, day: day, writerId: ownOnly);
        if (same == null) return repo.addEntry(d);
        final merged = same.copyWith(quantity: same.quantity + d.quantity);
        current[current.indexOf(same)] = merged;
        await repo.updateEntry(same.id, quantity: merged.quantity);
        return same.id;
      }

      int? id;
      QueuedWrite? queued;
      final first = draft(
        r.typeId,
        cut: r.cut,
        fabricId: r.cut?.kg == null ? null : r.fabricId,
      );
      final tag = switch ((r.fabricId, r.cut?.kg)) {
        (final f?, final kg?) => fabricTag(f, kg),
        _ => null,
      };
      try {
        id = await save(
          tag == null ? first : first.withNote('${first.note ?? ''} $tag'),
        );
      } on QueuedWrite catch (q) {
        queued = q;
      }
      // Bichuvda bir nechta qism tanlangan bo'lsa (ishton, kostyum...) — har
      // biriga xuddi shu son va rang. Qavat/mato va marker faqat birinchisida
      // (mato sarfi ikki marta hisoblanmasin).
      // Qolgan qism × rang kombinatsiyalari.
      for (final d in [
        for (final t in r.extraTypeIds) draft(t),
        for (final col in r.extraColors)
          for (final t in [r.typeId, ...r.extraTypeIds]) draft(t, color: col),
      ]) {
        try {
          await save(d);
        } on QueuedWrite catch (q) {
          queued ??= q;
        }
      }
      // Bichuvda olingan mato ombordan ayriladi (bir marta, birinchi yozuvga).
      // Serverda buni yozuvning o'zi qiladi (mato_id + mato_kg, bitta
      // tranzaksiya): alohida chiqim faqat demo rejimda.
      if ((r.fabricId, r.cut?.kg) case (final f?, final kg?)
          when !ref.read(apiModeProvider)) {
        try {
          await ref
              .read(fabricRepositoryProvider)
              .submit(
                FabricAction.toCutting,
                f,
                kg,
                branchId: department?.branchId,
                orderId: r.orderId,
                note: '${c.model(modelId)} · ${worker.fio}',
              );
        } on QueuedWrite {
          // Internetsiz: navbatda, keyin yuboriladi.
        } catch (e) {
          if (context.mounted) context.toastError(e);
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

  /// Tahrirlash huquqi: navbatdagi yozuv va (boshqaruvchida) birovnikini emas.
  bool _editable(_Job job) {
    if (job.entries.any((e) => e.pending)) {
      context.toast(context.l10n.queued);
      return false;
    }
    final auth = ref.read(authProvider);
    if (auth is AuthLoggedIn &&
        auth.user.role == Role.boshqaruvchi &&
        job.entries.any((e) => e.writerId != auth.user.id)) {
      context.toast(context.l10n.onlyOwnTodayEntry);
      return false;
    }
    return true;
  }

  Future<void> _each(
    _Job job,
    Future<void> Function(WorkRepository r, WorkEntry e) f,
  ) => _run(context, ref, (repo) async {
    QueuedWrite? queued;
    for (final e in job.entries) {
      try {
        await f(repo, e);
      } on QueuedWrite catch (q) {
        queued = q;
      }
    }
    ref
      ..invalidate(workerEntriesProvider(_range))
      ..invalidate(allEntriesProvider)
      ..invalidate(departmentEntriesProvider(worker.departmentId));
    if (queued != null) throw queued;
  });

  /// Keyingi bo'lim shu yozuvdan olgan sondan kamaytirib (o'chirib,
  /// "Jarayonda"ga qaytarib) bo'lmaydi — aks holda zanjir buziladi.
  Future<bool> _keepsChain(_Job job, int newQty) async {
    final StockChain chain;
    try {
      chain = await ref.read(stockChainProvider.future);
    } on Object {
      return true;
    }
    final taken = job.entries.fold(
      0,
      (a, e) => math.max(a, chain.passedOf(e.id)),
    );
    if (newQty >= taken) return true;
    if (mounted) context.toast(context.l10n.chainTaken(taken));
    return false;
  }

  Future<void> _setState(_Job job, bool inProgress) async {
    if (inProgress && !await _keepsChain(job, 0)) return;
    // Qabul qilishda: nechtasi brak? Yaroqlisi keyingi bosqichga o'tadi va
    // ish haqi shunga; brak foydadan alohida ayriladi.
    var defects = 0;
    final carriers = job.defectCarriers;
    if (!mounted) return;
    if (!inProgress) {
      final l = context.l10n;
      final text = await askText(
        context,
        title: l.defectsQuestion,
        label: l.defectsPcs,
        initial: '0',
        keyboardType: TextInputType.number,
        digitsOnly: true,
      );
      if (text == null || !mounted) return;
      defects = int.tryParse(text.trim()) ?? 0;
      final most = job.entries
          .where((e) => carriers.contains(e.id))
          .map((e) => e.quantity)
          .reduce(math.min);
      if (defects < 0 || defects >= most) {
        context.toast(l.defectsTooMany(most));
        return;
      }
      if (defects > 0 && !await _keepsChain(job, job.quantity - defects)) {
        return;
      }
    }
    await _each(job, (repo, e) {
      final note = e.note ?? '';
      final carrier = carriers.contains(e.id);
      return repo.updateEntry(
        e.id,
        quantity: defects > 0 && carrier ? e.quantity - defects : null,
        defects: inProgress ? null : (carrier ? defects : 0),
        note: [
          if (inProgress) progressMark,
          note,
          e.fabricSuffix,
        ].where((s) => s.isNotEmpty).join(' '),
      );
    });
  }

  Future<void> _changeQty(_Job job) async {
    if (!_editable(job)) return;
    final text = await askText(
      context,
      title: context.l10n.changeQty,
      label: context.l10n.quantityQuestion,
      initial: '${job.quantity}',
      keyboardType: TextInputType.number,
      digitsOnly: true,
    );
    final n = int.tryParse(text ?? '') ?? 0;
    if (n <= 0 || !mounted) return;
    // Har qism jami n bo'ladi; bir qismda bir nechta yozuv bo'lsa farq eng
    // yangisiga yoziladi (hammasiga n emas — aks holda son ikki barobar).
    final changes = <int, int?>{
      for (final part in job.byPart.values) ...splitPartQty(part, n),
    };
    if (changes.isEmpty || !await _keepsChainFor(changes)) return;
    await _each(
      _Job([
        for (final e in job.entries)
          if (changes.containsKey(e.id)) e,
      ]),
      (repo, e) async {
        final q = changes[e.id];
        if (q != null) return repo.updateEntry(e.id, quantity: q);
        await repo.deleteEntry(e.id);
        await returnFabric(ref, e);
      },
    );
  }

  /// [_keepsChain] yozuv bo'yicha: yangi son (null — o'chadi) keyingi bo'lim
  /// shu yozuvdan olganidan kam bo'lmasin.
  Future<bool> _keepsChainFor(Map<int, int?> changes) async {
    final StockChain chain;
    try {
      chain = await ref.read(stockChainProvider.future);
    } on Object {
      return true;
    }
    for (final MapEntry(:key, :value) in changes.entries) {
      final taken = chain.passedOf(key);
      if ((value ?? 0) < taken) {
        if (mounted) context.toast(context.l10n.chainTaken(taken));
        return false;
      }
    }
    return true;
  }

  String _parts(Catalog c, _Job job) =>
      {for (final e in job.entries) context.tr(c.type(e.typeId))}.join(' · ');

  Future<void> _open(Catalog c, _Job job) async {
    final l = context.l10n;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xl,
            0,
            AppSpace.xl,
            AppSpace.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${l.model.toUpperCase()}: ${context.tr(c.model(job.first.modelId))}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFont.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                '${_parts(c, job)} · ${l.pcsShort(job.quantity)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFont.label,
                  color: ctx.appPalette.muted,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              // Holat tugmalari kartadagi ranglarda: joriy holat to'la,
              // ikkinchisi chiziqli.
              Row(
                children: [
                  for (final (state, icon, label) in [
                    ('progress', CupertinoIcons.gear, _busyLabel(ref)),
                    ('done', CupertinoIcons.checkmark, _doneLabel(ref)),
                  ])
                    for (final color in [
                      workStateColor(ctx, inProgress: state == 'progress'),
                    ]) ...[
                      if (state == 'done') const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: (state == 'progress') == job.first.inProgress
                            ? FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: color,
                                  foregroundColor: ctx.appPalette.onAccent,
                                  minimumSize: const Size.fromHeight(kMinTap),
                                ),
                                onPressed: () => Navigator.pop(ctx),
                                icon: Icon(icon),
                                label: Text(label),
                              )
                            : OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: color,
                                  side: BorderSide(color: color),
                                  minimumSize: const Size.fromHeight(kMinTap),
                                ),
                                onPressed: () => Navigator.pop(ctx, state),
                                icon: Icon(icon),
                                label: Text(label),
                              ),
                      ),
                    ],
                ],
              ),
              const SizedBox(height: AppSpace.md),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: ctx.appPalette.danger,
                  side: BorderSide(color: ctx.appPalette.danger),
                  minimumSize: const Size.fromHeight(kMinTap),
                ),
                onPressed: () => Navigator.pop(ctx, 'delete'),
                icon: const Icon(CupertinoIcons.delete),
                label: Text(l.delete),
              ),
            ],
          ),
        ),
      ),
    );
    if (action == null || !mounted || !_editable(job)) return;
    if (action == 'delete') {
      if (!await confirmDialog(
            context,
            l.deleteQuestion,
            confirmLabel: l.delete,
          ) ||
          !mounted ||
          !await _keepsChain(job, 0)) {
        return;
      }
      await _each(job, (repo, e) async {
        await repo.deleteEntry(e.id);
        await returnFabric(ref, e);
      });
    } else {
      await _setState(job, action == 'progress');
    }
  }

  Widget _card(Catalog c, _Job job) {
    final l = context.l10n;
    final e = job.first;
    final state = e.inProgress ? _busyLabel(ref) : _doneLabel(ref);
    final note = e.note?.startsWith(userNoteMark) ?? false
        ? e.note!.substring(userNoteMark.length).trim()
        : null;
    return JobCard(
      model: '${l.model.toUpperCase()}: ${context.tr(c.model(e.modelId))}',
      parts: _parts(c, job),
      details: [
        if (e.colorId != null) context.tr(c.color(e.colorId)),
        ?note,
        shortDate(e.date),
      ].join(' · '),
      color: c.colorValue(e.colorId),
      quantity: l.pcsShort(job.quantity),
      state: e.pending ? '$state · ${l.queued}' : state,
      inProgress: e.inProgress,
      editQtyTooltip: l.changeQty,
      onTap: () => _open(c, job),
      // Uzun bosish — modelni tahrirlash.
      onLongPress: () => openModelForm(
        context,
        ref,
        model:
            c.models.where((m) => m.id == e.modelId).firstOrNull ??
            CatalogItem(e.modelId, c.model(e.modelId)),
      ),
      onEditQty: () => _changeQty(job),
      // "+" — shu modelga yana qism/rang/son (yangi ish "Jarayonda" bo'ladi,
      // shuning uchun faqat jarayondagi kartada).
      onAdd: e.inProgress
          ? () => _add(context, ref, c, e.modelId, colorId: e.colorId)
          : null,
      addTooltip: l.addWork,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider);
    final entries = ref.watch(workerEntriesProvider(_range));

    return AsyncValueView(
      value: catalog,
      onRetry: () => ref.invalidate(catalogProvider),
      builder: (c) => AsyncValueView(
        value: entries,
        onRetry: () => ref.invalidate(workerEntriesProvider(_range)),
        builder: (list) {
          final groups = <Object, List<WorkEntry>>{};
          for (final e in list) {
            groups
                .putIfAbsent((
                  e.departmentId,
                  e.modelId,
                  e.colorId,
                  e.date,
                  e.inProgress,
                  e.note,
                ), () => [])
                .add(e);
          }
          final jobs = [for (final g in groups.values) _Job(g)]
            ..sort((a, b) => b.first.date.compareTo(a.first.date));
          final active = [
            for (final j in jobs)
              if (j.first.inProgress) j,
          ];
          // Bajarilgan: oxirgi 15 kun.
          final since = tashkentToday().subtract(const Duration(days: 15));
          final done = [
            for (final j in jobs)
              if (!j.first.inProgress && j.first.date.isAfter(since)) j,
          ];
          final shown = _showDone ? done : active;
          final today = list.where(
            (e) => e.date == tashkentToday() && !e.inProgress,
          );
          final sum = today.fold(
            Decimal.zero,
            (a, e) => a + (e.amount ?? Decimal.zero),
          );
          final p = context.appPalette;
          Widget segment(String text) => Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: AppFont.label),
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                // Pastki tizim chekkasini tugma o'zi hisobga oladi.
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: PageList(
                    children: [
                      // Bugungi jami: kun xira, son katta (bitta matn —
                      // tor ekranda qatorga o'tadi, toshmaydi).
                      SectionCard(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    '${l.today} · ${shortDate(tashkentToday())} · ',
                                style: TextStyle(
                                  fontSize: AppFont.body,
                                  color: p.muted,
                                ),
                              ),
                              TextSpan(
                                text: l.pcsShort(setCount(today)),
                                style: TextStyle(
                                  fontSize: AppFont.headline,
                                  fontWeight: FontWeight.w800,
                                  color: p.text,
                                ),
                              ),
                              if (showMoney && sum > Decimal.zero)
                                TextSpan(
                                  text: ' · ${somText(context, sum)}',
                                  style: TextStyle(
                                    fontSize: AppFont.bodyLarge,
                                    fontWeight: FontWeight.w600,
                                    color: p.text,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      CupertinoSlidingSegmentedControl<bool>(
                        groupValue: _showDone,
                        onValueChanged: (v) =>
                            setState(() => _showDone = v ?? false),
                        children: {
                          false: segment(
                            '${_busyLabel(ref)} (${active.length})',
                          ),
                          true: segment('${_doneLabel(ref)} (${done.length})'),
                        },
                      ),
                      if (shown.isEmpty)
                        EmptyState(
                          icon: CupertinoIcons.doc_text,
                          message: l.noWorkYet,
                        ),
                      for (final j in shown) _card(c, j),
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
                    label: l.addModel,
                    icon: CupertinoIcons.add,
                    onPressed: () async {
                      final m = await askModel(
                        context,
                        showMoney: showMoney,
                        department: _dept(_departments(ref)),
                      );
                      if (m != null && context.mounted) {
                        await _add(context, ref, c, m);
                        if (mounted) setState(() => _showDone = false);
                      }
                    },
                  ),
                ),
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
