// Dizaynni soxta sonlar bilan ko'rish: flutter build web -t tool/dash_preview.dart --no-web-resources-cdn, keyin ?s=home|stats|view&t=dark|light. Ilovaga kirmaydi.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miniboss/core/auth/permissions.dart';
import 'package:miniboss/core/auth/role.dart';
import 'package:miniboss/core/auth/session.dart';
import 'package:miniboss/core/auth/user.dart';
import 'package:miniboss/core/domain/stage.dart';
import 'package:miniboss/core/format/date.dart';
import 'package:miniboss/core/widgets/ios_kit.dart';
import 'package:miniboss/features/home/presentation/boss_dashboard.dart';
import 'package:miniboss/features/payroll/data/payroll_providers.dart';
import 'package:miniboss/features/payroll/domain/payroll.dart';
import 'package:miniboss/features/production/data/production_repository.dart';
import 'package:miniboss/features/production/domain/production.dart';
import 'package:miniboss/features/sales/domain/sale.dart';
import 'package:miniboss/features/sales/sales_providers.dart';
import 'package:miniboss/features/stats/presentation/overview_tab.dart';
import 'package:miniboss/features/stats/presentation/stats_view.dart';
import 'package:miniboss/l10n/app_localizations.dart';
import 'package:miniboss/theme/app_colors.dart';
import 'package:miniboss/theme/app_theme.dart';

void main() {
  final mode = Uri.base.queryParameters['t'] == 'light'
      ? AppThemeMode.light
      : AppThemeMode.dark;
  final screen = Uri.base.queryParameters['s'] ?? 'home';
  final t = today();
  final rev = [31, 28, 36, 22, 40, 43, 48];
  final stages = [
    for (final (i, s) in Stage.values.indexed)
      StageSummary(
        stage: s,
        workers: 5,
        waiting: [0, 80, 140, 60, 20, 45, 30, 15, 10][i % 9],
        given: [6, 120, 300, 50, 40, 30, 20, 10, 5][i % 9],
        inProcess: [0, 200, 620, 250, 90, 60, 160, 40, 20][i % 9],
        doneToday: [6, 420, 1385, 300, 290, 260, 240, 220, 200][i % 9],
      ),
  ];
  final days = [
    for (var i = 15; i >= 0; i--)
      (
        day: apiDate(t.subtract(Duration(days: i))),
        produced: 180 + (i * 37) % 120 + (15 - i) * 6,
        sold: 140 + (i * 53) % 110 + (15 - i) * 5,
      ),
  ];
  runApp(
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(
          const User(
            id: 1,
            fullName: 'Boshliq',
            role: Role.boss,
            isActive: true,
          ),
        ),
        filialsProvider.overrideWith(
          (ref) => [const Filial(id: 1, name: 'Chilonzor', isMain: true)],
        ),
        weekRevenueProvider.overrideWith(
          (ref) => [
            for (var i = 0; i < 7; i++)
              (
                day: t.subtract(Duration(days: 6 - i)),
                revenue: rev[i] * 1000000 + 250000,
                sold: rev[i] * 6,
              ),
          ],
        ),
        openBatchCountProvider.overrideWith((ref) => 14),
        stageSummariesProvider.overrideWith((ref) => stages),
        finishedStockProvider.overrideWith(
          (ref) => [
            const StockRow(filialId: 1, modelId: 1, modelName: 'A', qty: 3480),
          ],
        ),
        payrollMonthProvider.overrideWith(
          (ref, a) => Payroll(
            month: a.$1,
            rows: const [
              PayrollRow(
                workerId: 1,
                fullName: 'X',
                filialId: 1,
                position: 'tikuv',
                isActive: true,
                openingUzs: 0,
                qty: 1,
                earnedUzs: 115000000,
                advancesUzs: 20000000,
                paidUzs: 23600000,
                closingUzs: 71400000,
              ),
            ],
          ),
        ),
        overviewProvider.overrideWith(
          (ref, a) => OverviewData(
            current: OverviewNumbers.parse({
              'produced_qty': 6820,
              'sold_qty': 5940,
              'revenue_uzs': 912000000,
              'raw_purchase_uzs': 353000000,
              'expenses_uzs': 142000000,
              'wages_uzs': 231000000,
            }),
            previous: OverviewNumbers.parse({
              'produced_qty': 6090,
              'sold_qty': 5550,
              'revenue_uzs': 850000000,
              'raw_purchase_uzs': 300000000,
              'expenses_uzs': 136000000,
              'wages_uzs': 231000000,
            }),
            stages: [
              for (final s in stages)
                StageLoad(
                  stage: s.stage,
                  name: s.stage.title,
                  waiting: s.waiting,
                  inProcess: s.inProcess,
                ),
            ],
            stock: const [StockLine('Kofta · Ko\'k', 3480)],
            models: const [ModelLine('Kofta 101', 2400, 2100)],
            loadedAt: DateTime.now(),
            netProfit: 186300000,
            daily: days,
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(mode),
        locale: const Locale('uz'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          AppL10n.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (c, child) => AppTextScale(child: child),
        home: Scaffold(
          appBar: AppBar(
            title: Text(screen == 'home' ? '16-dekabr' : 'Statistika'),
          ),
          body: screen == 'view'
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: [StatsView(data: _sample)],
                )
              : screen == 'home'
              ? const BossDashboard()
              : OverviewTab(
                  filialId: null,
                  from: apiDate(DateTime(t.year, t.month)),
                  to: apiDate(t),
                ),
        ),
      ),
    ),
  );
}

const _sample = {
  'from': '2026-12-01',
  'to': '2026-12-16',
  'net_profit_uzs': 186300000,
  'revenue_uzs': 912000000,
  'cost_uzs': 725700000,
  'sold_qty': 5940,
  'by_model': [
    {
      'model_id': 1,
      'model_name': 'Kofta 101',
      'sold_qty': 2100,
      'revenue_uzs': 315000000,
      'net_profit_uzs': 72000000,
    },
    {
      'model_id': 2,
      'model_name': 'Ishton 204',
      'sold_qty': 1600,
      'revenue_uzs': 224000000,
      'net_profit_uzs': 51000000,
    },
    {
      'model_id': 3,
      'model_name': 'Komplekt bolalar',
      'sold_qty': 1300,
      'revenue_uzs': 247000000,
      'net_profit_uzs': 43500000,
    },
    {
      'model_id': 4,
      'model_name': 'Futbolka 7',
      'sold_qty': 940,
      'revenue_uzs': 126000000,
      'net_profit_uzs': 19800000,
    },
  ],
  'by_stage': [
    {'stage': 'overlok', 'done_qty': 4200, 'brak_qty': 12},
    {'stage': 'tikuv', 'done_qty': 3900, 'brak_qty': 30},
    {'stage': 'dazmol', 'done_qty': 3100, 'brak_qty': 4},
  ],
  'by_day': [
    {'date': '2026-12-12', 'revenue_uzs': 51000000, 'sold_qty': 320},
    {'date': '2026-12-13', 'revenue_uzs': 44000000, 'sold_qty': 290},
    {'date': '2026-12-14', 'revenue_uzs': 60000000, 'sold_qty': 380},
    {'date': '2026-12-15', 'revenue_uzs': 43000000, 'sold_qty': 270},
    {'date': '2026-12-16', 'revenue_uzs': 48250000, 'sold_qty': 312},
  ],
};
