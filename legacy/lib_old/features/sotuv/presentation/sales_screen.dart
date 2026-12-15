import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:decimal/decimal.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../moliya/data/cost_repository.dart';
import '../data/sale_repository.dart';
import '../domain/sale_models.dart';
import '../../../core/theme/tokens.dart';

/// Sotuv tarixi filtri (bos): 0 — hamma filial.
class _SalesBranch extends Notifier<int> {
  @override
  int build() => 0;
  void set(int v) => state = v;
}

final _salesBranchProvider = NotifierProvider<_SalesBranch, int>(
  _SalesBranch.new,
);

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  Future<void> _manage(
    BuildContext context,
    WidgetRef ref,
    _SaleView v, {
    required bool isBos,
  }) async {
    final l = context.l10n;
    final s = v.first;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Komplekt soni o'zgarmaydi: o'chirib, qayta sotiladi.
            if (!v.isKit)
              ListTile(
                leading: Icon(
                  CupertinoIcons.pencil,
                  color: context.appPalette.accent,
                ),
                title: Text(l.editQuantity),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
            if (isBos)
              ListTile(
                leading: Icon(
                  CupertinoIcons.money_dollar,
                  color: context.appPalette.accent,
                ),
                title: Text(v.isKit ? l.kitPriceEdit : l.unitPrice),
                onTap: () => Navigator.pop(ctx, 'price'),
              ),
            ListTile(
              leading: Icon(
                CupertinoIcons.person,
                color: context.appPalette.accent,
              ),
              title: Text(l.changeCustomer),
              onTap: () => Navigator.pop(ctx, 'customer'),
            ),
            ListTile(
              leading: Icon(
                CupertinoIcons.delete,
                color: context.appPalette.danger,
              ),
              title: Text(l.delete),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    final repo = ref.read(saleRepositoryProvider);
    try {
      if (action == 'edit') {
        final q = await askNumber(
          context,
          title: l.editQuantity,
          initial: s.quantity,
        );
        if (q != null && q > 0) await repo.updateSale(s.id, quantity: q);
      } else if (action == 'price') {
        final text = await askText(
          context,
          title: v.isKit ? l.kitPriceEdit : l.unitPrice,
          label: l.som,
          initial: v.unitPrice?.toString() ?? '',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        );
        final p = Decimal.tryParse(
          (text ?? '').replaceAll(' ', '').replaceAll(',', '.'),
        );
        if (p == null || p < Decimal.zero) return;
        if (v.isKit) {
          await repo.setKitPrice(v.rows, p);
        } else {
          await repo.updateSale(s.id, price: p);
        }
      } else if (action == 'customer') {
        final list = await ref.read(customersProvider('').future);
        if (!context.mounted) return;
        final id = await showModalBottomSheet<int>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (ctx) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.lg,
              ),
              child: GroupSection(
                children: [
                  for (final c in list)
                    GroupRow(
                      icon: CupertinoIcons.person_fill,
                      iconColor: AppColors.indigo,
                      title: context.tr(c.name),
                      onTap: () => Navigator.pop(ctx, c.id),
                    ),
                ],
              ),
            ),
          ),
        );
        if (id != null) {
          for (final r in v.rows) {
            await repo.updateSale(r.id, customerId: id);
          }
        }
      } else if (await confirmDialog(
        context,
        l.deleteQuestion,
        confirmLabel: l.delete,
      )) {
        await repo.deleteSale(s.id);
      }
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final isBos = state is AuthLoggedIn && state.user.role == Role.bos;
    final canManage =
        state is AuthLoggedIn &&
        (state.user.role == Role.bos || state.user.role == Role.sotuvchi);
    final sales = ref.watch(salesProvider);
    final catalog = ref.watch(catalogProvider).value;
    final branches = isBos
        ? ref.watch(branchesProvider).value ?? const <Branch>[]
        : const <Branch>[];
    final branch = ref.watch(_salesBranchProvider);
    // Bos: har sotuvda foyda — sotuv paytidagi tannarx bilan (komplekt
    // sotuvida server yozadi), bo'lmasa joriy tannarx.
    final costs = isBos ? ref.watch(modelCostsProvider).value : null;
    Decimal? profitOf(_SaleView v) {
      if (costs == null) return null;
      var sum = Decimal.zero;
      for (final s in v.rows) {
        final snap = s.costSnapshot;
        final unit = snap != null && snap > Decimal.zero
            ? snap
            : costs[s.modelId]?.partCost(s.typeId);
        if (unit == null || s.total == null) return null;
        sum += s.total! - unit * Decimal.fromInt(s.quantity);
      }
      return sum;
    }

    final names = {
      for (final c
          in ref.watch(customersProvider('')).value ?? const <Customer>[])
        c.id: c.name,
    };

    return AppShell(
      title: switch (ref.watch(authProvider)) {
        AuthLoggedIn(:final user) when user.role == Role.sotuvchi => l.mySales,
        _ => l.salesAll,
      },
      activePath: Routes.sales,
      child: AsyncValueView(
        value: sales,
        onRetry: () => ref.invalidate(salesProvider),
        builder: (all) {
          final list = [
            for (final s in all)
              if (branch == 0 || s.branchId == branch) s,
          ];
          final byDay = <DateTime, List<SaleRecord>>{};
          for (final s in list) {
            byDay.putIfAbsent(s.date, () => []).add(s);
          }
          // Komplekt qatorlari — bitta qator.
          List<_SaleView> views(List<SaleRecord> day) {
            final kits = <String, _SaleView>{};
            final out = <_SaleView>[];
            for (final s in day) {
              final k = s.kitId;
              if (k == null) {
                out.add(_SaleView([s]));
              } else if (kits[k] case final v?) {
                v.rows.add(s);
              } else {
                out.add(kits[k] = _SaleView([s]));
              }
            }
            return out;
          }

          final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
          return PageList(
            onRefresh: () => ref.invalidate(salesProvider),
            children: [
              if (branches.length > 1)
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.overall),
                    for (final b in branches)
                      Choice(b.id, branchName(context, b.id, branches)),
                  ],
                  value: branch,
                  onChanged: ref.read(_salesBranchProvider.notifier).set,
                ),
              if (days.isEmpty)
                const EmptyState(icon: CupertinoIcons.bag)
              else if (canManage)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                  child: Text(
                    l.holdToEdit,
                    style: TextStyle(
                      fontSize: AppFont.caption,
                      color: context.appPalette.muted,
                    ),
                  ),
                ),
              for (final d in days)
                SectionCard(
                  title: dayHeading(context, d),
                  trailing: Text(
                    l.pcs(saleSetCount(byDay[d]!)),
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      color: context.appPalette.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Column(
                    children: [
                      for (final (i, v) in views(byDay[d]!).indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        _SaleRow(
                          title: catalog == null
                              ? ''
                              : productLabel(
                                  context,
                                  catalog,
                                  modelId: v.first.modelId,
                                  part: v.isKit
                                      ? v.rows
                                            .map((r) => catalog.type(r.typeId))
                                            .join(' + ')
                                      : null,
                                  typeId: v.first.typeId,
                                  colorId: v.first.colorId,
                                  sizeId: v.first.sizeId,
                                ),
                          customer: names[v.first.customerId] == null
                              ? null
                              : context.tr(names[v.first.customerId]!),
                          qty: l.pcsShort(v.first.quantity),
                          total: isBos && v.total != null
                              ? somText(context, v.total)
                              : null,
                          profit: profitOf(v),
                          onLongPress: canManage
                              ? () => _manage(context, ref, v, isBos: isBos)
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Sotuv tarixidagi bitta qator: oddiy sotuv yoki komplekt (hamma qismi).
class _SaleView {
  _SaleView(this.rows);
  final List<SaleRecord> rows;
  SaleRecord get first => rows.first;
  bool get isKit => first.kitId != null;

  /// Jami summa; biror qism narxsiz bo'lsa null.
  Decimal? get total {
    var sum = Decimal.zero;
    for (final r in rows) {
      final t = r.total;
      if (t == null) return null;
      sum += t;
    }
    return sum;
  }

  /// 1 dona (komplekt bo'lsa — 1 komplekt) narxi.
  Decimal? get unitPrice {
    var sum = Decimal.zero;
    for (final r in rows) {
      if (r.price == null) return null;
      sum += r.price!;
    }
    return sum;
  }
}

/// Sotuv qatori: chapda mahsulot va mijoz, o'ngda soni, summa va foyda.
/// Bosib turilsa — tahrirlash menyusi.
class _SaleRow extends StatelessWidget {
  const _SaleRow({
    required this.title,
    required this.qty,
    this.customer,
    this.total,
    this.profit,
    this.onLongPress,
  });
  final String title;
  final String qty;
  final String? customer;
  final String? total;
  final Decimal? profit;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final l = context.l10n;
    final profit = this.profit;
    Widget fit(String text, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(text, maxLines: 1, style: style),
    );
    return InkWell(
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFont.body,
                          fontWeight: FontWeight.w600,
                          color: p.text,
                        ),
                      ),
                      if (customer != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpace.xxs),
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.person,
                                size: AppIcon.sm,
                                color: p.muted,
                              ),
                              const SizedBox(width: AppSpace.xs),
                              Flexible(
                                child: Text(
                                  customer!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppFont.label,
                                    color: p.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.45),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      fit(
                        qty,
                        TextStyle(
                          fontSize: AppFont.bodyLarge,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                      if (total != null)
                        fit(
                          total!,
                          TextStyle(
                            fontSize: AppFont.body,
                            fontWeight: FontWeight.w600,
                            color: p.accent,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      if (profit != null)
                        fit(
                          '${l.profit}: ${somText(context, profit.round())}',
                          TextStyle(
                            fontSize: AppFont.caption,
                            fontWeight: FontWeight.w600,
                            color: profit < Decimal.zero ? p.danger : p.success,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
