import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    return _DayNavigator(
      day: shown,
      today: today,
      onPrev: () => go(DateTime(shown.year, shown.month, shown.day - 1)),
      onNext: shown.isBefore(today)
          ? () => go(DateTime(shown.year, shown.month, shown.day + 1))
          : null,
      onPick: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: shown,
          firstDate: DateTime(today.year - 2),
          lastDate: today,
        );
        if (d != null) go(d);
      },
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
        builder: (all) {
          final t = TodayEntries(
            entries: all.entries
                .where(
                  (e) =>
                      _branch == null ||
                      (api
                          ? deptBranch[e.departmentId] == _branch
                          : workers[e.workerId]?.branch == _branch),
                )
                .toList(),
          );
          return PageList(
            onRefresh: reload,
            children: [
              if (overview) _dayBar(context, day),
              if (overview && (branches?.length ?? 0) > 1)
                _BranchFilter(
                  child: ChoiceGroup<int?>(
                    choices: [
                      Choice<int?>(null, l.all),
                      for (final b in branches!)
                        Choice<int?>(b.id, branchName(context, b.id, branches)),
                    ],
                    value: _branch,
                    onChanged: (v) => setState(() => _branch = v),
                  ),
                ),
              if (t.entries.isEmpty)
                EmptyState(icon: CupertinoIcons.doc_text, message: l.noWorkYet)
              else ...[
                // Bosqichlar qo'shib yuborilmaydi (bitta mahsulot har
                // bosqichdan o'tadi): har bo'lim alohida, zanjir tartibida.
                _Summary(
                  title: l.entriesCount(t.count),
                  rows: [
                    for (final d in deptList)
                      if (setCount(
                            t.entries.where((e) => e.departmentId == d.id),
                          )
                          case final n when n > 0)
                        (
                          context.tr(_branch == null ? d.fullName : d.baseName),
                          l.pcsShort(n),
                        ),
                  ],
                ),
                if (t.entries.any((e) => !e.pending)) _Hint(text: l.tapToEdit),
                GroupSection(
                  children: [
                    for (final e in t.entries)
                      _EntryRow(
                        name: context.tr(names[e.workerId] ?? ''),
                        product: catalog == null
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
                        meta: [
                          if (e.recordedAt case final at?)
                            '${at.hour.toString().padLeft(2, '0')}:'
                                '${at.minute.toString().padLeft(2, '0')}',
                          if (overview)
                            l.writer(context.tr(writers[e.writerId] ?? '—')),
                        ].join(' · '),
                        quantity: l.pcsShort(e.quantity),
                        // Summa serverdan (yozuvning o'z narxi): model narxi
                        // butun to'plamniki, qism/bo'lim bo'yicha emas.
                        amount: switch (role.seesMoney ? e.amount : null) {
                          final a? when a > Decimal.zero => somText(context, a),
                          _ => null,
                        },
                        pending: e.pending,
                        // Navbatdagi yozuvning server id'si yo'q — tahrirlanmaydi.
                        onTap: e.pending
                            ? null
                            : () => _actions(context, ref, e),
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

/// Kun almashtirgich: ‹ oldingi kun | sana (bosilsa kalendar) | keyingi kun ›.
/// Bugun yoki kecha bo'lsa sana ustida aniq yoziladi.
class _DayNavigator extends StatelessWidget {
  const _DayNavigator({
    required this.day,
    required this.today,
    required this.onPrev,
    required this.onNext,
    required this.onPick,
  });
  final DateTime day;
  final DateTime today;
  final VoidCallback onPrev;
  final VoidCallback? onNext;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    // UTC'da sanaymiz: yozgi vaqtga o'tish kuni ham aniq bir kun chiqadi.
    final diff = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    final relative = switch (diff) {
      0 => l.today,
      1 => l.yesterday,
      _ => '${day.year}',
    };
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          _NavArrow(
            icon: CupertinoIcons.chevron_left,
            tooltip: l.previousDay,
            onTap: onPrev,
          ),
          Expanded(
            child: Semantics(
              button: true,
              label: l.specificDate,
              child: InkWell(
                onTap: onPick,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                  child: Column(
                    children: [
                      Text(
                        relative,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFont.label,
                          fontWeight: FontWeight.w600,
                          color: diff == 0 ? p.accent : p.muted,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xxs),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              dayHeading(context, day),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppFont.title,
                                fontWeight: FontWeight.w700,
                                color: p.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Icon(
                            CupertinoIcons.calendar,
                            size: AppIcon.sm,
                            color: p.accent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _NavArrow(
            icon: CupertinoIcons.chevron_right,
            tooltip: l.nextDay,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

/// Kun almashtirgichdagi katta (≥48) o'q tugmasi; o'chiq bo'lsa xira.
class _NavArrow extends StatelessWidget {
  const _NavArrow({required this.icon, required this.tooltip, this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        width: kMinTap + AppSpace.sm,
        height: kMinTap + AppSpace.lg,
        child: Icon(
          icon,
          size: AppIcon.lg,
          color: onTap == null
              ? context.appPalette.chevron
              : context.appPalette.accent,
        ),
      ),
    ),
  );
}

/// Filial filtri: kichik sarlavha va tanlov tugmalari.
class _BranchFilter extends StatelessWidget {
  const _BranchFilter({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.sm),
        child: Text(
          context.l10n.branch,
          style: TextStyle(
            fontSize: AppFont.label,
            fontWeight: FontWeight.w600,
            color: context.appPalette.muted,
          ),
        ),
      ),
      child,
    ],
  );
}

/// Kunlik jami: "N ta yozuv" va bo'limlar bo'yicha dona (zanjir tartibida).
class _Summary extends StatelessWidget {
  const _Summary({required this.title, required this.rows});
  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return SectionCard(
      title: title,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: AppSpace.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].$1,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: AppFont.body, color: p.text),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Text(
                  rows[i].$2,
                  style: TextStyle(
                    fontSize: AppFont.bodyLarge,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Ro'yxat ustidagi izoh: yozuvni bosib o'zgartirish mumkinligi.
class _Hint extends StatelessWidget {
  const _Hint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          CupertinoIcons.hand_point_right,
          size: AppIcon.sm,
          color: context.appPalette.muted,
        ),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: AppFont.caption,
              color: context.appPalette.muted,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Bitta yozuv: kim (avatar + ism), nima (model/rang), qachon/kim yozgani,
/// o'ngda katta son va summa. Bosilsa yoki bosib turilsa — amallar.
class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.name,
    required this.product,
    required this.meta,
    required this.quantity,
    required this.amount,
    required this.pending,
    required this.onTap,
  });
  final String name;
  final String product;
  final String meta;
  final String quantity;
  final String? amount;
  final bool pending;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return InkWell(
      onTap: onTap,
      onLongPress: onTap == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onTap!();
            },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Avatar(name: name),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                    if (product.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.xxs),
                        child: Text(
                          product,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFont.label,
                            color: p.text,
                          ),
                        ),
                      ),
                    if (meta.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.xxs),
                        child: Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFont.caption,
                            color: p.muted,
                          ),
                        ),
                      ),
                    if (pending)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpace.xs),
                        child: NotSentMark(),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    quantity,
                    style: TextStyle(
                      fontSize: AppFont.titleLarge,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (amount != null)
                    Text(
                      amount!,
                      style: TextStyle(
                        fontSize: AppFont.caption,
                        color: p.muted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
