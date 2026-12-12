import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/stock_chain.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../../moliya/presentation/model_cost_card.dart';
import '../data/model_details_repository.dart';
import '../data/piece_rate_repository.dart';
import 'model_photo.dart';
import '../../../core/theme/tokens.dart';

/// Model kartasining o'ng burchagidagi "i": model ma'lumoti va narxlari.
class ModelInfoButton extends StatelessWidget {
  const ModelInfoButton({super.key, required this.modelId});
  final int modelId;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.modelInfo,
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ModelInfoSheet(modelId: modelId),
    ),
    icon: Icon(
      CupertinoIcons.info_circle,
      size: AppIcon.md,
      color: context.appPalette.muted,
    ),
  );
}

class ModelInfoSheet extends ConsumerWidget {
  const ModelInfoSheet({super.key, required this.modelId});
  final int modelId;

  /// Rasm katta ko'rinsin: bichuvchi chizmani bir qarashda tanisin.
  static const double _photoHeight = 200;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final api = ref.watch(apiModeProvider);
    final auth = ref.watch(authProvider);
    final isBoss = auth is AuthLoggedIn && auth.user.role == Role.bos;
    final catalog = ref.watch(catalogProvider).value;
    final hasPhoto =
        catalog?.models.any((m) => m.id == modelId && m.photo != null) ??
        false;
    final allowed = api && (ref.watch(ratesAllowedProvider).value ?? false);
    final rates = allowed
        ? ref.watch(pieceRatesProvider(modelId)).value ?? const <PieceRate>[]
        : const <PieceRate>[];
    final depts = {
      for (final d
          in ref.watch(departmentsProvider).value ?? const <Department>[])
        d.id: d,
    };
    ModelDetails? details;
    if (isBoss && api) {
      details = ref.watch(modelDetailsProvider).value?[modelId];
    }

    // Bo'lim → [(qism, narx)], bo'limlar zanjir tartibida.
    final byDept = <int, List<(String, Decimal)>>{};
    for (final r in rates) {
      if (!depts.containsKey(r.departmentId) || r.price <= Decimal.zero) {
        continue;
      }
      byDept.putIfAbsent(r.departmentId, () => []).add((
        catalog?.type(r.typeId) ?? '${r.typeId}',
        r.price,
      ));
    }
    final order = byDept.keys.toList()
      ..sort((a, b) {
        final ca = chainStepOf(depts[a]!)?.index ?? 99;
        final cb = chainStepOf(depts[b]!)?.index ?? 99;
        return ca != cb ? ca.compareTo(cb) : a.compareTo(b);
      });

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          0,
          AppSpace.xl,
          AppSpace.xl,
        ),
        children: [
          Text(
            context.tr(catalog?.model(modelId) ?? '$modelId'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: AppFont.titleLarge,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (details?.code case final c? when c.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.xxs),
              child: Text(
                '${l.modelCode}: $c',
                style: TextStyle(fontSize: AppFont.body, color: p.muted),
              ),
            ),
          // Rasm yo'q bo'lsa bo'sh joy qolmaydi.
          if (hasPhoto) ...[
            const SizedBox(height: AppSpace.lg),
            ModelPhoto(modelId: modelId, height: _photoHeight),
          ],
          if (details?.extraName case final n? when n.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpace.xl),
            GroupSection(
              title: l.extraService,
              children: [
                GroupRow(
                  title: n,
                  value: somText(context, details!.extraPrice ?? Decimal.zero),
                ),
              ],
            ),
          ],
          if (allowed) ...[
            const SizedBox(height: AppSpace.xl),
            if (order.isEmpty)
              EmptyState(
                icon: CupertinoIcons.money_dollar_circle,
                message: l.noPricesYet,
              )
            else
              for (final (i, id) in order.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpace.xl),
                GroupSection(
                  title: context.tr(depts[id]!.fullName),
                  children: [
                    for (final (part, price) in byDept[id]!)
                      GroupRow(
                        title: context.tr(part),
                        value: somText(context, price),
                      ),
                  ],
                ),
              ],
          ],
          if (isBoss && api) ...[
            const SizedBox(height: AppSpace.xl),
            ModelCostCard(modelId: modelId),
          ],
        ],
      ),
    );
  }
}
