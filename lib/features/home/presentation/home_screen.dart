import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/dio_client.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../routing/menu.dart';

/// Bosh ekrandagi bitta ko'rsatkich.
class HomeMetric {
  const HomeMetric(this.label, this.value, {this.section, this.hint});

  final String label;
  final String value;
  final String? hint;
  final AppSection? section;
}

/// Rolga qarab qisqa ko'rsatkichlar (TZ 6.2).
final homeMetricsProvider = FutureProvider.autoDispose
    .family<List<HomeMetric>, AppL10n>((ref, l) async {
      final user = ref.watch(currentUserProvider);
      if (user == null) return const [];
      final api = ref.watch(apiClientProvider);
      final filial = ref.watch(selectedFilialProvider);
      final day = apiDate(today());
      switch (user.role) {
        case Role.headManager:
        case Role.assistantManager:
        case Role.boss:
          final batches = await api.get<Map<String, dynamic>>(
            '/batches',
            query: {'status': 'open', 'filial_id': filial, 'limit': 500},
          );
          final works = await api.get<Map<String, dynamic>>(
            '/stage-works',
            query: {'from': day, 'to': day, 'filial_id': filial, 'limit': 500},
          );
          final waiting = <Stage, int>{};
          for (final b in (batches['items'] as List<dynamic>)) {
            final stages = (b as Map<String, dynamic>)['stages'];
            if (stages is! List) continue;
            for (final s in stages) {
              final m = s as Map<String, dynamic>;
              final w = (m['waiting'] as num?)?.toInt() ?? 0;
              final st = Stage.tryParse(m['stage'] as String?);
              if (st != null && w > 0) waiting[st] = (waiting[st] ?? 0) + w;
            }
          }
          var doneQty = 0;
          var doneSum = 0;
          for (final w in (works['items'] as List<dynamic>)) {
            final m = w as Map<String, dynamic>;
            doneQty += (m['qty'] as num).toInt();
            doneSum += (m['amount_uzs'] as num).toInt();
          }
          return [
            HomeMetric(
              l.homeOpenBatches,
              '${batches['total']}',
              section: AppSection.production,
            ),
            HomeMetric(
              l.homeTodayDone,
              l.qtyPcs(groupDigits(doneQty)),
              hint: formatSum(doneSum),
            ),
            for (final s in Stage.values)
              if ((waiting[s] ?? 0) > 0)
                HomeMetric(
                  l.homeWaitingAt(s.title),
                  l.qtyPcs(groupDigits(waiting[s]!)),
                  section: AppSection.production,
                ),
          ];
        case Role.storekeeper:
          final raw = await api.get<Map<String, dynamic>>(
            '/raw-materials',
            query: {'in_stock': true, 'limit': 500},
          );
          final stock = await api.get<List<dynamic>>('/stock');
          var kg = Decimal.zero;
          for (final r in (raw['items'] as List<dynamic>)) {
            kg += Decimal.parse(
              '${(r as Map<String, dynamic>)['remaining_kg']}',
            );
          }
          final pcs = stock.fold<int>(
            0,
            (a, s) => a + ((s as Map<String, dynamic>)['qty'] as num).toInt(),
          );
          return [
            HomeMetric(
              l.homeRawLeft,
              formatKg(kg),
              section: AppSection.rawMaterials,
            ),
            HomeMetric(
              l.homeStockLeft,
              l.qtyPcs(groupDigits(pcs)),
              section: AppSection.stock,
            ),
          ];
        case Role.seller:
          final stock = await api.get<List<dynamic>>('/seller/stock');
          final sales = await api.get<Map<String, dynamic>>(
            '/sales',
            query: {'from': day, 'to': day, 'status': 'active', 'limit': 500},
          );
          final pcs = stock.fold<int>(
            0,
            (a, s) => a + ((s as Map<String, dynamic>)['qty'] as num).toInt(),
          );
          var soldQty = 0;
          var soldSum = 0;
          for (final s in (sales['items'] as List<dynamic>)) {
            final m = s as Map<String, dynamic>;
            soldSum += (m['total_uzs'] as num).toInt();
            for (final i in (m['items'] as List<dynamic>)) {
              soldQty += ((i as Map<String, dynamic>)['qty'] as num).toInt();
            }
          }
          return [
            HomeMetric(
              l.homeSellerStock,
              l.qtyPcs(groupDigits(pcs)),
              section: AppSection.sellerStock,
            ),
            HomeMetric(
              l.homeTodaySales,
              l.qtyPcs(groupDigits(soldQty)),
              hint: formatSum(soldSum),
              section: AppSection.sales,
            ),
          ];
      }
    });

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final user = ref.watch(currentUserProvider);
    final metrics = ref.watch(homeMetricsProvider(l));
    return SectionScaffold(
      section: AppSection.home,
      title: l.sectionHome,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(homeMetricsProvider(l).future),
        child: AsyncBody<List<HomeMetric>>(
          value: metrics,
          onRetry: () => ref.invalidate(homeMetricsProvider(l)),
          data: (list) => LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 600 ? 2 : 1);
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (user != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        l.homeGreeting(user.fullName),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final m in list)
                        SizedBox(
                          width: (c.maxWidth - 32 - (cols - 1) * 12) / cols,
                          child: MetricCard(metric: m),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.metric});

  final HomeMetric metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: metric.section == null
            ? null
            : () => context.go(metric.section!.path),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(metric.label, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 6),
              Text(
                metric.value,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (metric.hint != null)
                Text(metric.hint!, style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Yana" — pastki menyuga sig'magan bo'limlar.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final items = [...menuFor(user.role).more, AppSection.profile];
    return Scaffold(
      appBar: AppBar(title: Text(l.commonMore)),
      body: SectionLinks(items: items),
    );
  }
}

/// Ombor: Xomashyo, Xarajatlar, Tayyor mahsulot.
class WarehouseScreen extends ConsumerWidget {
  const WarehouseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    return SectionScaffold(
      section: AppSection.warehouse,
      title: l.sectionWarehouse,
      body: const SectionLinks(items: AppSection.warehouseChildren),
    );
  }
}

class SectionLinks extends StatelessWidget {
  const SectionLinks({super.key, required this.items});

  final List<AppSection> items;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 56),
                ListTile(
                  minTileHeight: 60,
                  leading: Icon(sectionIcon(items[i])),
                  title: Text(sectionLabel(l, items[i])),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(items[i].path),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
