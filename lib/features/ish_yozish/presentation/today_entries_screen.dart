import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../brak/data/defect_repository.dart';
import '../../../core/data/branch_repository.dart';
import '../../../core/network/api_mode.dart';
import '../../../data/demo/demo_store.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../sync/presentation/not_sent_mark.dart';
import '../../xodimlar/data/staff_repository.dart';
import '../../xodimlar/domain/staff_models.dart';
import '../data/fabric_link.dart';
import '../data/work_repository.dart';
import '../domain/stock_chain.dart';
import '../domain/work_models.dart';
import '../../../core/theme/tokens.dart';

class TodayEntriesScreen extends ConsumerStatefulWidget {
  const TodayEntriesScreen({super.key});

  @override
  ConsumerState<TodayEntriesScreen> createState() => _TodayEntriesState();
}

class _TodayEntriesState extends ConsumerState<TodayEntriesScreen> {
  /// Filial bo'yicha filtr (admin va boshliq uchun): ishchining filiali.
  int? _branch;

  /// Boshliq va admin boshqa kunni ko'rishi uchun (null — bugun).
  DateTime? _day;

  /// Oldingi bosqichdan kelganidan ko'p bo'lsa yozdirmaydi.
  Future<bool> _fitsChain(
    BuildContext context,
    WidgetRef ref,
    WorkEntry e,
    int quantity,
  ) async {
    final extra = quantity - e.quantity;
    if (extra <= 0) {
      // Kamaytirish: keyingi bo'lim olganidan pastga tushmasin.
      try {
        final taken = (await ref.read(stockChainProvider.future))
            .passedOf(e.id);
        if (quantity >= taken) return true;
        if (context.mounted) context.toast(context.l10n.chainTaken(taken));
        return false;
      } on Object {
        return true;
      }
    }
    final dept = (ref.read(departmentsProvider).value ?? const <Department>[])
        .where((d) => d.id == e.departmentId)
        .firstOrNull;
    if (dept == null) return true;
    final StockChain chain;
    try {
      chain = await ref.read(stockChainProvider.future);
    } on Object {
      return true;
    }
    final a = chain.availableFor(
      dept,
      e.modelId,
      typeId: e.typeId,
      colorId: e.colorId,
    );
    if (a == null || extra <= a.left || !context.mounted) return true;
    context.toast(context.l10n.chainOnlyLeft(e.quantity + max(0, a.left)));
    return false;
  }

  Future<void> _editQuantity(
    BuildContext context,
    WidgetRef ref,
    WorkEntry e,
  ) async {
    final l = context.l10n;
    final quantity = await askNumber(
      context,
      title: l.editQuantity,
      initial: e.quantity,
    );
    if (quantity == null || quantity <= 0 || !context.mounted) return;
    if (!await _fitsChain(context, ref, e, quantity)) return;
    if (!context.mounted) return;
    try {
      await ref
          .read(workRepositoryProvider)
          .updateEntry(e.id, quantity: quantity);
    } catch (err) {
      if (context.mounted) context.toastError(err);
    }
  }

  Future<void> _markDefect(
    BuildContext context,
    WidgetRef ref,
    WorkEntry e,
  ) async {
    final l = context.l10n;
    // Kamida 1 dona yaroqli qoladi, to'g'irlangan donani qayta brak qilib bo'lmaydi.
    final cap = min(e.quantity - e.repaired, e.quantity - 1);
    final n = await askNumber(context, title: l.markDefectAsk, initial: 1);
    if (n == null || !context.mounted) return;
    if (n < 1 || n > cap) {
      context.toast(l.defectMax(cap));
      return;
    }
    // Brak keyingi bo'limga o'tmaydi: u allaqachon olgan donadan kam qolmasin.
    if (!await _fitsChain(context, ref, e, e.quantity - n) ||
        !context.mounted) {
      return;
    }
    try {
      await ref.read(defectActionsProvider).markDefect(e.id, n);
      if (context.mounted) context.toast(l.defectMarkedToast);
    } catch (err) {
      if (context.mounted) context.toastError(err);
    }
  }

  Future<void> _deleteEntry(
    BuildContext context,
    WidgetRef ref,
    WorkEntry e,
  ) async {
    final l = context.l10n;
    if (!await confirmDialog(
          context,
          l.deleteQuestion,
          confirmLabel: l.delete,
        ) ||
        !context.mounted) {
      return;
    }
    try {
      if (!await _fitsChain(context, ref, e, 0) || !context.mounted) return;
      await ref.read(workRepositoryProvider).deleteEntry(e.id);
      await returnFabric(ref, e);
    } catch (err) {
      if (context.mounted) context.toastError(err);
    }
  }

  Future<void> _actions(BuildContext context, WidgetRef ref, WorkEntry e) =>
      showCupertinoModalPopup<void>(
        context: context,
        builder: (ctx) => CupertinoActionSheet(
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                _editQuantity(context, ref, e);
              },
              child: Text(ctx.l10n.editQuantity),
            ),
            if (!e.inProgress && e.quantity > 1)
              CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(ctx);
                  _markDefect(context, ref, e);
                },
                child: Text(ctx.l10n.markDefect),
              ),
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.pop(ctx);
                _deleteEntry(context, ref, e);
              },
              child: Text(ctx.l10n.delete),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.cancel),
          ),
        ),
      );

  Widget _dayBar(BuildContext context, DateTime? day) {
    final today = tashkentToday();
    final shown = day ?? today;
    void go(DateTime d) => setState(
      () => _day = d == today ? null : DateTime(d.year, d.month, d.day),
    );
    return Row(
      children: [
        IconButton(
          iconSize: 30,
          onPressed: () => go(DateTime(shown.year, shown.month, shown.day - 1)),
          icon: const Icon(CupertinoIcons.chevron_left),
        ),
        Expanded(
          child: TextButton(
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: shown,
                firstDate: DateTime(today.year - 2),
                lastDate: today,
              );
              if (d != null) go(d);
            },
            child: Text(
              dayHeading(context, shown),
              style: const TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        IconButton(
          iconSize: 30,
          onPressed: shown.isBefore(today)
              ? () => go(DateTime(shown.year, shown.month, shown.day + 1))
              : null,
          icon: const Icon(CupertinoIcons.chevron_right),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    final role = auth is AuthLoggedIn ? auth.user.role : Role.boshqaruvchi;
    final overview = role == Role.bos || role == Role.admin;
    final day = overview ? _day : null;
    final today = day == null
        ? ref.watch(writtenTodayProvider)
        : ref.watch(writtenOnProvider(day));
    void reload() {
      ref.invalidate(writtenTodayProvider);
      if (day != null) ref.invalidate(writtenOnProvider(day));
    }

    final catalog = ref.watch(catalogProvider).value;
    final workers = {
      for (final w in ref.watch(allWorkersProvider).value ?? const <Worker>[])
        w.id: w,
    };
    final api = ref.watch(apiModeProvider);
    final names = {for (final w in workers.values) w.id: w.fio};
    // Filial: serverda bo'lim filialidan, demo'da ishchi filialidan.
    final branches = ref.watch(branchesProvider).value;
    final deptList =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final deptBranch = {for (final d in deptList) d.id: d.branchId};
    // Kim yozganini xodimlar ro'yxatidan olamiz (bos va admin ko'radi).
    final writers = {
      if (!api)
        for (final u in kQuickLogins) u.id: u.fio,
      if (overview)
        for (final m in ref.watch(staffProvider).value ?? const <StaffMember>[])
          m.id: m.fio,
    };

    return AppShell(
      title: overview ? l.todayWorkVolume : l.todayWritten,
      activePath: Routes.work,
      child: AsyncValueView(
        value: today,
        onRetry: reload,
        builder: (all) => PageList(
          onRefresh: reload,
          children: [
            if (overview) _dayBar(context, day),
            if (overview && (branches?.length ?? 0) > 1)
              ChoiceGroup<int?>(
                choices: [
                  Choice<int?>(null, l.all),
                  for (final b in branches!)
                    Choice<int?>(b.id, branchName(context, b.id, branches)),
                ],
                value: _branch,
                onChanged: (v) => setState(() => _branch = v),
              ),
            for (final t in [
              TodayEntries(
                entries: all.entries
                    .where(
                      (e) =>
                          _branch == null ||
                          (api
                              ? deptBranch[e.departmentId] == _branch
                              : workers[e.workerId]?.branch == _branch),
                    )
                    .toList(),
              ),
            ]) ...[
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bosqichlar qo'shib yuborilmaydi (bitta mahsulot har
                    // bosqichdan o'tadi): har bo'lim alohida, zanjir tartibida.
                    Text(
                      l.entriesCount(t.count),
                      style: const TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    for (final d in deptList)
                      if (setCount(
                            t.entries.where((e) => e.departmentId == d.id),
                          )
                          case final n when n > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpace.sm),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  context.tr(
                                    _branch == null ? d.fullName : d.baseName,
                                  ),
                                  style: const TextStyle(
                                    fontSize: AppFont.body,
                                  ),
                                ),
                              ),
                              Text(
                                l.pcsShort(n),
                                style: const TextStyle(
                                  fontSize: AppFont.body,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                    if (t.entries.isNotEmpty)
                      Text(
                        l.tapToEdit,
                        style: TextStyle(
                          fontSize: AppFont.caption,
                          color: context.appPalette.muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (t.entries.isEmpty) const EmptyState(),
              for (final e in t.entries)
                AppCard(
                  // Navbatdagi yozuvning server id'si yo'q — tahrirlanmaydi.
                  onTap: e.pending ? null : () => _actions(context, ref, e),
                  onLongPress: e.pending
                      ? null
                      : () => _actions(context, ref, e),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.md,
                  ),
                  child: Row(
                    children: [
                      Avatar(name: context.tr(names[e.workerId] ?? '')),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr(names[e.workerId] ?? ''),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              catalog == null
                                  ? ''
                                  : productLabel(
                                      context,
                                      catalog,
                                      modelId: e.modelId,
                                      typeId: e.typeId,
                                      part: e.note,
                                      colorId: e.colorId,
                                      sizeId: e.sizeId,
                                    ),
                              style: TextStyle(
                                color: context.appPalette.muted,
                                fontSize: AppFont.label,
                              ),
                            ),
                            if (overview)
                              Text(
                                l.writer(
                                  context.tr(writers[e.writerId] ?? '—'),
                                ),
                                style: TextStyle(
                                  color: context.appPalette.muted,
                                  fontSize: AppFont.caption,
                                ),
                              ),
                            if (e.recordedAt != null)
                              Text(
                                '${e.recordedAt!.hour.toString().padLeft(2, '0')}:${e.recordedAt!.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: context.appPalette.muted,
                                  fontSize: AppFont.caption,
                                ),
                              ),
                            if (e.pending) const NotSentMark(),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            l.pcsShort(e.quantity),
                            style: TextStyle(
                              fontSize: AppFont.title,
                              fontWeight: FontWeight.w700,
                              color: context.appPalette.text,
                            ),
                          ),
                          // Summa serverdan (yozuvning o'z narxi): model narxi
                          // butun to'plamniki, qism/bo'lim bo'yicha emas.
                          if ((role.seesMoney ? e.amount : null)
                              case final amount? when amount > Decimal.zero)
                            Text(
                              somText(context, amount),
                              style: TextStyle(
                                fontSize: AppFont.caption,
                                color: context.appPalette.muted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
