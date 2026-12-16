import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/save_button.dart';
import '../../../routing/app_shell.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';

final cashProvider = FutureProvider.autoDispose<Cash>(
  (ref) => ref.watch(productionRepositoryProvider).cash(),
);

final exchangesProvider = FutureProvider.autoDispose<List<Exchange>>(
  (ref) => ref.watch(productionRepositoryProvider).exchanges(),
);

String _uzs(double v) => formatSum(v.round());

String _usd(double v) => formatUsd(v.toStringAsFixed(2));

/// Kassa: dollar va so'm alohida, ayirboshlashlar.
class CashScreen extends ConsumerWidget {
  const CashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(cashProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.cash));
    Future<void> refresh() async {
      ref.invalidate(cashProvider);
      ref.invalidate(exchangesProvider);
      await ref.read(cashProvider.future);
    }

    return SectionScaffold(
      section: AppSection.cash,
      title: 'Kassa',
      showFilialPicker: false,
      fab: readOnly
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(CupertinoIcons.arrow_2_squarepath),
              label: const Text('Ayirboshlash'),
              onPressed: () async {
                if (await _showExchangeSheet(context)) await refresh();
              },
            ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: AsyncBody<Cash>(
          value: value,
          onRetry: refresh,
          data: (c) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Balance(
                      label: 'Dollar',
                      value: _usd(c.balanceUsd),
                      color: const Color(0xFF34C759),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Balance(
                      label: "So'm",
                      value: _uzs(c.balanceUzs),
                      color: const Color(0xFF007AFF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SideCard(title: 'Dollar', side: c.usd, fmt: _usd),
              _SideCard(title: "So'm", side: c.uzs, fmt: _uzs),
              const _Exchanges(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label qoldig\'i',
          style: const TextStyle(color: Colors.white, fontSize: 17),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SideCard extends StatelessWidget {
  const _SideCard({required this.title, required this.side, required this.fmt});

  final String title;
  final CashSide side;
  final String Function(double) fmt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final green = const Color(0xFF34C759);
    final red = theme.colorScheme.error;
    final rows = [
      ('Sotuvdan tushum', side.salesIn, green),
      ('Ayirboshlashdan kirdi', side.exchangeIn, green),
      ('Xomashyo', -side.rawOut, red),
      ('Xarajatlar', -side.expenseOut, red),
      ('Ish haqi', -side.wagesOut, red),
      ('Ayirboshlashga chiqdi', -side.exchangeOut, red),
    ].where((r) => r.$2 != 0).toList();
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            ListTile(
              title: Text(title, style: theme.textTheme.titleLarge),
              trailing: Text(
                fmt(side.net),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: side.net < 0 ? red : null,
                ),
              ),
            ),
            if (rows.isEmpty) const ListTile(title: Text('Harakat yo\'q')),
            for (final r in rows)
              ListTile(
                minTileHeight: 48,
                title: Text(r.$1, style: theme.textTheme.bodyLarge),
                trailing: Text(
                  '${r.$2 > 0 ? '+' : '−'}${fmt(r.$2.abs())}',
                  style: theme.textTheme.titleMedium?.copyWith(color: r.$3),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Exchanges extends ConsumerWidget {
  const _Exchanges();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(exchangesProvider).value ?? const [];
    final readOnly = ref.watch(readOnlyProvider(AppSection.cash));
    if (list.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        Text('Ayirboshlashlar', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (final x in list)
                ListTile(
                  minTileHeight: 60,
                  leading: Icon(
                    x.toUzs
                        ? CupertinoIcons.arrow_right_circle_fill
                        : CupertinoIcons.arrow_left_circle_fill,
                    size: 30,
                  ),
                  title: Text(
                    '${_usd(x.usd)} → ${formatSum(x.uzs)}',
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    '${x.toUzs ? "Dollardan so'mga" : "So'mdan dollarga"}'
                    ' · kurs ${x.rate.toStringAsFixed(2)} · '
                    '${formatDate(parseApiDate(x.date) ?? today())}',
                  ),
                  onLongPress: readOnly
                      ? null
                      : () async {
                          if (!await confirmDelete(
                            context,
                            '${_usd(x.usd)} ayirboshlash',
                          )) {
                            return;
                          }
                          try {
                            await ref
                                .read(productionRepositoryProvider)
                                .deleteExchange(x.id);
                            ref.invalidate(cashProvider);
                            ref.invalidate(exchangesProvider);
                          } catch (e) {
                            if (context.mounted) showFailure(context, e);
                          }
                        },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<bool> _showExchangeSheet(BuildContext context) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: const _ExchangeSheet(),
    ),
  );
  return ok ?? false;
}

class _ExchangeSheet extends ConsumerStatefulWidget {
  const _ExchangeSheet();

  @override
  ConsumerState<_ExchangeSheet> createState() => _ExchangeSheetState();
}

class _ExchangeSheetState extends ConsumerState<_ExchangeSheet>
    with SaveFormMixin {
  bool _toUzs = true;
  final _usd = TextEditingController();
  final _rate = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = today();

  @override
  void dispose() {
    _usd.dispose();
    _rate.dispose();
    _note.dispose();
    super.dispose();
  }

  double? _num(String s) =>
      double.tryParse(s.replaceAll(' ', '').replaceAll(',', '.'));

  Future<void> _save() async {
    final ok = await runSave(
      (key) => ref
          .read(productionRepositoryProvider)
          .addExchange(
            toUzs: _toUzs,
            usd: '${_num(_usd.text)}',
            rate: '${_num(_rate.text)}',
            date: _date,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            key: key,
          ),
    );
    if (!ok || !mounted) return;
    showSnack(context, 'Saqlandi');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final usd = _num(_usd.text) ?? 0;
    final rate = _num(_rate.text) ?? 0;
    String? need(String? v) => (_num(v ?? '') ?? 0) <= 0 ? 'Kiriting' : null;
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              children: [
                const Text(
                  'Valyuta ayirboshlash',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: CupertinoSlidingSegmentedControl<bool>(
                    groupValue: _toUzs,
                    children: const {
                      true: Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "\$ → so'm",
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                      false: Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "so'm → \$",
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                    },
                    onValueChanged: (v) => setState(() => _toUzs = v ?? true),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _usd,
                  label: 'Dollar miqdori',
                  required: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: need,
                  serverError: err('usd_amount'),
                ),
                AppTextField(
                  controller: _rate,
                  label: 'Kurs (1 \$ = so\'m)',
                  required: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: need,
                  serverError: err('rate'),
                ),
                if (usd > 0 && rate > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '= ${formatSum((usd * rate).round())}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                DateField(
                  label: 'Sana',
                  value: _date,
                  onChanged: (d) => setState(() => _date = d),
                ),
                AppTextField(controller: _note, label: 'Izoh'),
              ],
            ),
          ),
          SaveButton(onPressed: _save, saving: saving),
        ],
      ),
    );
  }
}
