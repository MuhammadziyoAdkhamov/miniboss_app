import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';

import '../../../core/models/catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../catalog/presentation/edit_sheets.dart';
import '../../catalog/presentation/model_photo.dart';
import '../../catalog/presentation/models_screen.dart';
import '../../../core/utils/date_text.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../data/work_repository.dart';
import '../domain/work_models.dart';

/// Model kartasi: tarkiblar "+" bilan, pastida son va ish haqi hisobi.
class ModelWorkCard extends StatelessWidget {
  const ModelWorkCard({
    super.key,
    required this.work,
    required this.catalog,
    this.showMoney = false,
    this.onAdd,
    this.onTapItem,
    this.onEditModel,
    this.pendingIds = const {},
  });

  final ModelWork work;
  final Catalog catalog;
  final bool showMoney;
  final VoidCallback? onAdd;
  final ValueChanged<ColorQty>? onTapItem;
  final VoidCallback? onEditModel;

  /// Serverga hali yetmagan (navbatdagi) yozuvlar — "Yuborilmagan" belgisi bilan.
  final Set<int> pendingIds;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final money = showMoney && work.rate != null;
    final componentTotals = <String, int>{};
    for (final item in work.items) {
      final name = _partName(catalog, item);
      componentTotals.update(
        name.isEmpty ? l.workName : name,
        (total) => total + item.quantity,
        ifAbsent: () => item.quantity,
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appPalette.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onLongPress: onEditModel == null
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    onEditModel!();
                  },
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${l.model.toUpperCase()}: ${context.tr(catalog.model(work.modelId))}',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onEditModel != null)
                  IconButton(
                    tooltip: l.edit,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      onEditModel!();
                    },
                    icon: Icon(
                      CupertinoIcons.pencil,
                      size: 18,
                      color: context.appPalette.muted,
                    ),
                  ),
              ],
            ),
          ),
          if (money)
            Text(
              l.pieceRate(fmtNum(work.rate)),
              style: TextStyle(fontSize: 17, color: context.appPalette.muted),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < work.items.length; i++) ...[
                if (i > 0) const _Plus(),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 76,
                      child: Text(
                        context.tr(_partName(catalog, work.items[i])),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.appPalette.muted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    ColorQtyTile(
                      item: work.items[i],
                      catalog: catalog,
                      pending: pendingIds.contains(work.items[i].entryId),
                      onTap: onTapItem == null
                          ? null
                          : () => onTapItem!(work.items[i]),
                    ),
                  ],
                ),
              ],
              if (onAdd != null) ...[
                if (work.items.isNotEmpty) const SizedBox(width: 6),
                _AddTile(onTap: onAdd!),
              ],
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          for (final entry in componentTotals.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr(entry.key),
                      style: TextStyle(
                        fontSize: 16,
                        color: context.appPalette.muted,
                      ),
                    ),
                  ),
                  Text(
                    l.pcsShort(entry.value),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.appPalette.text,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            money
                ? l.workFormula(
                    fmtNum(work.rate),
                    work.quantity,
                    fmtNum(work.sum),
                  )
                : l.workTotal(work.quantity),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.appPalette.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Qism nomi: eski yozuvlarda izohga qo'lda yozilgan nom, aks holda katalogdagi
/// qism (bichuvning "20×25=500" qavat izohi nom emas).
String _partName(Catalog c, ColorQty item) {
  final note = item.componentName?.trim() ?? '';
  return note.isNotEmpty && LayerCalc.parse(note) == null
      ? note
      : c.type(item.typeId);
}

/// Yozuvning haqiqiy qismi (ishbay narx shunga qarab olinadi). Eski yozuvlarda
/// qism nomi izohga qo'lda yozilgan, turi esa noto'g'ri bo'lishi mumkin — shu
/// nomli qism ro'yxatda bo'lsa, o'sha olinadi.
int partTypeId(Catalog c, int typeId, String? note) {
  final name = note?.trim().toLowerCase() ?? '';
  if (name.isEmpty || LayerCalc.parse(name) != null) return typeId;
  return c.types
          .where((t) => t.name.trim().toLowerCase() == name)
          .firstOrNull
          ?.id ??
      typeId;
}

class _Plus extends StatelessWidget {
  const _Plus();

  @override
  Widget build(BuildContext context) => Text(
    '+',
    style: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: context.appPalette.muted,
    ),
  );
}

/// Rang katagi: tepada rang nomi, pastda katta son.
class ColorQtyTile extends StatelessWidget {
  const ColorQtyTile({
    super.key,
    required this.item,
    required this.catalog,
    this.onTap,
    this.pending = false,
  });
  final ColorQty item;
  final Catalog catalog;
  final VoidCallback? onTap;

  /// Internetsiz yozilgan, serverga hali yetmagan yozuv.
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final color =
        catalog.colorValue(item.colorId) ?? context.appPalette.surface2;
    final dark = color.computeLuminance() < 0.45;
    final name = item.colorId == null
        ? '—'
        : context.tr(catalog.color(item.colorId));
    return Material(
      color: context.appPalette.surface2,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 70,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                color: color,
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: dark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: FittedBox(
                  child: Text(
                    context.l10n.pcsShort(item.quantity),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (item.marker case final m?) _MarkerMark(m),
              if (pending) const _NotSentMark(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marker rasmi bor: kichik belgi, bosilsa rasm katta ochiladi.
class _MarkerMark extends ConsumerWidget {
  const _MarkerMark(this.marker);
  final String marker;

  @override
  Widget build(BuildContext context, WidgetRef ref) => InkWell(
    onTap: () => showMarkerFull(context, ref, marker),
    child: Container(
      width: double.infinity,
      color: context.appPalette.accent.withValues(alpha: 0.12),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Icon(
        CupertinoIcons.photo,
        size: 18,
        color: context.appPalette.accent,
      ),
    ),
  );
}

/// Kichik to'q sariq belgi: yozuv navbatda, serverga hali yuborilmagan.
class _NotSentMark extends StatelessWidget {
  const _NotSentMark();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: AppColors.orange.withValues(alpha: 0.15),
    padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(CupertinoIcons.clock, size: 13, color: AppColors.orange),
          const SizedBox(width: 3),
          Text(
            context.l10n.notSent,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.orange,
            ),
          ),
        ],
      ),
    ),
  );
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.addWork,
    child: Material(
      color: context.appPalette.accent.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
          child: Icon(
            CupertinoIcons.add,
            size: 30,
            color: context.appPalette.accent,
          ),
        ),
      ),
    ),
  );
}

/// Oynadan natija: qism (tur) id, rang, son va izoh ("" — izoh o'chadi,
/// bichuvda qavat hisobi "20×25=500"). [delete] bo'lsa qolganlari ahamiyatsiz.
typedef WorkItemResult = ({
  int typeId,
  int? colorId,
  int quantity,
  String note,
  bool delete,
  int? orderId,
  CutDetails? cut,

  /// Yangi bichuv yozuviga biriktiriladigan marker rasmi (saqlangach yuklanadi).
  String? markerPath,
});

/// "+" bosilganda qism, rang va sonni so'raydi. Bichuvda ([cutting]) qavat
/// hisobi ham: 1 qavatdagi dona × qavat soni = taxminiy son.
Future<WorkItemResult?> askWorkItem(
  BuildContext context, {
  required Catalog catalog,
  required int modelId,
  ColorQty? initial,
  bool cutting = false,
}) => showModalBottomSheet<WorkItemResult>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _ColorQtySheet(
    catalog: catalog,
    modelId: modelId,
    initial: initial,
    cutting: cutting,
  ),
);

class _ColorQtySheet extends ConsumerStatefulWidget {
  const _ColorQtySheet({
    required this.catalog,
    required this.modelId,
    required this.cutting,
    this.initial,
  });
  final Catalog catalog;
  final int modelId;
  final ColorQty? initial;
  final bool cutting;

  @override
  ConsumerState<_ColorQtySheet> createState() => _ColorQtySheetState();
}

class _ColorQtySheetState extends ConsumerState<_ColorQtySheet> {
  late int? _color = widget.initial?.colorId;
  late int? _type = widget.initial?.typeId == null
      ? (widget.catalog.types.length == 1
            ? widget.catalog.types.single.id
            : null)
      : partTypeId(
          widget.catalog,
          widget.initial!.typeId!,
          widget.initial!.componentName,
        );
  late final _oldLayers = LayerCalc.parse(widget.initial?.componentName);
  late final _qty = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.quantity}',
  );

  final _focus = FocusNode();

  /// Bichuv tafsiloti: qavat, bir qavatdagi dona, mato kg/metr/eni.
  final _layers = TextEditingController();
  final _perLayer = TextEditingController();
  final _kg = TextEditingController();
  final _meters = TextEditingController();
  final _width = TextEditingController();

  /// Marker: yangi yozuvda tanlangan fayl; tahrirda serverdagisi darhol almashadi.
  String? _markerPath;
  late String? _marker = widget.initial?.marker;
  bool _markerBusy = false;

  Future<void> _pickMarker() async {
    final path = await pickModelPhotoPath(context);
    if (path == null || !mounted) return;
    final id = widget.initial?.entryId;
    if (id == null) {
      setState(() => _markerPath = path);
      return;
    }
    setState(() => _markerBusy = true);
    try {
      await ref.read(workRepositoryProvider).setMarker(id, path);
      if (mounted) setState(() => _markerPath = path);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _markerBusy = false);
    }
  }

  Future<void> _removeMarker() async {
    final id = widget.initial?.entryId;
    if (id == null) {
      setState(() => _markerPath = null);
      return;
    }
    if (!await confirmDialog(
          context,
          context.l10n.deleteQuestion,
          confirmLabel: context.l10n.delete,
        ) ||
        !mounted) {
      return;
    }
    setState(() => _markerBusy = true);
    try {
      await ref.read(workRepositoryProvider).deleteMarker(id);
      if (mounted) {
        setState(() {
          _markerPath = null;
          _marker = null;
        });
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _markerBusy = false);
    }
  }

  /// Tanlangan zakaz (null — zakazsiz). Boshida eng yaqin muddatlisi.
  int? _order;
  bool _orderPicked = false;

  @override
  void dispose() {
    _qty.dispose();
    _focus.dispose();
    for (final c in [_layers, _perLayer, _kg, _meters, _width]) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _pos(TextEditingController c) =>
      switch (int.tryParse(c.text.trim())) {
        final v? when v > 0 => v,
        _ => null,
      };

  static Decimal? _posDec(TextEditingController c) => switch (Decimal.tryParse(
    c.text.replaceAll(' ', '').replaceAll(',', '.'),
  )) {
    final v? when v > Decimal.zero => v,
    _ => null,
  };

  CutDetails? get _cut {
    if (!widget.cutting || widget.initial != null) return null;
    final c = CutDetails(
      layers: _pos(_layers),
      perLayer: _pos(_perLayer),
      kg: _posDec(_kg),
      meters: _posDec(_meters),
      width: _posDec(_width),
    );
    return c.isEmpty ? null : c;
  }

  int get _n => int.tryParse(_qty.text) ?? 0;

  /// Eski yozuvdagi qavat izohi tahrirda saqlanib qoladi.
  String get _note => _oldLayers?.note ?? '';

  Future<void> _addPart() async {
    final l = context.l10n;
    final name = await askText(
      context,
      title: l.addPart,
      label: l.partNameHint,
    );
    if (!mounted || name == null || name.trim().isEmpty) return;
    try {
      final id = await ref.read(catalogRepositoryProvider).addType(name);
      if (!mounted) return;
      setState(() => _type = id);
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = ref.watch(catalogProvider).value ?? widget.catalog;
    final type = _type;
    // Yangi yozuvda shu modelning faol zakazlari (tahrirda zakaz o'zgarmaydi).
    final orders = widget.initial != null
        ? const <Order>[]
        : activeOrdersFor(
            ref.watch(ordersProvider).value ?? const [],
            widget.modelId,
          );
    if (!_orderPicked && orders.isNotEmpty) _order = orders.first.id;
    Widget label(String text) => Text(
      text,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr(c.model(widget.modelId)),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: context.appPalette.text,
                ),
              ),
              const SizedBox(height: 16),
              if (widget.cutting) ...[
                ModelPhoto(
                  modelId: widget.modelId,
                  height: 120,
                  editable: true,
                ),
                const SizedBox(height: 16),
              ],
              if (orders.isNotEmpty) ...[
                label(l.orderLabel),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final o in orders)
                      ChoiceChip(
                        label: Text(
                          [
                            '№${o.id}',
                            if (o.customerName != null) o.customerName!,
                            if (o.deadline != null) shortDate(o.deadline!),
                          ].join(' · '),
                          style: const TextStyle(fontSize: 16),
                        ),
                        selected: _order == o.id,
                        onSelected: (_) => setState(() {
                          _order = o.id;
                          _orderPicked = true;
                        }),
                      ),
                    ChoiceChip(
                      label: Text(
                        l.noOrder,
                        style: const TextStyle(fontSize: 16),
                      ),
                      selected: _order == null,
                      onSelected: (_) => setState(() {
                        _order = null;
                        _orderPicked = true;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
              label(l.partLabel),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final t in c.types)
                    _ItemChip(
                      item: t,
                      selected: type == t.id,
                      onTap: () => setState(() => _type = t.id),
                      onLongPress: () => editType(context, t),
                    ),
                  ActionChip(
                    avatar: const Icon(CupertinoIcons.plus),
                    label: Text(l.addPart),
                    onPressed: _addPart,
                  ),
                ],
              ),
              if (type == null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l.pickPartFirst,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.orange,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              label(l.pickColorOptional),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final col in c.colors)
                    _ItemChip(
                      item: col,
                      dot: true,
                      selected: _color == col.id,
                      onTap: () {
                        setState(
                          () => _color = _color == col.id ? null : col.id,
                        );
                        _focus.requestFocus();
                      },
                      onLongPress: () => editColor(context, col),
                    ),
                  ActionChip(
                    avatar: const Icon(CupertinoIcons.plus),
                    label: Text(l.addColor),
                    onPressed: () => editColor(context),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.holdToEdit,
                  style: TextStyle(
                    fontSize: 14,
                    color: context.appPalette.muted,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              label(l.quantityQuestion),
              const SizedBox(height: 10),
              TextField(
                controller: _qty,
                focusNode: _focus,
                autofocus: widget.initial != null,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: context.appPalette.muted,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (widget.cutting && widget.initial == null) ...[
                const SizedBox(height: 12),
                _CutFields(
                  layers: _layers,
                  perLayer: _perLayer,
                  kg: _kg,
                  meters: _meters,
                  width: _width,
                  actual: _n,
                  estimate: _cut?.estimate,
                  onChanged: () => setState(() {}),
                ),
              ],
              if (widget.cutting) ...[
                const SizedBox(height: 12),
                label(l.markerPhoto),
                const SizedBox(height: 10),
                if (_markerPath case final p?)
                  PickedPhoto(p)
                else if (_marker case final m?)
                  MarkerPhoto(marker: m),
                if (_markerPath != null || _marker != null)
                  const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _markerBusy ? null : _pickMarker,
                        icon: _markerBusy
                            ? const CupertinoActivityIndicator()
                            : const Icon(CupertinoIcons.camera),
                        label: Text(
                          _markerPath != null || _marker != null
                              ? l.changePhoto
                              : l.addMarker,
                        ),
                      ),
                    ),
                    if (_markerPath != null || _marker != null) ...[
                      const SizedBox(width: 10),
                      IconButton(
                        tooltip: l.delete,
                        color: context.appPalette.danger,
                        onPressed: _markerBusy ? null : _removeMarker,
                        icon: const Icon(CupertinoIcons.delete),
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 20),
              GoldButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                onPressed: type == null || _n <= 0
                    ? null
                    : () => Navigator.pop<WorkItemResult>(context, (
                        typeId: type,
                        colorId: _color,
                        quantity: _n,
                        note: _note,
                        delete: false,
                        orderId: _order,
                        cut: _cut,
                        markerPath: widget.initial == null ? _markerPath : null,
                      )),
              ),
              if (widget.initial != null) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.appPalette.danger,
                    side: BorderSide(color: context.appPalette.danger),
                  ),
                  onPressed: () => Navigator.pop<WorkItemResult>(context, (
                    typeId: type ?? 0,
                    colorId: _color,
                    quantity: 0,
                    note: '',
                    delete: true,
                    orderId: null,
                    cut: null,
                    markerPath: null,
                  )),
                  icon: const Icon(CupertinoIcons.delete),
                  label: Text(l.delete),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemChip extends StatelessWidget {
  const _ItemChip({
    required this.item,
    required this.selected,
    required this.onTap,
    this.onLongPress,
    this.dot = false,
  });
  final CatalogItem item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool dot;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? context.appPalette.accent : context.appPalette.surface,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? context.appPalette.accent
                : context.appPalette.outline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot) ...[
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.appPalette.outline),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                context.tr(item.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? context.appPalette.onAccent
                      : context.appPalette.text,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Modelni tanlash: bosish — tanlash, bosib turish — tahrirlash.
Future<int?> askModel(BuildContext context, {bool showMoney = false}) =>
    showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ModelPicker(showMoney: showMoney),
    );

class _ModelPicker extends ConsumerWidget {
  const _ModelPicker({required this.showMoney});
  final bool showMoney;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final models = ref.watch(catalogProvider).value?.models ?? const [];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: Text(
                l.pickModel,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: context.appPalette.text,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text(
                l.holdToEdit,
                style: TextStyle(fontSize: 15, color: context.appPalette.muted),
              ),
            ),
            for (final m in models)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GoldCard(
                  onTap: () => Navigator.pop(context, m.id),
                  onLongPress: () => openModelForm(context, ref, model: m),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr(m.name),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (showMoney && m.rate != null)
                        Text(
                          l.pieceRate(fmtNum(m.rate)),
                          style: TextStyle(
                            fontSize: 16,
                            color: context.appPalette.accent,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: () => openModelForm(context, ref),
              icon: const Icon(CupertinoIcons.plus),
              label: Text(l.addModel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Davr ichida ishchining qilgan ishi — model bo'yicha, ranglar qo'shilgan holda.
class WorkBreakdown extends ConsumerWidget {
  const WorkBreakdown({
    super.key,
    required this.workerId,
    required this.from,
    required this.to,
    this.showMoney = true,
  });
  final int workerId;
  final DateTime from;
  final DateTime to;
  final bool showMoney;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(catalogProvider).value;
    final list = ref
        .watch(workerEntriesProvider((workerId: workerId, from: from, to: to)))
        .value;
    if (c == null || list == null) return const SizedBox(height: 60);
    final works = groupByModel(list, c.rate, merge: true);
    if (works.isEmpty) {
      return Text(
        context.l10n.noWorkYet,
        style: TextStyle(fontSize: 17, color: context.appPalette.muted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in works) ...[
          ModelWorkCard(work: w, catalog: c, showMoney: showMoney),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Bichuv "Qo'shimcha": yig'iq turadi, ochilsa qavat, bir qavatdagi dona,
/// mato kg/metr va buklangan eni. Taxmin va farq darhol ko'rinadi.
class _CutFields extends StatelessWidget {
  const _CutFields({
    required this.layers,
    required this.perLayer,
    required this.kg,
    required this.meters,
    required this.width,
    required this.actual,
    required this.estimate,
    required this.onChanged,
  });
  final TextEditingController layers;
  final TextEditingController perLayer;
  final TextEditingController kg;
  final TextEditingController meters;
  final TextEditingController width;
  final int actual;
  final int? estimate;
  final VoidCallback onChanged;

  Widget _field(
    BuildContext context,
    TextEditingController c,
    String label, {
    bool decimal = false,
    String? suffix,
  }) => SizedBox(
    width: 150,
    child: TextField(
      controller: c,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        decimal
            ? FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
            : FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(8),
      ],
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      onChanged: (_) => onChanged(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final est = estimate;
    final diff = est == null || actual <= 0 ? null : actual - est;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(
        l.cutDetails,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      subtitle: est == null ? null : Text(l.cutEstimate(est)),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _field(context, layers, l.layersCount),
            _field(context, perLayer, l.perLayerCount),
            _field(context, kg, l.fabricKg, decimal: true, suffix: l.kg),
            _field(
              context,
              meters,
              l.fabricMeters,
              decimal: true,
              suffix: l.meter,
            ),
            _field(context, width, l.foldedWidth, decimal: true, suffix: l.cm),
          ],
        ),
        if (est != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              diff == null
                  ? l.cutEstimate(est)
                  : '${l.cutEstimate(est)} · ${l.cutDiff(diff > 0 ? '+$diff' : '$diff')}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: diff != null && diff < 0
                    ? context.appPalette.danger
                    : context.appPalette.text,
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
