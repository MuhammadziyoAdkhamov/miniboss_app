import 'dart:math' as math;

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
import '../../catalog/presentation/model_info_sheet.dart';
import '../../catalog/presentation/model_photo.dart';
import '../../catalog/presentation/models_screen.dart';
import '../../../core/utils/date_text.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../data/work_repository.dart';
import '../domain/stock_chain.dart';
import '../domain/work_models.dart';
import '../../../core/theme/tokens.dart';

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
    this.passed = const {},
  });

  /// Yozuv id → keyingi bosqichga o'tgan dona (to'q yashil belgi uchun).
  final Map<int, int> passed;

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
    final money = showMoney && work.sum != null;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: context.appPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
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
                      fontSize: AppFont.title,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ModelInfoButton(modelId: work.modelId),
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
          if (money && work.rate != null && work.earned == null)
            Text(
              l.pieceRate(fmtNum(work.rate)),
              style: TextStyle(
                fontSize: AppFont.body,
                color: context.appPalette.muted,
              ),
            ),
          const SizedBox(height: AppSpace.sm),
          for (var i = 0; i < work.items.length; i++) ...[
            if (i > 0) const Divider(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr(_partName(catalog, work.items[i])),
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      fontWeight: FontWeight.w600,
                      color: context.appPalette.text,
                    ),
                  ),
                ),
                ColorQtyTile(
                  item: work.items[i],
                  catalog: catalog,
                  pending: pendingIds.contains(work.items[i].entryId),
                  passed: passed[work.items[i].entryId] ?? 0,
                  onTap: onTapItem == null
                      ? null
                      : () => onTapItem!(work.items[i]),
                ),
              ],
            ),
          ],
          if (onAdd != null) ...[
            const SizedBox(height: AppSpace.md),
            Align(
              alignment: Alignment.centerRight,
              child: _AddTile(onTap: onAdd!),
            ),
          ],
          const SizedBox(height: AppSpace.md),
          const Divider(),
          Text(
            money && work.rate != null && work.earned == null
                ? l.workFormula(
                    fmtNum(work.rate),
                    work.quantity,
                    fmtNum(work.sum),
                  )
                : money
                ? '${l.workTotal(work.quantity)} · ${somText(context, work.sum!)}'
                : l.workTotal(work.quantity),
            style: TextStyle(
              fontSize: AppFont.bodyLarge,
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
  return note.isNotEmpty &&
          !note.startsWith(userNoteMark) &&
          LayerCalc.parse(note) == null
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

/// Keyingi bosqichga o'tkazilgan qism: to'q yashil.
const _passedGreen = AppColors.deepGreen;

/// Rang katagi: tepada rang nomi, pastda katta son.
class ColorQtyTile extends StatelessWidget {
  const ColorQtyTile({
    super.key,
    required this.item,
    required this.catalog,
    this.onTap,
    this.pending = false,
    this.passed = 0,
  });
  final ColorQty item;
  final Catalog catalog;
  final VoidCallback? onTap;

  /// Keyingi bosqich qabul qilgan dona: hammasi o'tgan bo'lsa katak to'q yashil.
  final int passed;

  /// Internetsiz yozilgan, serverga hali yetmagan yozuv.
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final allPassed = passed > 0 && passed >= item.quantity;
    final color = allPassed
        ? _passedGreen
        : catalog.colorValue(item.colorId) ?? context.appPalette.surface2;
    final dark = allPassed || color.computeLuminance() < 0.45;
    final name = item.colorId == null
        ? '—'
        : context.tr(catalog.color(item.colorId));
    return Material(
      color: allPassed ? _passedGreen : context.appPalette.surface2,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                color: color,
                padding: const EdgeInsets.symmetric(
                  vertical: 3,
                  horizontal: AppSpace.xs,
                ),
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    fontWeight: FontWeight.w700,
                    color: dark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpace.sm,
                  horizontal: AppSpace.xs,
                ),
                child: FittedBox(
                  child: Text(
                    context.l10n.pcsShort(item.quantity),
                    style: TextStyle(
                      fontSize: AppFont.titleLarge,
                      fontWeight: FontWeight.w700,
                      color: allPassed ? Colors.white : null,
                    ),
                  ),
                ),
              ),
              if (passed > 0 && !allPassed)
                Container(
                  width: double.infinity,
                  color: _passedGreen.withValues(alpha: 0.15),
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.passedPart(passed),
                      style: const TextStyle(
                        fontSize: AppFont.caption,
                        fontWeight: FontWeight.w700,
                        color: _passedGreen,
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
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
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
    padding: const EdgeInsets.symmetric(vertical: 3, horizontal: AppSpace.xs),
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
              fontSize: AppFont.caption,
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
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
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
/// hisobi ham: 1 qavatdagi dona × qavat soni = taxminiy son.
Future<WorkItemResult?> askWorkItem(
  BuildContext context, {
  required Catalog catalog,
  required int modelId,
  ColorQty? initial,
  bool cutting = false,
  Department? department,
}) => showModalBottomSheet<WorkItemResult>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _ColorQtySheet(
    catalog: catalog,
    modelId: modelId,
    initial: initial,
    cutting: cutting,
    department: department,
  ),
);

class _ColorQtySheet extends ConsumerStatefulWidget {
  const _ColorQtySheet({
    required this.catalog,
    required this.modelId,
    required this.cutting,
    this.initial,
    this.department,
  });
  final Catalog catalog;
  final int modelId;
  final ColorQty? initial;
  final bool cutting;

  /// Ishchining bo'limi: oldingi bosqichdan kelgani va qoldiq shundan.
  final Department? department;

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
      kg: _posDec(_kg),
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
    Widget label(String text) => Text(
      text,
      style: const TextStyle(
        fontSize: AppFont.body,
        fontWeight: FontWeight.w600,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xl,
            0,
            AppSpace.xl,
            AppSpace.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr(c.model(widget.modelId)),
                style: TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: context.appPalette.text,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              if (widget.cutting) ...[
                ModelPhoto(
                  modelId: widget.modelId,
                  height: 120,
                  editable: true,
                ),
                const SizedBox(height: AppSpace.lg),
              ],
              if (orders.isNotEmpty) ...[
                label(l.orderLabel),
                const SizedBox(height: AppSpace.md),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final o in orders)
                      ChoiceChip(
                        label: Text(
                          [
                            '№${o.id}',
                            if (o.customerName != null)
                              context.tr(o.customerName!),
                            if (o.deadline != null) shortDate(o.deadline!),
                          ].join(' · '),
                          style: const TextStyle(fontSize: AppFont.label),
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
                        style: const TextStyle(fontSize: AppFont.label),
                      ),
                      selected: _order == null,
                      onSelected: (_) => setState(() {
                        _order = null;
                        _orderPicked = true;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xl),
              ],
              label(_multi ? l.partLabelMulti : l.partLabel),
              const SizedBox(height: AppSpace.md),
              Column(
                children: [
                  for (final t in c.types)
                    GroupRow(
                      title: context.tr(t.name),
                      icon: _multi
                          ? (_picked.contains(t.id)
                                ? CupertinoIcons.checkmark_square_fill
                                : CupertinoIcons.square)
                          : (type == t.id
                                ? CupertinoIcons.checkmark_circle_fill
                                : CupertinoIcons.circle),
                      iconColor:
                          (_multi ? _picked.contains(t.id) : type == t.id)
                          ? context.appPalette.accent
                          : context.appPalette.muted,
                      value: partLeft(t.id),
                      onTap: () => setState(() {
                        if (!_multi) {
                          _type = t.id;
                          return;
                        }
                        if (!_picked.remove(t.id)) _picked.add(t.id);
                        _type = _picked.firstOrNull;
                      }),
                      onLongPress: () => editType(context, t),
                    ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addPart,
                  icon: const Icon(CupertinoIcons.add),
                  label: Text(l.addPart),
                ),
              ),
              if (type == null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.sm),
                  child: Text(
                    l.pickPartFirst,
                    style: const TextStyle(
                      fontSize: AppFont.label,
                      fontWeight: FontWeight.w600,
                      color: AppColors.orange,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpace.xl),
              label(l.pickColorOptional),
              const SizedBox(height: AppSpace.md),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final col in c.colors)
                    _ItemChip(
                      item: col,
                      dot: true,
                      count: colorLeft(col.id),
                      selected: _multi
                          ? _colors.contains(col.id)
                          : _color == col.id,
                      onTap: () => _toggleColor(col.id),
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
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Text(
                  l.holdToEdit,
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    color: context.appPalette.muted,
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              label(l.quantityQuestion),
              const SizedBox(height: AppSpace.md),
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
                  enabledBorder: over
                      ? UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: context.appPalette.danger,
                            width: 2,
                          ),
                        )
                      : null,
                  focusedBorder: over
                      ? UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: context.appPalette.danger,
                            width: 2,
                          ),
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (_multi && _colors.length > 1) ...[
                for (final id in _colors)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.sm),
                    child: Row(
                      children: [
                        Expanded(child: label(context.tr(c.color(id)))),
                        SizedBox(
                          width: 130,
                          child: TextField(
                            controller: _colorCtl(id),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(5),
                            ],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: AppFont.titleLarge,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              hintText: _n > 0 ? '$_n' : '0',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpace.sm),
                label(l.pcsShort(total)),
              ],
              if (a != null && limit != null)
                _ChainInfo(
                  from: context.tr(a.from.displayName),
                  part: [
                    if (a.byPart && type != null) context.tr(c.type(type)),
                    if (a.byColor) context.tr(c.color(_color)),
                  ].join(' · '),
                  came: a.came,
                  done: a.done - _own(a),
                  left: limit,
                  over: over,
                ),
              if (fabrics.isNotEmpty) ...[
                const SizedBox(height: AppSpace.xl),
                label(l.fabricTaken),
                const SizedBox(height: AppSpace.md),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final f in fabrics)
                      ChoiceChip(
                        label: Text(
                          '${context.tr(f.name)} · ${fmtNum(f.stock)} ${l.kg}',
                          style: const TextStyle(fontSize: AppFont.label),
                        ),
                        selected: _fabric == f.id,
                        onSelected: (_) => setState(
                          () => _fabric = _fabric == f.id ? null : f.id,
                        ),
                      ),
                  ],
                ),
                if (fabric != null) ...[
                  const SizedBox(height: AppSpace.md),
                  TextField(
                    controller: _kg,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      LengthLimitingTextInputFormatter(8),
                    ],
                    style: const TextStyle(
                      fontSize: AppFont.headline,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      labelText: l.fabricKg,
                      suffixText: l.kg,
                      errorText: fabricOver ? l.notEnough : null,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  if (usedKg != null && total > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.sm),
                      child: Text(
                        l.fabricPerPiece(
                          (usedKg.toDouble() / total).toStringAsFixed(3),
                        ),
                        style: const TextStyle(
                          fontSize: AppFont.bodyLarge,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ],
              if (widget.cutting && widget.initial == null) ...[
                const SizedBox(height: AppSpace.md),
                _CutFields(
                  layers: _layers,
                  perLayer: _perLayer,
                  kg: _kg,
                  meters: _meters,
                  width: _width,
                  actual: total,
                  fabricKg: _posDec(_kg),
                  estimate: _cut?.estimate,
                  onChanged: () => setState(() {}),
                ),
              ],
              const SizedBox(height: AppSpace.md),
              TextField(
                controller: _userNote,
                decoration: InputDecoration(labelText: l.noteOptional),
              ),
              if (widget.cutting) ...[
                const SizedBox(height: AppSpace.md),
                label(l.markerPhoto),
                const SizedBox(height: AppSpace.md),
                if (_markerPath case final p?)
                  PickedPhoto(p)
                else if (_marker case final m?)
                  MarkerPhoto(marker: m),
                if (_markerPath != null || _marker != null)
                  const SizedBox(height: AppSpace.md),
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
                      const SizedBox(width: AppSpace.md),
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
              const SizedBox(height: AppSpace.xl),
              AppButton(
                // Bichuvda: "Bichilyapti" (keyin "Bichilgan").
                label: widget.cutting ? l.cuttingNow : l.stateInProgress,
                icon: CupertinoIcons.gear,
                onPressed: type == null || !qtyReady || over
                    ? null
                    : () => Navigator.pop<WorkItemResult>(context, (
                        typeId: type,
                        colorId: _color,
                        quantity: _multi ? _qtyOf(_color) : _n,
                        fabricId: _fabric,
                        extraColors: [
                          if (_multi)
                            for (final id in _colors)
                              if (id != _color)
                                (colorId: id, quantity: _qtyOf(id)),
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
                      )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Son ostida: qayerdan nechta kelgan, nechtasi yozilgan va qancha qoldi.
/// Ko'p yozilsa — qizil, saqlash tugmasi o'chadi.
class _ChainInfo extends StatelessWidget {
  const _ChainInfo({
    required this.from,
    required this.part,
    required this.came,
    required this.done,
    required this.left,
    required this.over,
  });
  final String from;
  final String part;
  final int came;
  final int done;
  final int left;
  final bool over;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final color = over || left == 0 ? p.danger : p.success;
    return Container(
      margin: const EdgeInsets.only(top: AppSpace.md),
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              if (part.isNotEmpty) part,
              l.chainCame(from, came, done),
            ].join(' · '),
            style: TextStyle(fontSize: AppFont.label, color: p.muted),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            over
                ? l.chainOnlyLeft(left)
                : left == 0
                ? l.chainNoneLeft(from)
                : l.chainLeft(left),
            style: TextStyle(
              fontSize: AppFont.title,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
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
    this.count,
  });
  final CatalogItem item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool dot;

  /// Shu qism/rangdan qolgani ("120 ta") — oldingi bosqich yozgan bo'lsa.
  final String? count;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? context.appPalette.accent : context.appPalette.surface,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: onTap,
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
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
              const SizedBox(width: AppSpace.md),
            ],
            Flexible(
              child: Text(
                context.tr(item.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFont.bodyLarge,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? context.appPalette.onAccent
                      : context.appPalette.text,
                ),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: AppSpace.sm),
              Text(
                count!,
                style: TextStyle(
                  fontSize: AppFont.label,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? context.appPalette.onAccent
                      : context.appPalette.success,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Modelni tanlash: bosish — tanlash, bosib turish — tahrirlash.
Future<int?> askModel(
  BuildContext context, {
  bool showMoney = false,
  Department? department,
}) => showModalBottomSheet<int>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => _ModelPicker(showMoney: showMoney, department: department),
);

class _ModelPicker extends ConsumerWidget {
  const _ModelPicker({required this.showMoney, this.department});
  final bool showMoney;

  /// Ishchining bo'limi: har model yonida oldingi bosqichdan qolgani chiqadi.
  final Department? department;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final all = ref.watch(catalogProvider).value?.models ?? const [];
    final dept = department;
    final chain = dept == null ? null : ref.watch(stockChainProvider).value;
    // Qoldig'i bor modellar tepada; null — tekshirilmaydi (son ko'rsatilmaydi).
    final left = <int, int?>{
      for (final m in all)
        m.id: chain == null
            ? null
            : switch (chain.availableFor(dept!, m.id)) {
                final a? => math.max(0, a.left),
                _ => null,
              },
    };
    final models = [...all]
      ..sort((a, b) {
        int rank(int id) => switch (left[id]) {
          final n? when n > 0 => 0,
          null => 1,
          _ => 2,
        };
        return rank(a.id).compareTo(rank(b.id));
      });
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                0,
                AppSpace.xs,
                AppSpace.xs,
              ),
              child: Text(
                l.pickModel,
                style: TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: context.appPalette.text,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                0,
                AppSpace.xs,
                AppSpace.md,
              ),
              child: Text(
                l.holdToEdit,
                style: TextStyle(
                  fontSize: AppFont.caption,
                  color: context.appPalette.muted,
                ),
              ),
            ),
            for (final m in models)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: AppCard(
                  onTap: () => Navigator.pop(context, m.id),
                  onLongPress: () => openModelForm(context, ref, model: m),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr(m.name),
                          style: const TextStyle(
                            fontSize: AppFont.title,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (left[m.id] case final n?)
                        Text(
                          l.leftPcs(n),
                          style: TextStyle(
                            fontSize: AppFont.title,
                            fontWeight: FontWeight.w700,
                            color: n > 0
                                ? context.appPalette.success
                                : context.appPalette.muted,
                          ),
                        )
                      else if (showMoney && m.rate != null)
                        Text(
                          l.pieceRate(fmtNum(m.rate)),
                          style: TextStyle(
                            fontSize: AppFont.label,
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
        style: TextStyle(
          fontSize: AppFont.body,
          color: context.appPalette.muted,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in works) ...[
          ModelWorkCard(work: w, catalog: c, showMoney: showMoney),
          const SizedBox(height: AppSpace.md),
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
    required this.fabricKg,
    required this.estimate,
    required this.onChanged,
  });
  final TextEditingController layers;
  final TextEditingController perLayer;
  final TextEditingController kg;
  final TextEditingController meters;
  final TextEditingController width;
  final int actual;

  /// Ketgan mato (kg): 1 donaga sarf shundan.
  final Decimal? fabricKg;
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
      style: const TextStyle(
        fontSize: AppFont.title,
        fontWeight: FontWeight.w600,
      ),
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
        style: const TextStyle(
          fontSize: AppFont.body,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: est == null ? null : Text(l.cutEstimate(est)),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _field(context, layers, l.layersCount),
            _field(context, perLayer, l.perLayerCount),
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
            padding: const EdgeInsets.only(top: AppSpace.md),
            child: Text(
              diff == null
                  ? l.cutEstimate(est)
                  : '${l.cutEstimate(est)} · ${l.cutDiff(diff > 0 ? '+$diff' : '$diff')}',
              style: TextStyle(
                fontSize: AppFont.bodyLarge,
                fontWeight: FontWeight.w700,
                color: diff != null && diff < 0
                    ? context.appPalette.danger
                    : context.appPalette.text,
              ),
            ),
          ),
        const SizedBox(height: AppSpace.sm),
      ],
    );
  }
}
