import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories.dart';
import '../../payroll/data/payroll_providers.dart';
import '../../raw_materials/data/raw_materials_repository.dart';
import '../../production/presentation/cash_screen.dart' show cashProvider;
import '../../sales/sales_providers.dart';
import '../../../theme/app_colors.dart';
import 'boss_dashboard.dart';
import '../../../core/api/dio_client.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/ios_kit.dart'
    show GroupRow, GroupSection, PageList;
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
      final day = apiDate(today());
      switch (user.role) {
        case Role.headManager:
        case Role.assistantManager:
        case Role.boss:
          return const [];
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
    final isManager =
        user != null &&
        (user.role == Role.headManager || user.role == Role.assistantManager);
    if (user?.role == Role.boss) {
      return SectionScaffold(
        section: AppSection.home,
        title: '${today().day}-${monthName(today().month)}',
        body: const BossDashboard(),
      );
    }
    if (isManager) {
      return SectionScaffold(
        section: AppSection.home,
        // Tepada filial tugmasi bor — sarlavha qisqa, lekin katta qoladi.
        title: '${today().day}-${monthName(today().month)}',
        body: const BossDashboard(showRevenue: false),
      );
    }
    final metrics = ref.watch(homeMetricsProvider(l));
    return SectionScaffold(
      section: AppSection.home,
      title: dayHeading(today()),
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

/// Shu oy xarajatlari jami (tanlangan filial), hamma sahifasi bilan.
final _monthExpensesProvider = FutureProvider.autoDispose<int>((ref) async {
  final repo = ref.watch(expensesRepositoryProvider);
  final filial = ref.watch(selectedFilialProvider);
  final now = today();
  const limit = 500;
  var sum = 0;
  var seen = 0;
  for (var page = 1; ; page++) {
    final p = await repo.list({
      'filial_id': filial,
      'from': apiDate(DateTime(now.year, now.month)),
      'to': apiDate(now),
      'page': page,
      'limit': limit,
    });
    sum += p.items.fold(0, (a, e) => a + e.amountUzs);
    seen += p.items.length;
    if (p.items.length < limit || seen >= p.total) return sum;
  }
});

/// Ombordagi xomashyo qoldig'i, kg (tanlangan filial).
final _rawLeftProvider = FutureProvider.autoDispose<Decimal>((ref) async {
  final repo = ref.watch(rawMaterialsRepositoryProvider);
  final filial = ref.watch(selectedFilialProvider);
  const limit = 500;
  var kg = Decimal.zero;
  var seen = 0;
  for (var page = 1; ; page++) {
    final p = await repo.list(
      filialId: filial,
      inStock: true,
      page: page,
      limit: limit,
    );
    for (final r in p.items) {
      kg += Decimal.parse(r.remainingKg);
    }
    seen += p.items.length;
    if (p.items.length < limit || seen >= p.total) return kg;
  }
});

/// Yuklanayotgan son "…", olinmagani "—": 0 bilan adashtirilmasin.
String _shown<T>(AsyncValue<T> v, String Function(T) text) => v.hasValue
    ? text(v.requireValue)
    : v.hasError
    ? '—'
    : '…';

/// Pul: Kassa, Sotuv, Oylik, Xarajatlar. Har qatorda asosiy soni.
class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentUserProvider)?.role;
    final filial = ref.watch(selectedFilialProvider);
    final cash = ref.watch(cashProvider);
    return SectionScaffold(
      section: AppSection.money,
      title: 'Pul',
      body: SectionLinks(
        items: role == null ? const [] : childrenOf(role, AppSection.money),
        onRefresh: () {
          ref.invalidate(cashProvider);
          ref.invalidate(todayOverviewProvider);
          ref.invalidate(payrollMonthProvider);
          ref.invalidate(_monthExpensesProvider);
        },
        values: {
          AppSection.cash: (
            // Kassa hamma filial uchun bitta.
            filial == null ? "So'm qoldig'i" : "So'm qoldig'i, hamma filial",
            _shown(cash, (c) => formatSum(c.balanceUzs.round())),
          ),
          AppSection.sales: (
            'Bugun',
            _shown(
              ref.watch(todayOverviewProvider),
              (o) => formatSum(
                (num.tryParse('${o['revenue_uzs'] ?? 0}') ?? 0).round(),
              ),
            ),
          ),
          AppSection.payroll: (
            'Berilmagan ish haqi',
            _shown(
              ref.watch(payrollMonthProvider((apiMonth(today()), filial))),
              (p) => formatSum(p.rows.fold(0, (a, r) => a + r.closingUzs)),
            ),
          ),
          AppSection.expenses: (
            'Shu oyda',
            _shown(ref.watch(_monthExpensesProvider), formatSum),
          ),
        },
      ),
    );
  }
}

/// Ombor: Xomashyo, Tayyor mahsulot (Xarajatlar "Pul" yo'q rollarda).
class WarehouseScreen extends ConsumerWidget {
  const WarehouseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final role = ref.watch(currentUserProvider)?.role;
    return SectionScaffold(
      section: AppSection.warehouse,
      title: l.sectionWarehouse,
      body: SectionLinks(
        items: role == null ? const [] : childrenOf(role, AppSection.warehouse),
        titles: const {AppSection.sellerStock: 'Sotuv narxlari'},
        onRefresh: () {
          ref.invalidate(_rawLeftProvider);
          ref.invalidate(finishedStockProvider);
        },
        values: {
          AppSection.rawMaterials: (
            'Qoldiq',
            _shown(ref.watch(_rawLeftProvider), formatKg),
          ),
          AppSection.sellerStock: ('Sotuvchi shu narxda sotadi', ''),
          AppSection.stock: (
            'Omborda',
            _shown(
              ref.watch(finishedStockProvider),
              (rows) =>
                  '${groupDigits(rows.fold(0, (a, r) => a + r.qty))} dona',
            ),
          ),
          if (role != null &&
              childrenOf(
                role,
                AppSection.warehouse,
              ).contains(AppSection.expenses))
            AppSection.expenses: (
              'Shu oyda',
              _shown(ref.watch(_monthExpensesProvider), formatSum),
            ),
        },
      ),
    );
  }
}

class SectionLinks extends StatelessWidget {
  const SectionLinks({
    super.key,
    required this.items,
    this.values = const {},
    this.titles = const {},
    this.onRefresh,
  });

  final List<AppSection> items;

  /// Bo'lim nomini shu sahifada boshqacha yozish.
  final Map<AppSection, String> titles;

  /// Bo'lim → (son nimaniki ekani, son).
  final Map<AppSection, (String, String)> values;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return PageList(
      onRefresh: onRefresh,
      children: [
        GroupSection(
          children: [
            for (final s in items)
              GroupRow(
                icon: sectionIcon(s),
                iconColor: sectionColor(s),
                title: titles[s] ?? sectionLabel(l, s),
                subtitle: values[s]?.$1,
                value: values[s]?.$2,
                valueColor: (values[s]?.$2.startsWith(RegExp('[-−]')) ?? false)
                    ? context.appPalette.danger
                    : null,
                onTap: () => context.go(s.path),
              ),
          ],
        ),
      ],
    );
  }
}
