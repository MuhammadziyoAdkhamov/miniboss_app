import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/fabric_repository.dart';
import '../domain/fabric_models.dart';

String _unit(BuildContext c, String unit) =>
    unit == 'kg' ? c.l10n.kg : c.l10n.meter;

class FabricScreen extends ConsumerWidget {
  const FabricScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final wide = isWide(context);
    final tabs = [
      (FabricAction.receive, l.fabricReceived),
      (FabricAction.toCutting, l.toCutting),
      (FabricAction.defect, l.defectWrite),
    ];
    return DefaultTabController(
      length: wide ? 3 : 4,
      child: AppShell(
        title: l.warehouse,
        activePath: Routes.fabric,
        child: Column(
          children: [
            TabBar(
              isScrollable: true,
              tabs: [
                for (final t in tabs) Tab(text: t.$2),
                if (!wide) Tab(text: l.stockTab),
              ],
            ),
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: TabBarView(
                            children: [
                              for (final t in tabs) _FabricForm(action: t.$1),
                            ],
                          ),
                        ),
                        const Expanded(
                          flex: 2,
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(16),
                            child: _StockCard(),
                          ),
                        ),
                      ],
                    )
                  : TabBarView(
                      children: [
                        for (final t in tabs) _FabricForm(action: t.$1),
                        const SingleChildScrollView(
                          padding: EdgeInsets.all(16),
                          child: _StockCard(),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockCard extends ConsumerWidget {
  const _StockCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionCard(
    title: context.l10n.fabricStock,
    child: AsyncValueView(
      value: ref.watch(fabricsProvider),
      onRetry: () => ref.invalidate(fabricsProvider),
      builder: (list) => Column(
        children: [
          for (final f in list)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr(f.name),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  Text(
                    '${fmtNum(f.stock)} ${_unit(context, f.unit)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: context.appPalette.text,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final name = await askText(
                context,
                title: context.l10n.addFabric,
              );
              if (name == null || name.trim().length < 2 || !context.mounted) {
                return;
              }
              try {
                await ref.read(fabricRepositoryProvider).addFabric(name);
              } catch (e) {
                if (context.mounted) context.toastError(e);
              }
            },
            icon: const Icon(CupertinoIcons.plus),
            label: Text(context.l10n.addFabric),
          ),
        ],
      ),
    ),
  );
}

class _FabricForm extends ConsumerStatefulWidget {
  const _FabricForm({required this.action});
  final FabricAction action;

  @override
  ConsumerState<_FabricForm> createState() => _FabricFormState();
}

class _FabricFormState extends ConsumerState<_FabricForm>
    with AutomaticKeepAliveClientMixin {
  int? _fabric;
  bool _busy = false;
  final _qty = TextEditingController();
  final _price = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  Decimal? _num(TextEditingController c) =>
      Decimal.tryParse(c.text.replaceAll(' ', '').replaceAll(',', '.'));

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final withPrice =
          widget.action == FabricAction.receive &&
          _price.text.trim().isNotEmpty;
      await ref
          .read(fabricRepositoryProvider)
          .submit(
            widget.action,
            _fabric!,
            _num(_qty)!,
            price: withPrice ? _num(_price) : null,
          );
      if (!mounted) return;
      context.toast(context.l10n.saved);
      _qty.clear();
      _price.clear();
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final isBos = state is AuthLoggedIn && state.user.role == Role.bos;
    final showPrice = widget.action == FabricAction.receive && isBos;
    final fabrics = ref.watch(fabricsProvider);
    final fabric = fabrics.value?.where((f) => f.id == _fabric).firstOrNull;
    final qty = _num(_qty);
    final price = _num(_price);
    final unit = fabric == null ? '' : _unit(context, fabric.unit);
    final outgoing = widget.action != FabricAction.receive;
    final overStock =
        outgoing && fabric != null && qty != null && qty > fabric.stock;
    final ready =
        fabric != null && qty != null && qty > Decimal.zero && !overStock;

    final decimalFormatter = FilteringTextInputFormatter.allow(
      RegExp(r'[0-9., ]'),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.fabricStep1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              AsyncValueView(
                value: fabrics,
                onRetry: () => ref.invalidate(fabricsProvider),
                builder: (list) => ChoiceGroup<int>(
                  choices: [
                    for (final f in list)
                      Choice(
                        f.id,
                        '${context.tr(f.name)} · ${fmtNum(f.stock)} ${_unit(context, f.unit)}',
                      ),
                  ],
                  value: _fabric,
                  onChanged: (v) => setState(() => _fabric = v),
                ),
              ),
              if (fabric != null) ...[
                const SizedBox(height: 20),
                Text(
                  l.fabricStep2(unit),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _qty,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [decimalFormatter],
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(
                    fontSize: 28,
                    color: context.appPalette.text,
                  ),
                  decoration: InputDecoration(
                    labelText: l.fabricQty,
                    suffixText: unit,
                    errorText: overStock ? l.notEnough : null,
                  ),
                ),
              ],
              if (fabric != null && showPrice) ...[
                const SizedBox(height: 20),
                Text(
                  l.fabricStep3(unit),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [decimalFormatter],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l.unitPrice,
                    suffixText: l.som,
                  ),
                ),
                if (qty != null && price != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      l.fabricCalc(
                        fmtNum(price),
                        fmtNum(qty),
                        fmtNum(qty * price),
                        unit,
                      ),
                      style: TextStyle(
                        color: context.appPalette.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        GoldButton(
          label: l.save,
          icon: CupertinoIcons.checkmark,
          busy: _busy,
          onPressed: ready ? _save : null,
        ),
      ],
    );
  }
}
