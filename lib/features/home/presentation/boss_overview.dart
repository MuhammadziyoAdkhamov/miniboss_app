import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/stock_chain.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../../moliya/data/cost_repository.dart';
import '../../moliya/data/finance_repository.dart';
import '../../moliya/data/profit_provider.dart';
import '../../oylik/data/salary_repository.dart';
import '../../sotuv/data/sale_repository.dart';
import '../../sotuv/domain/sale_models.dart';

part 'boss/overview_money.dart';
part 'boss/overview_attention.dart';
part 'boss/overview_production.dart';

/// Boshliqning asosiy oynasi: davr, filial tablari (Umumiy | 1 | 2 | 3),
/// aniq pul (foyda = tushum − sotilganlar tannarxi − xarajat), hozirgi
/// jarayon va diqqat talab qiladigan narsalar. Boshqa bo'limlar — ≡ menyuda.
/// Davr "Hisobotlar" bilan umumiy — ikkala joyda bir xil son.
class BossBranchNotifier extends Notifier<int> {
  @override
  int build() => 0; // 0 — umumiy
  void set(int v) => state = v;
}

final bossBranchProvider = NotifierProvider<BossBranchNotifier, int>(
  BossBranchNotifier.new,
);

class BossOverview extends ConsumerWidget {
  const BossOverview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final branch = ref.watch(bossBranchProvider);
    final l = context.l10n;
    final period = ref.watch(financePeriodProvider);
    // Bosh sahifada aniq kun tanlanmaydi: u faqat "Hisobotlar"da.
    final shown =
        period == FinancePeriod.specificDate || period == FinancePeriod.year
        ? FinancePeriod.today
        : period;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Segments<FinancePeriod>(
          choices: [
            Choice(FinancePeriod.today, l.today),
            Choice(FinancePeriod.yesterday, l.yesterday),
            Choice(FinancePeriod.week, l.last7Days),
            Choice(FinancePeriod.month, l.thisMonth),
          ],
          value: shown,
          onChanged: ref.read(financePeriodProvider.notifier).set,
        ),
        if (branches.length > 1) ...[
          const SizedBox(height: AppSpace.sm),
          _Segments<int>(
            choices: [
              Choice(0, l.overall),
              for (final b in branches)
                Choice(b.id, branchName(context, b.id, branches)),
            ],
            value: branches.any((b) => b.id == branch) ? branch : 0,
            onChanged: ref.read(bossBranchProvider.notifier).set,
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        if (branch == 0 || branches.length < 2) ...[
          const _MoneyBlock(),
          const SizedBox(height: AppSpace.xl),
          const _Attention(),
          const _Process(branch: null),
          const SizedBox(height: AppSpace.xl),
          const _BranchTable(),
        ] else ...[
          _BranchMoney(branch: branch),
          const SizedBox(height: AppSpace.xl),
          _Process(branch: branch),
        ],
      ],
    );
  }
}

/// Davrdagi tugagan ish yozuvlari ("Jarayonda"siz).
FinanceRange _range(WidgetRef ref) => financeRange(
  ref.watch(financePeriodProvider),
  selectedDate: ref.watch(financeSelectedDateProvider),
);

/// Bir qatorli teng tanlov tugmalari (davr, filial). Telefonda 4 tagacha
/// tugma bitta qatorga sig'adi; ko'p bo'lsa yoki ekran keng bo'lsa —
/// odatdagi [ChoiceGroup].
class _Segments<T> extends StatelessWidget {
  const _Segments({
    required this.choices,
    required this.value,
    required this.onChanged,
  });
  final List<Choice<T>> choices;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (choices.length > 4 || box.maxWidth >= 600) {
        return ChoiceGroup<T>(
          choices: choices,
          value: value,
          onChanged: onChanged,
        );
      }
      final p = context.appPalette;
      return Row(
        children: [
          for (final (i, c) in choices.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Semantics(
                button: true,
                selected: c.value == value,
                child: Material(
                  color: c.value == value ? p.accent : p.fill,
                  borderRadius: BorderRadius.circular(AppRadius.round),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onChanged(c.value),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: kMinTap),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.xs,
                          vertical: AppSpace.md,
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              c.label,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: AppFont.bodyLarge,
                                fontWeight: c.value == value
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: c.value == value ? p.onAccent : p.text,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// Bo'lim sarlavhasi (Jarayon, Filiallar bo'yicha ish).
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.xs,
      0,
      AppSpace.xs,
      AppSpace.sm,
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppFont.titleLarge,
        fontWeight: FontWeight.w800,
        color: context.appPalette.text,
      ),
    ),
  );
}

/// Bo'lim ostidagi qisqa izoh.
class _Footnote extends StatelessWidget {
  const _Footnote(this.text, {this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.xs,
      AppSpace.sm,
      AppSpace.xs,
      0,
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppFont.caption,
        color: color ?? context.appPalette.muted,
      ),
    ),
  );
}
