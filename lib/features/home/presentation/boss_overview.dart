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
import '../../../core/widgets/adaptive_scaffold.dart';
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
import '../../moliya/presentation/finance_parts.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../../oylik/data/salary_repository.dart';
import '../../oylik/domain/salary_models.dart';
import '../../sotuv/data/sale_repository.dart';
import '../../sotuv/domain/sale_models.dart';
import '../../xodimlar/data/staff_repository.dart';

part 'boss/overview_money.dart';
part 'boss/overview_today.dart';
part 'boss/overview_production.dart';
part 'boss/branches_screen.dart';

/// Boshliqning asosiy oynasi — bugungi holat bir qarashda: aniq sana,
/// davr va filial tanlovi, so'ng bo'limlar tartib bilan:
/// 1) Pul (foyda, tushum, chiqim); 2) Ishlab chiqarish (har bosqich
/// alohida); 3) Sotuv va ombor; 4) Oylik, qarz, zakazlar.
/// Jarayon va filiallar jadvali — ≡ menyudagi "Filiallar" bo'limida.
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
    final split = branches.length > 1 && branches.any((b) => b.id == branch);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PeriodPicker(),
        if (branches.length > 1) ...[
          const SizedBox(height: AppSpace.sm),
          _ScrollChips<int>(
            choices: [
              Choice(0, l.overall),
              for (final b in branches)
                Choice(b.id, branchName(context, b.id, branches)),
            ],
            value: split ? branch : 0,
            onChanged: ref.read(bossBranchProvider.notifier).set,
          ),
        ],
        const SizedBox(height: AppSpace.xl),
        if (!split) ...[
          _SectionTitle(l.moneyTitle),
          const _MoneyBlock(),
          const SizedBox(height: AppSpace.xl),
          const _ProductionStages(branch: null),
          const SizedBox(height: AppSpace.xl),
          const _SalesStock(),
          const SizedBox(height: AppSpace.xl),
          const _Dues(),
        ] else
          _BranchReport(branch: branch, full: false),
      ],
    );
  }
}

/// Tanlangan davr oralig'i. Davr "Hisobotlar" bilan umumiy: u yerda aniq
/// kun yoki yil tanlangan bo'lsa, bu yerda ham o'sha davr (sarlavhada
/// yoziladi) — pul va ishlab chiqarish sonlari bir xil davrdan.
FinanceRange _range(WidgetRef ref) => financeRange(
  ref.watch(financePeriodProvider),
  selectedDate: ref.watch(financeSelectedDateProvider),
);

/// Aniq sana sarlavhasi va davr tugmalari (Bugun / Kecha / 7 kun / Shu oy).
/// Bosh sahifa, "Filiallar" va filial sahifasida bir xil.
class _PeriodPicker extends ConsumerWidget {
  const _PeriodPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final period = ref.watch(financePeriodProvider);
    final r = _range(ref);
    final p = context.appPalette;
    final label = switch (period) {
      FinancePeriod.today => l.today,
      FinancePeriod.yesterday => l.yesterday,
      FinancePeriod.specificDate => l.specificDate,
      FinancePeriod.week => l.last7Days,
      FinancePeriod.month => l.thisMonth,
      FinancePeriod.year => l.thisYear,
    };
    // Bir kun — to'liq sana hafta kuni bilan; oraliq — "6–12 dekabr 2026".
    final date = r.from == r.to
        ? fullDate(context, r.from)
        : rangeLabel(context, r.from, r.to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xs,
            AppSpace.xs,
            AppSpace.xs,
            AppSpace.md,
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: TextStyle(color: p.accent),
                ),
                TextSpan(text: ' · $date'),
              ],
            ),
            style: TextStyle(
              fontSize: AppFont.title,
              fontWeight: FontWeight.w800,
              color: p.text,
            ),
          ),
        ),
        _Segments<FinancePeriod>(
          choices: [
            Choice(FinancePeriod.today, l.today),
            Choice(FinancePeriod.yesterday, l.yesterday),
            Choice(FinancePeriod.week, l.last7Days),
            Choice(FinancePeriod.month, l.thisMonth),
          ],
          // Aniq kun / yil ("Hisobotlar"da tanlangan) — hech biri
          // belgilanmaydi, davr sarlavhada yozilgan.
          value: period,
          onChanged: ref.read(financePeriodProvider.notifier).set,
        ),
      ],
    );
  }
}

/// Bir qatorli teng tanlov tugmalari (davr). Telefonda 4 tagacha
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

/// Gorizontal suriladigan tanlov qatori (filiallar). Uzun nomlar
/// ("MINI BOSS filial 1") kichraytirilmaydi — to'liq, odatdagi o'lchamda;
/// sig'masa qator suriladi. Har tugma ≥48 px.
class _ScrollChips<T> extends StatelessWidget {
  const _ScrollChips({
    required this.choices,
    required this.value,
    required this.onChanged,
  });
  final List<Choice<T>> choices;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (final (i, c) in choices.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpace.sm),
            Semantics(
              button: true,
              selected: c.value == value,
              child: Material(
                color: c.value == value ? p.accent : p.fill,
                borderRadius: BorderRadius.circular(AppRadius.round),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(c.value),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: kMinTap,
                      minWidth: kMinTap,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.lg,
                        vertical: AppSpace.md,
                      ),
                      child: Center(
                        widthFactor: 1,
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
          ],
        ],
      ),
    );
  }
}

/// Bo'lim sarlavhasi (Pul, Ishlab chiqarish, Jarayon ...). [onTap] berilsa —
/// o'ngda › va butun qator bosiladi (≥48 px).
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.onTap});
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final title = Text(
      text,
      style: TextStyle(
        fontSize: AppFont.titleLarge,
        fontWeight: FontWeight.w800,
        color: p.text,
      ),
    );
    final tap = onTap;
    if (tap == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xs,
          0,
          AppSpace.xs,
          AppSpace.sm,
        ),
        child: title,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xs),
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinTap),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
            child: Row(
              children: [
                Expanded(child: title),
                Icon(
                  CupertinoIcons.chevron_forward,
                  size: AppIcon.md,
                  color: p.accent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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

/// Serverdan kelmagan qism: "Yuklanmadi: qarzlar" va "Qayta urinish".
/// Faqat shu qismga bog'liq son "—" bo'ladi, qolgan sonlar ko'rinadi.
class _MissingLine extends StatelessWidget {
  const _MissingLine({required this.parts, required this.onRetry});
  final Set<FinancePart> parts;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle_fill,
            size: AppIcon.sm,
            color: p.danger,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              financeMissingText(context, parts),
              style: TextStyle(fontSize: AppFont.caption, color: p.danger),
            ),
          ),
          TextButton.icon(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              minimumSize: const Size(kMinTap, kMinTap),
            ),
            icon: const Icon(CupertinoIcons.refresh, size: AppIcon.sm),
            label: Text(
              context.l10n.retry,
              style: const TextStyle(
                fontSize: AppFont.caption,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
