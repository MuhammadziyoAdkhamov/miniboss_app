import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../catalog/presentation/models_screen.dart';
import '../data/work_repository.dart';
import '../domain/work_models.dart';

/// Modelni tanlash: bosish — tanlash, bosib turish — tahrirlash.
Future<int?> askModel(
  BuildContext context, {
  bool showMoney = false,
  Department? department,
}) => showModalBottomSheet<int>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _ModelPicker(showMoney: showMoney, department: department),
);

class _ModelPicker extends ConsumerWidget {
  const _ModelPicker({required this.showMoney, this.department});
  final bool showMoney;

  /// Ishchining bo'limi: har model yonida oldingi bosqichdan qolgani chiqadi.
  final Department? department;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final catalog = ref.watch(catalogProvider);
    final all = catalog.value?.models ?? const [];
    final dept = department;
    final chain = dept == null ? null : ref.watch(stockChainProvider).value;
    // Qoldig'i bor modellar tepada; null — tekshirilmaydi (son ko'rsatilmaydi).
    final left = <int, int?>{
      for (final m in all)
        m.id: chain == null
            ? null
            : switch (chain.availableFor(dept!, m.id)) {
                final a? => math.max(0, a.left),
                _ => null,
              },
    };
    final models = [...all]
      ..sort((a, b) {
        int rank(int id) => switch (left[id]) {
          final n? when n > 0 => 0,
          null => 1,
          _ => 2,
        };
        return rank(a.id).compareTo(rank(b.id));
      });
    void addModel() => openModelForm(context, ref);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
              child: Text(
                l.pickModel,
                style: TextStyle(
                  fontSize: AppFont.headline,
                  fontWeight: FontWeight.w700,
                  color: p.text,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            if (models.isEmpty && catalog.isLoading)
              const LoadingState()
            else if (models.isEmpty && catalog.hasError)
              ErrorState(
                error: catalog.error!,
                onRetry: () => ref.invalidate(catalogProvider),
              )
            else if (models.isEmpty)
              EmptyState(
                icon: CupertinoIcons.cube_box,
                message: l.noData,
                actionLabel: l.addModel,
                onAction: addModel,
              )
            else ...[
              GroupSection(
                children: [
                  for (final m in models)
                    GroupRow(
                      title: context.tr(m.name),
                      value: switch (left[m.id]) {
                        final n? => l.leftPcs(n),
                        _ => null,
                      },
                      valueColor: (left[m.id] ?? 0) > 0 ? p.success : p.muted,
                      subtitle:
                          left[m.id] == null && showMoney && m.rate != null
                          ? l.pieceRate(fmtNum(m.rate))
                          : null,
                      onTap: () => Navigator.pop(context, m.id),
                      onLongPress: () => openModelForm(context, ref, model: m),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xs,
                  AppSpace.sm,
                  AppSpace.xs,
                  0,
                ),
                child: Text(
                  l.holdToEdit,
                  style: TextStyle(fontSize: AppFont.caption, color: p.muted),
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              AppButton(
                label: l.addModel,
                icon: CupertinoIcons.add,
                kind: AppButtonKind.secondary,
                onPressed: addModel,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
