import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sync/offline_writer.dart';
import '../../../core/data/branch_repository.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../../catalog/presentation/edit_sheets.dart';
import '../../catalog/presentation/models_screen.dart';
import '../../moliya/data/cost_repository.dart';
import '../data/sale_repository.dart';
import '../domain/sale_models.dart';
import '../../../core/theme/tokens.dart';

class SaleScreen extends ConsumerStatefulWidget {
  const SaleScreen({super.key});

  @override
  ConsumerState<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends ConsumerState<SaleScreen> {
  int? _model;
  int? _type;
  int? _color;
  int? _size;
  int? _customer;
  int? _branch;

  /// Sotuvchi avtomatik tanlangan zakazni olib tashlagan.
  bool _noOrder = false;
  bool _busy = false;
  final _qtyCtl = TextEditingController();
  final _price = TextEditingController();

  @override
  void dispose() {
    _qtyCtl.dispose();
    _price.dispose();
    super.dispose();
  }

  int get _qty => int.tryParse(_qtyCtl.text) ?? 0;

  /// Shu mijozning shu modeldan faol zakazi (muddati yaqini) — sotuv unga
  /// avtomatik bog'lanadi.
  Order? _orderFor(String? customerName) {
    if (_noOrder || _model == null || customerName == null) return null;
    final name = customerName.trim().toLowerCase();
    return activeOrdersFor(
      ref.read(ordersProvider).value ?? const [],
      _model!,
    ).where((o) => o.customerName?.trim().toLowerCase() == name).firstOrNull;
  }

  String? get _customerName => ref
      .read(customersProvider(''))
      .value
      ?.where((c) => c.id == _customer)
      .firstOrNull
      ?.name;

  Iterable<int> _distinct(Iterable<int?> v) => v.whereType<int>().toSet();

  /// Rangsiz / razmersiz qoldiq qatori uchun tanlov qiymati (id lar musbat).
  static const _none = -1;

  /// Qism tanlovida "Kofta + Ishton": hamma qismdan bir xil son sotiladi.
  static const _set = -2;

  /// Tanlangan qism qatorlarimi ([_set] — modelning hamma qismi).
  bool _ofType(StockRow r) => _type == _set || r.typeId == _type;

  /// Modelning qoldiqdagi qismlari.
  List<int> _parts(List<StockRow> rows) =>
      _distinct(rows.where((r) => r.modelId == _model).map((r) => r.typeId))
          .toList()
        ..sort();

  /// Rang/razmer tanlovlari: rangli qatorlar bilan birga rangsiz qator ham
  /// bo'lsa, "Rangsiz" ([_none]) ham tanlanadigan bo'ladi.
  Iterable<int> _options(Iterable<int?> v) => {for (final id in v) id ?? _none};

  /// Tanlangan qiymat qatorga mos keladimi (null tanlov = rangsiz qator).
  static bool _same(int? rowId, int? picked) =>
      (rowId ?? _none) == (picked ?? _none);

  /// Katalogda yo'q id (o'chirilgan rang va h.k.) — nom o'rniga #id.
  String _named(String name, int id) =>
      name.isEmpty ? '#$id' : context.tr(name);

  List<Choice<int>> _choices(Iterable<int> ids, String Function(int) name) => [
    for (final id in ids) Choice(id, _named(name(id), id)),
  ];

  StockRow? _row(List<StockRow> rows) {
    if (_type == _set) return _setRow(rows);
    final matches = rows
        .where((r) => r.modelId == _model && r.typeId == _type)
        .toList();
    if (matches.isEmpty) return null;
    final needsColor = matches.any((r) => r.colorId != null);
    // Razmer tanlangan rangdagi qatorlar bo'yicha: rangsiz qatorda razmer
    // bo'lmasa, boshqa rangdagi razmerlar uni talab qilmaydi.
    final needsSize = matches
        .where((r) => _color == null || _same(r.colorId, _color))
        .any((r) => r.sizeId != null);
    if ((needsColor && _color == null) || (needsSize && _size == null)) {
      return null;
    }
    for (final r in matches) {
      if (_same(r.colorId, _color) && _same(r.sizeId, _size)) return r;
    }
    return null;
  }

  /// Komplekt qatori: har qismning tanlangan rang/razmerdagi qoldig'i, eng
  /// kami — nechta komplekt sotsa bo'ladi.
  StockRow? _setRow(List<StockRow> rows) {
    final all = rows.where((r) => r.modelId == _model).toList();
    if (all.isEmpty) return null;
    if ((all.any((r) => r.colorId != null) && _color == null) ||
        (all.any((r) => r.sizeId != null) && _size == null)) {
      return null;
    }
    var n = -1;
    for (final t in _parts(rows)) {
      final q = all
          .where(
            (r) =>
                r.typeId == t &&
                _same(r.colorId, _color) &&
                _same(r.sizeId, _size),
          )
          .fold(0, (a, r) => a + r.quantity);
      n = n < 0 ? q : (q < n ? q : n);
    }
    return StockRow(
      modelId: _model!,
      typeId: _set,
      colorId: _color == _none ? null : _color,
      sizeId: _size == _none ? null : _size,
      quantity: n < 0 ? 0 : n,
    );
  }

  /// Tanlov bitta bo'lsa o'zi tanlanadi: model → qism → rang → razmer.
  void _autoPick(List<StockRow> rows) {
    final m = rows.where((r) => r.modelId == _model);
    if (_model == null) return;
    final types = _distinct(m.map((r) => r.typeId));
    if (_type == null && types.length == 1) _type = types.first;
    // Bir nechta qism: odatda hammasi birga sotiladi (tez sotish).
    if (_type == null && types.length > 1) _type = _set;
    if (_type == null) return;
    final t = m.where(_ofType);
    // Faqat bitta variant bo'lsa tanlanadi; rangsiz/rangli aralash bo'lsa —
    // foydalanuvchi o'zi tanlaydi. Yagona variant "rangsiz" bo'lsa null qoladi.
    final colors = _options(t.map((r) => r.colorId));
    if (_color == null && colors.length == 1 && colors.first != _none) {
      _color = colors.first;
    }
    final sizes = _options(
      t
          .where((r) => _color == null || _same(r.colorId, _color))
          .map((r) => r.sizeId),
    );
    if (_size == null && sizes.length == 1 && sizes.first != _none) {
      _size = sizes.first;
    }
  }

  /// 1 dona (komplekt bo'lsa — hamma qism) tannarxi; noma'lum bo'lsa null.
  Decimal? _unitCost(StockRow row, List<StockRow> rows) {
    final c = ref.watch(modelCostsProvider).value?[row.modelId];
    if (c == null) return null;
    final types = row.typeId == _set ? _parts(rows) : [row.typeId];
    var sum = Decimal.zero;
    for (final t in types) {
      final u = c.partCost(t);
      if (u == null) return null;
      sum += u;
    }
    return sum;
  }

  Decimal? get _priceValue =>
      Decimal.tryParse(_price.text.replaceAll(' ', '').replaceAll(',', '.'));

  void _clearForm() {
    setState(() {
      _model = _type = _color = _size = null;
      _customer = null;
      _noOrder = false;
    });
    _qtyCtl.clear();
    _price.clear();
  }

  Future<void> _save(StockRow row, int? branchId) async {
    final auth = ref.read(authProvider);
    final canChooseBranch =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
    if (branchId == null || branchId <= 0) {
      context.toast(
        canChooseBranch
            ? context.l10n.branchRequired
            : context.l10n.branchNotAssigned,
      );
      return;
    }
    setState(() => _busy = true);
    try {
      // Komplekt: hamma qism bitta so'rovda (server qoldig'i qism bo'yicha
      // yuritiladi, narxni qismlarga tannarx ulushi bo'yicha bo'ladi).
      final types = row.typeId == _set
          ? _parts(ref.read(stockProvider).value ?? const [])
          : [row.typeId];
      final draft = SaleDraft(
        modelId: row.modelId,
        typeId: types.first,
        colorId: row.colorId,
        sizeId: row.sizeId,
        quantity: _qty,
        customerId: _customer,
        orderId: _orderFor(_customerName)?.id,
        price: _priceValue,
      );
      final repo = ref.read(saleRepositoryProvider);
      if (types.length > 1) {
        await repo.addKitSale(draft, types, branchId: branchId);
      } else {
        await repo.addSale(draft, branchId: branchId);
      }
      if (!mounted) return;
      context.toast(context.l10n.saved);
      _clearForm();
    } on QueuedWrite catch (e) {
      // Telefonda saqlandi, internet kelganda yuboriladi — forma tozalanadi,
      // aks holda qayta bosilib, ikki marta yozilib qoladi.
      if (!mounted) return;
      context.toastError(e);
      _clearForm();
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addCustomer() async {
    final l = context.l10n;
    final input = await askText(
      context,
      title: l.newCustomer,
      label: l.customerName,
    );
    final name = input?.trim();
    if (name == null || name.length < 2) return;
    try {
      final created = await ref.read(saleRepositoryProvider).addCustomer(name);
      if (mounted) setState(() => _customer = created.id);
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final isBos = state is AuthLoggedIn && state.user.role == Role.bos;
    final canEdit =
        state is AuthLoggedIn &&
        (state.user.role == Role.bos || state.user.role == Role.admin);
    final canChooseBranch = canEdit;
    final branchesState = canChooseBranch ? ref.watch(branchesProvider) : null;
    final selectedBranchId = canChooseBranch
        ? _branch
        : state is AuthLoggedIn
        ? state.user.branch
        : null;
    final branchIsReady = selectedBranchId != null && selectedBranchId > 0;
    final stock = ref.watch(stockProvider);
    final catalog = ref.watch(catalogProvider);
    final rowsNow = stock.value;
    final row = rowsNow == null ? null : _row(rowsNow);
    // Bos: 1 dona (komplekt) tannarxi — narx undan past bo'lsa saqlanmaydi.
    final unitCost = isBos && row != null && rowsNow != null
        ? _unitCost(row, rowsNow)
        : null;
    final belowCost =
        unitCost != null &&
        _priceValue != null &&
        _priceValue! > Decimal.zero &&
        _priceValue! < unitCost;
    final saveBtn = AppButton(
      label: l.save,
      icon: CupertinoIcons.checkmark,
      busy: _busy,
      onPressed:
          row != null &&
              _qty > 0 &&
              row.quantity >= _qty &&
              _customer != null &&
              branchIsReady &&
              !belowCost
          ? () => _save(row, selectedBranchId)
          : null,
    );

    final matches = (rowsNow ?? const <StockRow>[]).where(
      (r) => r.modelId == _model && _ofType(r),
    );
    final needs = [
      if (_model == null) l.model,
      if (_type == null) l.itemType,
      if (_color == null && matches.any((r) => r.colorId != null)) l.color,
      if (_size == null &&
          matches
              .where((r) => _color == null || _same(r.colorId, _color))
              .any((r) => r.sizeId != null))
        l.size,
      if (_qty <= 0) l.quantityQuestion,
      if (_customer == null) l.pickCustomerFirst,
      if (!branchIsReady) l.branchLabel,
    ];
    final missing = needs.isEmpty ? null : MissingHint(needs);

    final branchPicker = canChooseBranch
        ? SectionCard(
            title: l.branchLabel,
            child: branchesState!.when(
              data: (branches) => branches.isEmpty
                  ? Text(l.branchUnavailable)
                  : ChoiceGroup<int>(
                      choices: [
                        for (final branch in branches)
                          Choice(
                            branch.id,
                            branchName(context, branch.id, branches),
                          ),
                      ],
                      value: _branch,
                      onChanged: (value) => setState(() => _branch = value),
                    ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpace.md),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.branchUnavailable),
                  TextButton(
                    onPressed: () => ref.invalidate(branchesProvider),
                    child: Text(l.retry),
                  ),
                ],
              ),
            ),
          )
        : const SizedBox.shrink();

    final product = SectionCard(
      child: AsyncValueView(
        value: stock,
        onRetry: () => ref.invalidate(stockProvider),
        builder: (rows) => AsyncValueView(
          value: catalog,
          onRetry: () => ref.invalidate(catalogProvider),
          builder: (c) {
            final typeRows = rows.where((r) => r.modelId == _model);
            final colorRows = typeRows.where(_ofType);
            final sizeRows = colorRows.where(
              (r) => _color == null || _same(r.colorId, _color),
            );
            final left = row == null ? 0 : row.quantity - _qty;
            final enough = row != null && left >= 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label(l.model),
                ChoiceGroup<int>(
                  choices: _choices(
                    _distinct(rows.map((r) => r.modelId)),
                    c.model,
                  ),
                  value: _model,
                  onChanged: (v) => setState(() {
                    _model = v;
                    _type = _color = _size = null;
                    _autoPick(rows);
                  }),
                  onLongPress: canEdit
                      ? (id) {
                          final m = c.models
                              .where((m) => m.id == id)
                              .firstOrNull;
                          if (m != null) openModelForm(context, ref, model: m);
                        }
                      : null,
                ),
                if (_model != null) ...[
                  _label(l.itemType),
                  ChoiceGroup<int>(
                    choices: [
                      // Bir nechta qism bo'lsa: hammasi birga (Kofta + Ishton).
                      if (_parts(rows) case final ps when ps.length > 1)
                        Choice(
                          _set,
                          ps.map((t) => _named(c.type(t), t)).join(' + '),
                        ),
                      ..._choices(
                        _distinct(typeRows.map((r) => r.typeId)),
                        c.type,
                      ),
                    ],
                    value: _type,
                    onChanged: (v) => setState(() {
                      _type = v;
                      _color = _size = null;
                      _autoPick(rows);
                    }),
                  ),
                ],
                if (_type != null &&
                    _distinct(colorRows.map((r) => r.colorId)).isNotEmpty) ...[
                  _label(l.color),
                  ChoiceGroup<int>(
                    choices: [
                      for (final id in _options(
                        colorRows.map((r) => r.colorId),
                      ))
                        id == _none
                            ? Choice(_none, l.noColorChoice)
                            : Choice(
                                id,
                                _named(c.color(id), id),
                                dot: c.colorValue(id),
                              ),
                    ],
                    value: _color,
                    onChanged: (v) => setState(() {
                      _color = v;
                      _size = null;
                      _autoPick(rows);
                    }),
                    onLongPress: canEdit
                        ? (id) {
                            final item = c.colors
                                .where((e) => e.id == id)
                                .firstOrNull;
                            if (item != null) editColor(context, item);
                          }
                        : null,
                  ),
                ],
                if (_type != null &&
                    _distinct(sizeRows.map((r) => r.sizeId)).isNotEmpty) ...[
                  _label(l.size),
                  ChoiceGroup<int>(
                    choices: [
                      for (final id in _options(sizeRows.map((r) => r.sizeId)))
                        id == _none
                            ? Choice(_none, l.noSizeChoice)
                            : Choice(id, _named(c.size(id), id)),
                    ],
                    value: _size,
                    onChanged: (v) => setState(() => _size = v),
                  ),
                ],
                if (rows.isEmpty) const EmptyState(),
                _label(l.quantityQuestion),
                TextField(
                  controller: _qtyCtl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(5),
                  ],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: AppFont.display,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: TextStyle(
                      fontSize: AppFont.display,
                      fontWeight: FontWeight.w700,
                      color: context.appPalette.muted,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (row != null && _qty > 0) ...[
                  const SizedBox(height: AppSpace.lg),
                  Center(
                    child: Pill(
                      enough ? l.stockLeft(left, row.quantity) : l.notEnough,
                      color: enough
                          ? context.appPalette.success
                          : context.appPalette.danger,
                      icon: enough
                          ? CupertinoIcons.cube_box
                          : CupertinoIcons.exclamationmark_circle,
                    ),
                  ),
                  if (!enough && row.quantity > 0)
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _qtyCtl.text = '${row.quantity}'),
                        child: Text(l.takeAll(row.quantity)),
                      ),
                    ),
                ],
                if (isBos) ...[
                  const SizedBox(height: AppSpace.lg),
                  TextField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9., ]')),
                    ],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l.unitPrice,
                      suffixText: l.som,
                    ),
                  ),
                  if (unitCost != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.sm),
                      child: Text(
                        belowCost
                            ? l.belowCostWarn(fmtNum(unitCost.round()))
                            : _priceValue == null
                            ? l.costPriceIs(fmtNum(unitCost.round()))
                            : l.costAndProfit(
                                fmtNum(unitCost.round()),
                                fmtNum(
                                  ((_priceValue! - unitCost) *
                                          Decimal.fromInt(_qty))
                                      .round(),
                                ),
                              ),
                        style: TextStyle(
                          color: belowCost
                              ? context.appPalette.danger
                              : context.appPalette.muted,
                          fontWeight: belowCost
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: AppFont.label,
                        ),
                      ),
                    ),
                  if (_priceValue != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.sm),
                      child: Text(
                        l.totalSum(
                          fmtNum(_priceValue! * Decimal.fromInt(_qty)),
                        ),
                        style: TextStyle(
                          color: context.appPalette.text,
                          fontWeight: FontWeight.w700,
                          fontSize: AppFont.bodyLarge,
                        ),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );

    final customers = SectionCard(
      title: l.customerQuestion,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AsyncValueView(
            value: ref.watch(customersProvider('')),
            onRetry: () => ref.invalidate(customersProvider('')),
            builder: (list) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ChoiceGroup<int>(
                  choices: [
                    for (final c in list) Choice(c.id, context.tr(c.name)),
                  ],
                  value: _customer,
                  onChanged: (v) => setState(() {
                    _customer = v;
                    _noOrder = false;
                  }),
                  onLongPress: canEdit
                      ? (id) => editCustomer(
                          context,
                          list.firstWhere((c) => c.id == id),
                        )
                      : null,
                ),
                if (_orderFor(
                      list.where((c) => c.id == _customer).firstOrNull?.name,
                    )
                    case final o?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.sm),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l.orderLabel} №${o.id}'
                            '${o.deadline == null ? '' : ' · ${shortDate(o.deadline!)}'}',
                            style: const TextStyle(
                              fontSize: AppFont.body,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _noOrder = true),
                          icon: const Icon(CupertinoIcons.xmark_circle),
                        ),
                      ],
                    ),
                  ),
                if (canEdit && list.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.sm),
                    child: Text(
                      l.holdToEdit,
                      style: TextStyle(
                        fontSize: AppFont.caption,
                        color: context.appPalette.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          OutlinedButton.icon(
            onPressed: _addCustomer,
            icon: const Icon(CupertinoIcons.person_add),
            label: Text(l.newCustomer),
          ),
        ],
      ),
    );

    return AppShell(
      title: l.saleHandoff,
      activePath: Routes.sale,
      child: isWide(context)
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                children: [
                  if (canChooseBranch) ...[
                    branchPicker,
                    const SizedBox(height: AppSpace.lg),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: product),
                      const SizedBox(width: AppSpace.lg),
                      Expanded(flex: 2, child: customers),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(width: 320, child: saveBtn),
                  ),
                  ?missing,
                ],
              ),
            )
          : PageList(
              children: [
                if (canChooseBranch) branchPicker,
                customers,
                product,
                saveBtn,
                ?missing,
              ],
            ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.lg, bottom: AppSpace.md),
    child: Text(
      t,
      style: const TextStyle(
        fontSize: AppFont.bodyLarge,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
