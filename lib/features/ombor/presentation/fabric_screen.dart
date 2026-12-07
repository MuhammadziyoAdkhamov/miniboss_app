import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/data/catalog_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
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
                            child: Column(
                              children: [_TotalCard(), _StockCard()],
                            ),
                          ),
                        ),
                      ],
                    )
                  : TabBarView(
                      children: [
                        for (final t in tabs) _FabricForm(action: t.$1),
                        const SingleChildScrollView(
                          padding: EdgeInsets.all(16),
                          child: Column(children: [_TotalCard(), _StockCard()]),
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

/// "Mato umumiy hisob": kg qoldiq rang bo'yicha (rang_id bo'lmasa — mato
/// nomi bo'yicha) va jami kg.
class _TotalCard extends ConsumerWidget {
  const _TotalCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider).value;
    final list = ref.watch(fabricsProvider).value;
    if (list == null) return const SizedBox.shrink();
    final groups = <String, Decimal>{};
    var total = Decimal.zero;
    for (final f in list.where((f) => f.unit == 'kg')) {
      final key = f.colorId != null && catalog != null
          ? catalog.color(f.colorId)
          : context.tr(f.name);
      groups[key] = (groups[key] ?? Decimal.zero) + f.stock;
      total += f.stock;
    }
    final kg = context.l10n.kg;
    return SectionCard(
      title: 'Mato umumiy hisob',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final e in groups.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                '${e.key}: ${fmtNum(e.value)} $kg',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Jami: ${fmtNum(total)} $kg',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: context.appPalette.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _StockCard extends ConsumerWidget {
  const _StockCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Inventarizatsiya (/ombor/tuzatish) — faqat bos.
    final auth = ref.watch(authProvider);
    final canCorrect = auth is AuthLoggedIn && auth.user.role == Role.bos;
    return SectionCard(
      title: context.l10n.fabricStock,
      child: AsyncValueView(
        value: ref.watch(fabricsProvider),
        onRetry: () => ref.invalidate(fabricsProvider),
        builder: (list) => Column(
          children: [
            for (final f in list)
              InkWell(
                onTap: canCorrect ? () => _correct(context, ref, f) : null,
                child: Padding(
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
              ),
            if (canCorrect) ...[
              const SizedBox(height: 4),
              Text(
                context.l10n.tapToCorrect,
                style: TextStyle(fontSize: 14, color: context.appPalette.muted),
              ),
            ],
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final name = await askText(
                  context,
                  title: context.l10n.addFabric,
                );
                if (name == null ||
                    name.trim().length < 2 ||
                    !context.mounted) {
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
}

/// Qoldiqni haqiqiy sanoq bo'yicha tuzatadi: haqiqiy miqdor va sabab so'raladi.
Future<void> _correct(BuildContext context, WidgetRef ref, Fabric f) async {
  final l = context.l10n;
  final raw = await askText(
    context,
    title: '${context.tr(f.name)}: ${l.actualStock}',
    label: _unit(context, f.unit),
  );
  if (raw == null || !context.mounted) return;
  final actual = parseMoney(raw);
  if (actual == null || actual < Decimal.zero) {
    context.toast(l.invalidAmount);
    return;
  }
  final reason = await askText(context, title: l.correctReason, label: l.note);
  if (reason == null || !context.mounted) return;
  // Server: MatoTuzatish.izoh kamida 3 belgi.
  if (reason.trim().length < 3) {
    context.toast(l.reasonMin3);
    return;
  }
  try {
    await ref.read(fabricRepositoryProvider).correct(f.id, actual, reason);
    if (context.mounted) context.toast(l.saved);
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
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
  int? _order;
  bool _busy = false;
  final _note = TextEditingController();
  final _qty = TextEditingController();
  final _price = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    _price.dispose();
    super.dispose();
  }

  Decimal? _num(TextEditingController c) => parseMoney(c.text);

  void _clear() => setState(() {
    _qty.clear();
    _price.clear();
    _note.clear();
    _order = null;
  });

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
            orderId: widget.action == FabricAction.toCutting ? _order : null,
            note: _note.text,
          );
      if (!mounted) return;
      context.toast(context.l10n.saved);
      _clear();
    } on QueuedWrite catch (e) {
      // Navbatga tushdi — saqlangan hisoblanadi, qayta bosib yuborilmasin.
      if (!mounted) return;
      context.toastError(e);
      _clear();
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
    // Narxni bozordan olib kelgan omborchi ham, bos ham yozadi.
    final canPrice =
        state is AuthLoggedIn &&
        (state.user.role.writesWork || state.user.role == Role.omborchi);
    final showPrice = widget.action == FabricAction.receive && canPrice;
    final fabrics = ref.watch(fabricsProvider);
    final fabric = fabrics.value?.where((f) => f.id == _fabric).firstOrNull;
    final qty = _num(_qty);
    final price = _num(_price);
    final unit = fabric == null ? '' : _unit(context, fabric.unit);
    final outgoing = widget.action != FabricAction.receive;
    final overStock =
        outgoing && fabric != null && qty != null && qty > fabric.stock;
    final remains = outgoing && fabric != null && qty != null && !overStock
        ? fabric.stock - qty
        : null;
    final orders = [
      for (final o in ref.watch(ordersProvider).value ?? const <Order>[])
        if (o.status == OrderStatus.yangi || o.status == OrderStatus.jarayonda)
          o,
    ];
    final catalog = ref.watch(catalogProvider).value;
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
              if (remains != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    l.remainsAfter('${fmtNum(remains)} $unit'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: remains == Decimal.zero
                          ? AppColors.orange
                          : context.appPalette.muted,
                    ),
                  ),
                ),
              if (fabric != null &&
                  widget.action == FabricAction.toCutting &&
                  orders.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  l.orderLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final o in orders)
                      ChoiceChip(
                        label: Text(
                          '№${o.id} · ${context.tr(catalog?.model(o.modelId) ?? '')}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        selected: _order == o.id,
                        onSelected: (v) =>
                            setState(() => _order = v ? o.id : null),
                      ),
                  ],
                ),
              ],
              if (fabric != null && outgoing) ...[
                const SizedBox(height: 20),
                TextField(
                  controller: _note,
                  maxLength: 255,
                  decoration: InputDecoration(
                    labelText: l.note,
                    counterText: '',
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
