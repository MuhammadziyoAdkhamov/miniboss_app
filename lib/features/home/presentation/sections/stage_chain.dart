import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/branch_repository.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/sync/sync_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../auth/domain/user.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../ish_yozish/data/work_repository.dart';
import '../../../ish_yozish/domain/stock_chain.dart';
import '../../../ish_yozish/domain/work_models.dart';
import '../../../sotuv/data/sale_repository.dart';
import '../../../sotuv/domain/sale_models.dart';

/// Bosqich belgisi (plitkalar bir xil neytral rangda).
IconData _chainIcon(ChainStep step) => switch (step) {
  ChainStep.cutting => CupertinoIcons.scissors,
  ChainStep.averlok => Icons.warehouse_rounded,
  ChainStep.sewing => Icons.checkroom,
  ChainStep.raspa => Icons.design_services_rounded,
  ChainStep.cleaning => Icons.cleaning_services_rounded,
  ChainStep.piston => Icons.push_pin_rounded,
  ChainStep.ironing => Icons.iron_rounded,
  ChainStep.packaging => CupertinoIcons.cube_box_fill,
};

/// Bo'lim kartasi bosilganda: hamma bo'lim uchun bitta ekran (ishchilar,
/// + model). Filialsiz (admin) va bir nechta filialda bo'lsa — filial so'raladi.
Future<void> _openDepartment(
  BuildContext context,
  WidgetRef ref,
  List<Department> group,
) async {
  if (group.isEmpty) return;
  var d = group.first;
  if (group.length > 1) {
    final branches = ref.read(branchesProvider).value;
    final picked = await _pickSheet<Department>(context, [
      for (final x in group)
        (
          x,
          x.branchId == null
              ? context.tr(x.displayName)
              : branchName(context, x.branchId!, branches),
        ),
    ]);
    if (picked == null) return;
    d = picked;
  }
  if (context.mounted) context.push(Routes.stage(d.id));
}

/// Filial tanlash oynasi: katta sarlavha va katta qatorlar.
Future<T?> _pickSheet<T>(BuildContext context, List<(T, String)> items) =>
    showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            0,
            AppSpace.lg,
            AppSpace.xl,
          ),
          children: [
            GroupSection(
              title: ctx.l10n.branchLabel,
              children: [
                for (final (value, label) in items)
                  GroupRow(
                    icon: CupertinoIcons.building_2_fill,
                    title: label,
                    onTap: () => Navigator.pop(ctx, value),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

/// Zanjirda bo'limi yo'q bosqichni tasdiq bilan qo'shadi (nomi bosqichniki).
Future<void> _addStep(
  BuildContext context,
  WidgetRef ref,
  ChainStep step,
) async {
  final l = context.l10n;
  final name = chainStepNames[step]!;
  if (!await confirmDialog(context, l.addDepartmentNamed(context.tr(name)))) {
    return;
  }
  if (!context.mounted) return;
  final branchId = await _departmentBranch(context, ref);
  if (branchId == null || !context.mounted) return;
  try {
    await ref
        .read(workRepositoryProvider)
        .createDepartment(
          name,
          isFinal: step == ChainStep.packaging,
          branchId: branchId,
        );
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
}

/// Bichuv, Averlok, Chok, Raspa, Chistka, Dazmol, Upakovka bo'limlarini tartib
/// bilan yaratadi (Upakovka — yakuniy: sotuv qoldig'i shundan).
Future<void> _createChain(BuildContext context, WidgetRef ref) async {
  if (!await confirmDialog(context, context.l10n.createChainAsk)) return;
  if (!context.mounted) return;
  final branchId = await _departmentBranch(context, ref);
  if (branchId == null || !context.mounted) return;
  final repo = ref.read(workRepositoryProvider);
  try {
    for (final step in ChainStep.values) {
      // Ixtiyoriy bosqich (Piston) kerak bo'lsa alohida qo'shiladi.
      if (optionalChainSteps.contains(step)) continue;
      await repo.createDepartment(
        chainStepNames[step]!,
        isFinal: step == ChainStep.packaging,
        branchId: branchId,
      );
    }
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
}

Future<int?> _departmentBranch(BuildContext context, WidgetRef ref) async {
  final auth = ref.read(authProvider);
  if (auth is! AuthLoggedIn) return null;
  if (auth.user.role != Role.bos && auth.user.role != Role.admin) {
    return auth.user.branch;
  }
  try {
    final branches = await ref.read(branchesProvider.future);
    if (branches.isEmpty) return null;
    if (branches.length == 1) return branches.single.id;
    if (!context.mounted) return null;
    return await _pickSheet<int>(context, [
      for (final b in branches) (b.id, branchName(context, b.id, branches)),
    ]);
  } catch (e) {
    if (context.mounted) context.toastError(e);
    return null;
  }
}

/// Bo'limlar zanjiri: har bosqichda bugun qabul qilingani (katta raqam),
/// hozir ishda turgani (bo'lsa), pastida tayyor mahsulot. Plitkalar tartib
/// bilan, orasida strelka. Bosilsa — shu bo'lim ishchilari.
class StageChain extends ConsumerWidget {
  const StageChain({super.key, this.branchId});

  /// Admin tanlagan filial; null — o'z filiali (boshqaruvchi) yoki hammasi.
  final int? branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final provider = switch (branchId) {
      final b? => branchStockChainProvider(b),
      null => stockChainProvider,
    };
    return AsyncValueView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      builder: (chain) {
        // Bichuv → Averlok → Chok → Raspa → Chistka → Dazmol → Upakovka.
        // Bo'limi yo'qlari xira: bosilsa qo'shiladi.
        final byStep = {for (final s in chain.steps) s.step: s};
        final auth = ref.watch(authProvider);
        final branch =
            branchId ?? (auth is AuthLoggedIn ? auth.user.branch : null);
        final packing = chain.packagingDepartment;
        // Filialdagi bo'limlar (admin — hammasi): karta bosilsa shu
        // bo'limning bitta ekrani ochiladi.
        final deps = [
          for (final d
              in ref.watch(departmentsProvider).value ?? const <Department>[])
            if (branch == null || d.branchId == branch) d,
        ];
        List<Department> depsOf(ChainStep step) => [
          for (final d in deps)
            if (chainStepOf(d) == step) d,
        ];
        // Zanjirdan tashqari bo'limlar: nomi bo'yicha guruh.
        final extra = <String, List<Department>>{};
        for (final d in deps) {
          if (chainStepOf(d) == null) {
            extra.putIfAbsent(d.baseName, () => []).add(d);
          }
        }
        final entries = ref.watch(allEntriesProvider).value ?? const [];
        final today = tashkentToday();
        // Katta raqam — bosqichda hozir "Jarayonda" turgani (sanasidan qat'i
        // nazar); pastda — bugun "Qabul qilindi" bo'lgani.
        int busyNow(List<Department> group) {
          final ids = {for (final d in group) d.id};
          return setCount(
            entries.where((e) => ids.contains(e.departmentId) && e.inProgress),
          );
        }

        int doneToday(List<Department> group) {
          final ids = {for (final d in group) d.id};
          return setCount(
            entries.where(
              (e) =>
                  ids.contains(e.departmentId) &&
                  e.date == today &&
                  !e.inProgress,
            ),
          );
        }

        // Bitta neytral uslub; qizil faqat muammoda (bosqichda oldingisidan
        // ko'p yozilgan — [StepBalance.over]).
        Widget stepTile(ChainStep step, StepBalance s) {
          final group = depsOf(step).isEmpty ? [s.department] : depsOf(step);
          return _ChainTile(
            icon: _chainIcon(step),
            title: step == ChainStep.cutting
                ? l.stageBichuv
                : context.tr(s.department.baseName),
            today: doneToday(group),
            busy: busyNow(group),
            problem: s.over > 0,
            onTap: () => _openDepartment(context, ref, depsOf(step)),
          );
        }

        final tiles = <Widget>[
          for (final step in ChainStep.values) ...[
            if (byStep[step] case final s?)
              stepTile(step, s)
            else if (step == ChainStep.packaging && packing != null)
              // Upakovkada mol turmaydi (darhol tayyor omborga o'tadi).
              _ChainTile(
                icon: _chainIcon(step),
                title: context.tr(packing.baseName),
                today: chain.packedToday,
                busy: busyNow(depsOf(step)),
                onTap: () => _openDepartment(context, ref, depsOf(step)),
              )
            else if (chain.missing.contains(step))
              _ChainTile(
                icon: _chainIcon(step),
                title: step == ChainStep.cutting
                    ? l.stageBichuv
                    : context.tr(chainStepNames[step]!),
                onTap: () => _addStep(context, ref, step),
              ),
            // Yordamchi bo'limlar — Bichuvdan keyin.
            if (step == ChainStep.cutting)
              for (final MapEntry(key: name, value: group) in extra.entries)
                _ChainTile(
                  icon: Icons.design_services_rounded,
                  title: context.tr(name),
                  today: doneToday(group),
                  busy: busyNow(group),
                  onTap: () => _openDepartment(context, ref, group),
                ),
          ],
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Filialda hali bitta bo'lim yo'q: zanjirni bir bosishda yaratish.
            if (chain.steps.isEmpty) ...[
              AppButton(
                label: l.createChain,
                icon: CupertinoIcons.add,
                onPressed: () => _createChain(context, ref),
              ),
              const SizedBox(height: AppSpace.md),
            ],
            if (tiles.isNotEmpty) ...[
              _ChainFlow(tiles: tiles),
              const _DownArrow(),
            ],
            _ReadyStockBar(chain: chain, branchId: branchId),
          ],
        );
      },
    );
  }
}

/// Plitkalar tartib bilan qatorlarda (telefonda 2, planshetda 4 ustun),
/// orasida "›" strelka; qatorlar orasida "↓".
class _ChainFlow extends StatelessWidget {
  const _ChainFlow({required this.tiles});
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = c.maxWidth >= 600 ? 4 : 2;
      final rows = <Widget>[];
      for (var i = 0; i < tiles.length; i += cols) {
        if (i > 0) rows.add(const _DownArrow());
        rows.add(
          Row(
            children: [
              for (var j = 0; j < cols; j++) ...[
                if (j > 0)
                  SizedBox(
                    width: AppSpace.xl,
                    child: i + j < tiles.length
                        ? Icon(
                            CupertinoIcons.chevron_right,
                            size: AppIcon.sm,
                            color: context.appPalette.chevron,
                          )
                        : null,
                  ),
                Expanded(
                  child: i + j < tiles.length
                      ? tiles[i + j]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      );
    },
  );
}

/// Zanjirda keyingi qatorga o'tish belgisi.
class _DownArrow extends StatelessWidget {
  const _DownArrow();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSpace.xl,
    child: Icon(
      CupertinoIcons.chevron_down,
      size: AppIcon.sm,
      color: context.appPalette.chevron,
    ),
  );
}

/// Bosqich plitkasi: neytral fon, nom, katta raqam — bugun qabul qilingani,
/// ostida "Ishda: N" (faqat N > 0). [today] null — bo'limi yo'q ("+").
class _ChainTile extends StatelessWidget {
  const _ChainTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.today,
    this.busy = 0,
    this.problem = false,
  });
  final IconData icon;
  final String title;
  final int? today;
  final int busy;
  final bool problem;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final l = context.l10n;
    final missing = today == null;
    final tone = problem ? p.danger : p.text;
    return Material(
      color: p.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: problem
            ? BorderSide(color: p.danger, width: AppSpace.xxs)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          // Nom, katta raqam va ikki izoh sig'adi.
          height: kMinTap * 2.75,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            // Juda katta shriftda butun mazmun birga kichrayadi (toshmaydi).
            child: LayoutBuilder(
              builder: (context, c) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: c.maxWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(
                            icon,
                            size: AppIcon.md,
                            color: missing ? p.muted : p.accent,
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Expanded(
                            child: _line(
                              title,
                              AppFont.bodyLarge,
                              FontWeight.w700,
                              missing ? p.muted : p.text,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xs),
                      if (missing)
                        _line('+', AppFont.headlineLarge, FontWeight.w800, p.muted)
                      else ...[
                        _line(
                          fmtNum(today!),
                          AppFont.headlineLarge,
                          FontWeight.w800,
                          tone,
                        ),
                        _line(
                          l.acceptedTodayLabel,
                          AppFont.caption,
                          FontWeight.w500,
                          p.muted,
                        ),
                        if (busy > 0)
                          _line(
                            l.inWorkCount(busy),
                            AppFont.caption,
                            FontWeight.w600,
                            p.text,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _line(String text, double size, FontWeight weight, Color color) =>
    FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );

/// Tayyor mahsulot — zanjir oxiri: server qoldig'i (sotilgani ayirilgan;
/// filial tanlansa — shu filial ombori). Server bermasa son ko'rsatilmaydi
/// (telefondagi hisobdan sotuv ayirilmay qolishi mumkin) va o'zi qayta
/// urinadi. Ostida bugun qadoqlangani va sotilgani; navbatda yuborilmagan
/// yozuv bo'lsa — ogohlantirish. Faqat ko'rsatkich (bosilmaydi).
class _ReadyStockBar extends ConsumerStatefulWidget {
  const _ReadyStockBar({required this.chain, this.branchId});
  final StockChain chain;
  final int? branchId;

  @override
  ConsumerState<_ReadyStockBar> createState() => _ReadyStockBarState();
}

class _ReadyStockBarState extends ConsumerState<_ReadyStockBar> {
  /// Qoldiq olinmagan bo'lsa qayta so'raydi: Wi-Fi ulanib turib internet
  /// qaytsa telefon ulanish o'zgarishini bildirmaydi.
  late final Timer _retry;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _retry = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!_failed) return;
      ref.invalidate(stockProvider);
      ref.invalidate(branchStockProvider);
      ref.invalidate(salesProvider);
    });
  }

  @override
  void dispose() {
    _retry.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final auth = ref.watch(authProvider);
    // Boshqaruvchi — faqat o'z filiali; admin — tanlangani (null — hammasi).
    final scope =
        widget.branchId ??
        (auth is AuthLoggedIn && auth.user.role == Role.boshqaruvchi
            ? auth.user.branch
            : null);
    final all = ref.watch(stockProvider);
    final stock = ref.watch(branchStockProvider(scope));
    // Eski qiymat saqlanib qolgan bo'lsa ham xatoda ko'rsatilmaydi.
    _failed = all.hasError || stock.hasError;
    // null — sotuvlar olinmadi: "bugun sotildi" ko'rsatilmaydi.
    final salesValue = ref.watch(salesProvider);
    final allSales = salesValue.hasError ? null : salesValue.value;
    final sales = [
      for (final s in allSales ?? const <SaleRecord>[])
        if (scope == null || s.branchId == scope) s,
    ];
    final today = tashkentToday();
    final soldToday = saleSetCount(sales.where((s) => s.date == today));
    final unsent = ref.watch(syncProvider.select((s) => s.pendingCount)) > 0;
    final rows = stock.value;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      // Tor ekranda ham nom, katta raqam va izoh to'liq sig'sin: raqam
      // alohida qatorda.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                CupertinoIcons.cube_box_fill,
                size: AppIcon.lg,
                color: p.accent,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  l.readyStock,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.title,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          if (_failed) ...[
            Text(
              l.stockNotUpdated,
              style: TextStyle(
                fontSize: AppFont.headline,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
            Text(
              l.stockWillRefresh,
              style: TextStyle(fontSize: AppFont.caption, color: p.muted),
            ),
            const SizedBox(height: AppSpace.xs),
          ] else
            // Birinchi yuklanishda son o'rnida "…".
            _line(
              rows == null ? '…' : l.pcsShort(stockSetCount(rows)),
              AppFont.display,
              FontWeight.w800,
              p.text,
            ),
          // Sotilgani qoldiqdan ayirilgan — "+N" deb yozilmaydi (chalg'itadi).
          Text(
            [
              '${l.packedTodayCaption}: ${fmtNum(widget.chain.packedToday)}',
              if (allSales != null)
                '${l.soldTodayCaption}: ${fmtNum(soldToday)}',
            ].join(' · '),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: AppFont.label, color: p.muted),
          ),
          if (unsent) ...[
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                const Icon(
                  CupertinoIcons.clock,
                  size: AppIcon.sm,
                  color: AppColors.orange,
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    l.unsentInaccurate,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppFont.caption,
                      fontWeight: FontWeight.w600,
                      color: AppColors.orange,
                    ),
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
