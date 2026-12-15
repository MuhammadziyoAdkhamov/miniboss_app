import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/branch_repository.dart';
import '../../../../core/router/routes.dart';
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

(IconData, Color) _chainStyle(ChainStep step) => switch (step) {
  ChainStep.cutting => (CupertinoIcons.scissors, AppColors.orange),
  ChainStep.averlok => (Icons.warehouse_rounded, AppColors.slate),
  ChainStep.sewing => (Icons.checkroom, AppColors.blue),
  ChainStep.raspa => (Icons.design_services_rounded, AppColors.pink),
  ChainStep.cleaning => (Icons.cleaning_services_rounded, AppColors.purple),
  ChainStep.piston => (Icons.push_pin_rounded, AppColors.indigo),
  ChainStep.ironing => (Icons.iron_rounded, AppColors.teal),
  ChainStep.packaging => (CupertinoIcons.cube_box_fill, AppColors.green),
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

/// Bo'limlar zanjiri: har bosqichda hozir turgan mol (katta raqam) va bugun
/// qabul qilingani, pastida tayyor mahsulot. Bosilsa — shu bo'lim ekrani.
class StageChain extends ConsumerWidget {
  const StageChain({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AsyncValueView(
      value: ref.watch(stockChainProvider),
      onRetry: () => ref.invalidate(stockChainProvider),
      builder: (chain) {
        // Bichuv → Averlok → Chok → Raspa → Chistka → Dazmol → Upakovka.
        // Bo'limi yo'qlari kulrang: bosilsa qo'shiladi.
        final byStep = {for (final s in chain.steps) s.step: s};
        final auth = ref.watch(authProvider);
        final branch = auth is AuthLoggedIn ? auth.user.branch : null;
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

        Widget stepTile(ChainStep step, StepBalance s) {
          final group = depsOf(step).isEmpty ? [s.department] : depsOf(step);
          return _ChainTile(
            icon: _chainStyle(step).$1,
            color: _chainStyle(step).$2,
            title: step == ChainStep.cutting
                ? l.cutStock
                : context.tr(s.department.baseName),
            value: l.pcsShort(busyNow(group)),
            caption: step == ChainStep.cutting
                ? l.cuttingNow
                : l.stageBusyCaption,
            today: l.acceptedTodayCaption(doneToday(group)),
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
                icon: _chainStyle(step).$1,
                color: _chainStyle(step).$2,
                title: context.tr(packing.baseName),
                value: l.pcsShort(busyNow(depsOf(step))),
                caption: l.stageBusyCaption,
                today: l.acceptedTodayCaption(chain.packedToday),
                onTap: () => _openDepartment(context, ref, depsOf(step)),
              )
            else if (chain.missing.contains(step))
              _ChainTile(
                icon: _chainStyle(step).$1,
                color: AppColors.gray,
                title: step == ChainStep.cutting
                    ? l.cutStock
                    : context.tr(chainStepNames[step]!),
                value: '+',
                onTap: () => _addStep(context, ref, step),
              ),
            // Yordamchi bo'limlar — Bichuvdan keyin.
            if (step == ChainStep.cutting)
              for (final MapEntry(key: name, value: group) in extra.entries)
                _ChainTile(
                  icon: Icons.design_services_rounded,
                  color: AppColors.pink,
                  title: context.tr(name),
                  value: l.pcsShort(busyNow(group)),
                  caption: l.stageBusyCaption,
                  today: l.acceptedTodayCaption(doneToday(group)),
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
            // Telefonda 2 ustun: izohlar kichraymay, o'qiladigan bo'lsin.
            TileGrid(
              phoneColumns: 2,
              gap: AppSpace.md,
              fillLastRow: true,
              children: tiles,
            ),
            if (tiles.isNotEmpty) const SizedBox(height: AppSpace.md),
            _ReadyStockBar(chain: chain),
          ],
        );
      },
    );
  }
}

/// Bosqich plitkasi: rangli fon, nom, katta raqam (jarayonda) va bugungisi.
class _ChainTile extends StatelessWidget {
  const _ChainTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onTap,
    this.caption,
    this.today,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String value;

  /// Katta raqam nima ekanini aytadi ("Jarayonda").
  final String? caption;
  final String? today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      highlightColor: Colors.black.withValues(alpha: 0.12),
      child: SizedBox(
        // Uch barmoq balandligi: nom, katta raqam va ikki izoh sig'adi.
        height: kMinTap * 3,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          // Kenglik — plitkaning o'zi (matn bekorga kichraymaydi); juda katta
          // shriftda butun mazmun birga kichrayadi (toshmaydi).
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
                        Icon(icon, size: AppIcon.md, color: Colors.white),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: _white(
                            title,
                            AppFont.bodyLarge,
                            FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs),
                    _white(value, AppFont.headlineLarge, FontWeight.w800),
                    ?switch (caption) {
                      final c? => _white(c, AppFont.caption, FontWeight.w500),
                      null => null,
                    },
                    ?switch (today) {
                      final t? => _white(t, AppFont.caption, FontWeight.w700),
                      null => null,
                    },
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

Widget _white(String text, double size, FontWeight weight) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: Alignment.centerLeft,
  child: Text(
    text,
    maxLines: 1,
    style: TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: Colors.white,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  ),
);

/// Tayyor mahsulot: server qoldig'i; server bermasa — qadoqlangan minus
/// sotilgan. Faqat ko'rsatkich (bosilmaydi).
class _ReadyStockBar extends ConsumerWidget {
  const _ReadyStockBar({required this.chain});
  final StockChain chain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final stock = ref.watch(stockProvider).value;
    final int inStore;
    if (stock != null) {
      inStore = stockSetCount(stock);
    } else {
      final sales = ref.watch(salesProvider).value ?? const <SaleRecord>[];
      final sold = saleSetCount(sales);
      inStore = (chain.packed - sold).clamp(0, chain.packed);
    }
    final white70 = Colors.white.withValues(alpha: 0.8);
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      // Tor ekranda ham nom, katta raqam va izoh to'liq sig'sin: raqam
      // alohida qatorda.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warehouse_rounded,
                size: AppIcon.xl,
                color: Colors.white,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  l.readyStock,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFont.title,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              l.pcsShort(inStore),
              maxLines: 1,
              style: const TextStyle(
                fontSize: AppFont.display,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            chain.packedToday > 0
                ? '${l.readyForSaleCaption} · '
                      '${l.todayPlus(chain.packedToday)}'
                : l.readyForSaleCaption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: AppFont.label, color: white70),
          ),
        ],
      ),
    );
  }
}
