import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../../catalog/presentation/edit_sheets.dart';
import '../../catalog/presentation/model_photo.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../data/work_repository.dart';
import '../domain/stock_chain.dart';
import '../domain/work_models.dart';

part 'color_qty_sheet_parts.dart';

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

/// Oynadan natija: qism (tur) id, rang, son va izoh (null — o'zgarmaydi,
/// "" — izoh o'chadi). [delete] bo'lsa qolganlari ahamiyatsiz.
typedef WorkItemResult = ({
  int typeId,
  int? colorId,
  int quantity,
  String? note,
  bool delete,
  int? orderId,
  CutDetails? cut,

  /// Yangi bichuv yozuviga biriktiriladigan marker rasmi (saqlangach yuklanadi).
  String? markerPath,

  /// Bichuvda bir nechta qism tanlansa (ishton, kostyum...) — [typeId]dan
  /// tashqari qolganlari: har biriga xuddi shu son va rang bilan yozuv.
  List<int> extraTypeIds,

  /// Bir nechta rang tanlansa — [colorId]dan tashqari ranglar va har birining
  /// soni.
  List<({int colorId, int quantity})> extraColors,

  /// Bichuvda tanlangan mato: [CutDetails.kg] shu matodan ombordan ayriladi.
  int? fabricId,
});

/// "+" bosilganda qism, rang va sonni so'raydi. Bichuvda ([cutting]) qavat
/// hisobi ham: 1 qavatdagi dona × qavat soni = taxminiy son. [colorId] —
/// yangi yozuvda oldindan tanlangan rang (kartadagi "+" dan).
///
/// Tartib: model → (zakaz) → qism → rang → son → qo'shimchalar. Saqlash
/// tugmasi pastda qotib turadi va klaviatura ochilsa uning ustiga chiqadi.
Future<WorkItemResult?> askWorkItem(
  BuildContext context, {
  required Catalog catalog,
  required int modelId,
  ColorQty? initial,
  bool cutting = false,
  Department? department,
  int? colorId,
}) => showModalBottomSheet<WorkItemResult>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _ColorQtySheet(
    catalog: catalog,
    modelId: modelId,
    initial: initial,
    cutting: cutting,
    department: department,
    presetColor: colorId,
  ),
);

class _ColorQtySheet extends ConsumerStatefulWidget {
  const _ColorQtySheet({
    required this.catalog,
    required this.modelId,
    required this.cutting,
    this.initial,
    this.department,
    this.presetColor,
  });
  final Catalog catalog;
  final int modelId;
  final ColorQty? initial;
  final bool cutting;

  /// Ishchining bo'limi: oldingi bosqichdan kelgani va qoldiq shundan.
  final Department? department;

  /// Kartadagi "+" dan: kartaning rangi oldindan tanlangan (almashtirsa bo'ladi).
  final int? presetColor;

  @override
  ConsumerState<_ColorQtySheet> createState() => _ColorQtySheetState();
}

class _ColorQtySheetState extends ConsumerState<_ColorQtySheet> {
  late int? _color = widget.initial == null
      ? widget.presetColor
      : widget.initial!.colorId;
  late int? _type = widget.initial?.typeId == null
      ? (widget.catalog.types.length == 1
            ? widget.catalog.types.single.id
            : null)
      : partTypeId(
          widget.catalog,
          widget.initial!.typeId!,
          widget.initial!.componentName,
        );

  /// Yangi yozuvda (har bosqichda) bir nechta qism tanlanadi; [_type] —
  /// birinchisi. Tahrirda bitta: bir yozuv — bitta qism.
  bool get _multi => widget.initial == null;
  late final Set<int> _picked = {?_type};

  /// Yangi yozuvda bir nechta rang: [_color] — birinchisi. Rang soni bo'sh
  /// qolsa, umumiy son olinadi.
  late final Set<int> _colors = {?_color};
  final _colorQty = <int, TextEditingController>{};

  TextEditingController _colorCtl(int id) =>
      _colorQty.putIfAbsent(id, TextEditingController.new);

  int _qtyOf(int? colorId) =>
      (_colors.length > 1 && colorId != null
          ? int.tryParse(_colorQty[colorId]?.text ?? '')
          : null) ??
      _n;

  void _toggleColor(int id) => setState(() {
    if (!_multi) {
      _color = _color == id ? null : id;
      return;
    }
    if (!_colors.remove(id)) _colors.add(id);
    _color = _colors.firstOrNull;
  });

  void _togglePart(int id) => setState(() {
    if (!_multi) {
      _type = id;
      return;
    }
    if (!_picked.remove(id)) _picked.add(id);
    _type = _picked.firstOrNull;
  });

  late final _oldLayers = LayerCalc.parse(widget.initial?.componentName);
  late final _qty = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.quantity}',
  );

  final _focus = FocusNode();
  final _userNote = TextEditingController();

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
    // Har o'chirish tasdiqdan o'tadi (yangi yozuvdagi tanlangan rasm ham).
    if (!await confirmDialog(
          context,
          context.l10n.deleteQuestion,
          confirmLabel: context.l10n.delete,
        ) ||
        !mounted) {
      return;
    }
    final id = widget.initial?.entryId;
    if (id == null) {
      setState(() => _markerPath = null);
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

  /// Bichuvda olingan mato (ombordan avtomatik ayriladi).
  int? _fabric;

  /// Tanlangan zakaz (null — zakazsiz). Boshida eng yaqin muddatlisi.
  int? _order;
  bool _orderPicked = false;

  @override
  void dispose() {
    _qty.dispose();
    _focus.dispose();
    _userNote.dispose();
    for (final c in [
      ..._colorQty.values,
      _layers,
      _perLayer,
      _kg,
      _meters,
      _width,
    ]) {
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
      // Kg maydoni faqat mato tanlanganda ko'rinadi: matosiz kg yuborilmaydi.
      kg: _fabric == null ? null : _posDec(_kg),
      meters: _posDec(_meters),
      width: _posDec(_width),
    );
    return c.isEmpty ? null : c;
  }

  int get _n => int.tryParse(_qty.text) ?? 0;

  late final int? _initialType = widget.initial?.typeId == null
      ? null
      : partTypeId(
          widget.catalog,
          widget.initial!.typeId!,
          widget.initial!.componentName,
        );

  /// Tahrirlanayotgan yozuvning o'zi [a] hisobida "yozilgan"ga kirganmi —
  /// kirgan bo'lsa, uning soni qoldiqqa qaytariladi.
  int _own(Availability a) {
    final i = widget.initial;
    if (i == null) return 0;
    if (a.byPart && _initialType != _type) return 0;
    if (a.byColor && i.colorId != _color) return 0;
    return i.quantity;
  }

  /// Tahrirda izoh o'zgarmaydi (null). Faqat eski izoh qo'lda yozilgan qism
  /// nomi bo'lib, qism boshqasiga almashsa — o'chadi (aks holda yangi qism
  /// o'rniga eski nom ko'rinib qoladi).
  String? get _note {
    final initial = widget.initial;
    if (initial == null) return '';
    final old = initial.componentName?.trim() ?? '';
    if (old.isEmpty || _oldLayers != null || initial.typeId == null) {
      return null;
    }
    final initialType = partTypeId(
      widget.catalog,
      initial.typeId!,
      initial.componentName,
    );
    return _type != initialType ? '' : null;
  }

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
      setState(() {
        if (_multi) _picked.add(id);
        _type = _multi ? _picked.first : id;
      });
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final c = ref.watch(catalogProvider).value ?? widget.catalog;
    final type = _type;
    // Oldingi bosqichdan kelgani: qism va rang tanlansa — shular bo'yicha.
    final dept = widget.department;
    final chain = dept == null ? null : ref.watch(stockChainProvider).value;
    Availability? avail({int? typeId, int? colorId}) => chain?.availableFor(
      dept!,
      widget.modelId,
      typeId: typeId,
      colorId: colorId,
    );
    final a = avail(typeId: type, colorId: _color);
    final limit = a == null ? null : math.max(0, a.left + _own(a));
    final colorList = _colors.isEmpty ? <int?>[null] : <int?>[..._colors];
    final total = _multi ? colorList.fold(0, (s, id) => s + _qtyOf(id)) : _n;
    // Har qism × rang qoldig'i yetishi kerak; oldingi bosqich rang yozmagan
    // bo'lsa, ranglar yig'indisi qism qoldig'idan oshmasin.
    bool multiOver() => _picked.any((t) {
      var noColor = 0;
      int? partLeft;
      for (final id in colorList) {
        final x = avail(typeId: t, colorId: id);
        if (x == null) return false;
        if (x.byColor) {
          if (_qtyOf(id) > math.max(0, x.left)) return true;
        } else {
          noColor += _qtyOf(id);
          partLeft = math.max(0, x.left);
        }
      }
      return partLeft != null && noColor > partLeft;
    });
    // Mato: filial matolari; kg qoldiqdan oshmasin.
    final fabrics = widget.cutting && widget.initial == null
        ? [
            for (final f
                in ref.watch(fabricsProvider).value ?? const <Fabric>[])
              if (f.branchId == null ||
                  dept?.branchId == null ||
                  f.branchId == dept!.branchId)
                f,
          ]
        : const <Fabric>[];
    final fabric = fabrics.where((f) => f.id == _fabric).firstOrNull;
    final usedKg = _posDec(_kg);
    final fabricOver =
        fabric != null && usedKg != null && usedKg > fabric.stock;
    final over =
        (_multi ? multiOver() : (limit != null && _n > limit)) || fabricOver;
    final qtyReady = _multi ? colorList.every((id) => _qtyOf(id) > 0) : _n > 0;
    String? partLeft(int typeId) => switch (avail(typeId: typeId)) {
      final x? when x.byPart => l.leftPcs(math.max(0, x.left)),
      _ => null,
    };
    String? colorLeft(int colorId) => type == null
        ? null
        : switch (avail(typeId: type, colorId: colorId)) {
            final x? when x.byColor => l.leftPcs(math.max(0, x.left)),
            _ => null,
          };
    // Yangi yozuvda shu modelning faol zakazlari (tahrirda zakaz o'zgarmaydi).
    final orders = widget.initial != null
        ? const <Order>[]
        : activeOrdersFor(
            ref.watch(ordersProvider).value ?? const [],
            widget.modelId,
          );
    if (!_orderPicked && orders.isNotEmpty) _order = orders.first.id;
    final hasMarker = _markerPath != null || _marker != null;

    void save() => Navigator.pop<WorkItemResult>(context, (
      typeId: type!,
      colorId: _color,
      quantity: _multi ? _qtyOf(_color) : _n,
      fabricId: _fabric,
      extraColors: [
        if (_multi)
          for (final id in _colors)
            if (id != _color) (colorId: id, quantity: _qtyOf(id)),
      ],
      note: _userNote.text.trim().isEmpty
          ? _note
          : '$userNoteMark ${_userNote.text.trim()}',
      delete: false,
      orderId: _order,
      cut: _cut,
      markerPath: widget.initial == null ? _markerPath : null,
      extraTypeIds: _multi
          ? [
              for (final t in _picked)
                if (t != type) t,
            ]
          : const [],
    ));

    return Padding(
      // Klaviatura ochilsa butun oyna (saqlash tugmasi bilan) uning ustiga
      // ko'tariladi; maydonlar esa yuqoridagi ro'yxat ichida suriladi.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Qaysi model.
                  _SheetHeader(
                    title: context.tr(c.model(widget.modelId)),
                    modelId: widget.cutting ? widget.modelId : null,
                  ),
                  // 2. Zakaz (bo'lsa) — eng yaqin muddatlisi oldindan tanlangan.
                  if (orders.isNotEmpty)
                    _Section(
                      title: l.orderLabel,
                      child: ChoiceGroup<int?>(
                        choices: [
                          for (final o in orders)
                            Choice(
                              o.id,
                              [
                                '№${o.id}',
                                if (o.customerName != null)
                                  context.tr(o.customerName!),
                                if (o.deadline != null) shortDate(o.deadline!),
                              ].join(' · '),
                            ),
                          Choice(null, l.noOrder),
                        ],
                        value: _order,
                        onChanged: (v) => setState(() {
                          _order = v;
                          _orderPicked = true;
                        }),
                      ),
                    ),
                  // 3. Qism.
                  _Section(
                    title: _multi ? l.partLabelMulti : l.partLabel,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final t in c.types) ...[
                          _PickRow(
                            title: context.tr(t.name),
                            multi: _multi,
                            selected: _multi
                                ? _picked.contains(t.id)
                                : type == t.id,
                            trailing: partLeft(t.id),
                            onTap: () => _togglePart(t.id),
                            onLongPress: () => editType(context, t),
                          ),
                          const Divider(height: 0.5, indent: _kRowIndent),
                        ],
                        _ActionRow(
                          icon: CupertinoIcons.add,
                          label: l.addPart,
                          onTap: _addPart,
                        ),
                      ],
                    ),
                  ),
                  // 4. Rang.
                  _Section(
                    title: l.pickColorOptional,
                    footer: l.holdToEdit,
                    child: Wrap(
                      spacing: AppSpace.sm,
                      runSpacing: AppSpace.sm,
                      children: [
                        for (final col in c.colors)
                          _ColorChip(
                            item: col,
                            count: colorLeft(col.id),
                            selected: _multi
                                ? _colors.contains(col.id)
                                : _color == col.id,
                            onTap: () => _toggleColor(col.id),
                            onLongPress: () => editColor(context, col),
                          ),
                        _AddChip(
                          label: l.addColor,
                          onTap: () => editColor(context),
                        ),
                      ],
                    ),
                  ),
                  // 5. Son — oldingi bosqich qoldig'i shu yerning o'zida.
                  _Section(
                    title: l.quantityQuestion,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _QtyField(
                          controller: _qty,
                          focusNode: _focus,
                          autofocus: widget.initial != null,
                          over: over,
                          onChanged: () => setState(() {}),
                        ),
                        const SizedBox(height: AppSpace.sm),
                        _QuickAdd(
                          controller: _qty,
                          onChanged: () => setState(() {}),
                        ),
                        if (_multi && _colors.length > 1) ...[
                          for (final id in _colors)
                            _ColorQtyRow(
                              name: context.tr(c.color(id)),
                              color: c.colorValue(id),
                              controller: _colorCtl(id),
                              hint: _n > 0 ? '$_n' : '0',
                              onChanged: () => setState(() {}),
                            ),
                          const SizedBox(height: AppSpace.md),
                          Text(
                            l.pcsShort(total),
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: AppFont.title,
                              fontWeight: FontWeight.w700,
                              color: p.text,
                            ),
                          ),
                        ],
                        if (a != null && limit != null)
                          _ChainInfo(
                            from: context.tr(a.from.displayName),
                            part: [
                              if (a.byPart && type != null)
                                context.tr(c.type(type)),
                              if (a.byColor) context.tr(c.color(_color)),
                            ].join(' · '),
                            came: a.came,
                            done: a.done - _own(a),
                            left: limit,
                            over: over,
                          ),
                      ],
                    ),
                  ),
                  // 6. Bichuv: mato va qavat hisobi.
                  if (fabrics.isNotEmpty)
                    _Section(
                      title: l.fabricTaken,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ChoiceGroup<int>(
                            choices: [
                              for (final f in fabrics)
                                Choice(
                                  f.id,
                                  '${context.tr(f.name)} · '
                                  '${fmtNum(f.stock)} ${l.kg}',
                                ),
                            ],
                            value: _fabric,
                            onChanged: (id) => setState(() {
                              _fabric = _fabric == id ? null : id;
                              // Tanlov olib tashlansa — yashirin kg qolmasin.
                              if (_fabric == null) _kg.clear();
                            }),
                          ),
                          if (fabric != null) ...[
                            const SizedBox(height: AppSpace.lg),
                            _NumberField(
                              controller: _kg,
                              label: l.fabricKg,
                              suffix: l.kg,
                              decimal: true,
                              large: true,
                              error: fabricOver ? l.notEnough : null,
                              onChanged: () => setState(() {}),
                            ),
                            if (usedKg != null && total > 0)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpace.sm,
                                ),
                                child: Text(
                                  l.fabricPerPiece(
                                    (usedKg.toDouble() / total).toStringAsFixed(
                                      3,
                                    ),
                                  ),
                                  style: TextStyle(
                                    fontSize: AppFont.bodyLarge,
                                    fontWeight: FontWeight.w700,
                                    color: p.text,
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  if (widget.cutting && widget.initial == null)
                    _Section(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.lg,
                      ),
                      child: _CutFields(
                        layers: _layers,
                        perLayer: _perLayer,
                        meters: _meters,
                        width: _width,
                        actual: total,
                        estimate: _cut?.estimate,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  // 7. Izoh (ixtiyoriy).
                  _Section(
                    child: TextField(
                      controller: _userNote,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(fontSize: AppFont.body, color: p.text),
                      decoration: InputDecoration(labelText: l.noteOptional),
                    ),
                  ),
                  // 8. Bichuv: marker rasmi.
                  if (widget.cutting)
                    _Section(
                      title: l.markerPhoto,
                      padding: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (hasMarker)
                            Padding(
                              padding: const EdgeInsets.all(AppSpace.md),
                              child: _markerPath != null
                                  ? PickedPhoto(_markerPath!)
                                  : MarkerPhoto(marker: _marker!),
                            ),
                          if (hasMarker)
                            const Divider(height: 0.5, indent: _kRowIndent),
                          _ActionRow(
                            icon: CupertinoIcons.camera,
                            label: hasMarker ? l.changePhoto : l.addMarker,
                            busy: _markerBusy,
                            onTap: _markerBusy ? null : _pickMarker,
                          ),
                          if (hasMarker) ...[
                            const Divider(height: 0.5, indent: _kRowIndent),
                            _ActionRow(
                              icon: CupertinoIcons.delete,
                              label: l.delete,
                              danger: true,
                              onTap: _markerBusy ? null : _removeMarker,
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Bitta asosiy harakat — pastda, bosh barmoq yetadigan joyda.
          _SaveBar(
            // Bichuvda: "Bichilyapti" (keyin "Bichilgan").
            label: widget.cutting ? l.cuttingNow : l.stateInProgress,
            hint: type == null ? l.pickPartFirst : null,
            onPressed: type == null || !qtyReady || over ? null : save,
          ),
        ],
      ),
    );
  }
}
