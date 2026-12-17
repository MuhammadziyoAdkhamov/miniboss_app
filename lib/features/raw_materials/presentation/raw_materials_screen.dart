import '../../../core/widgets/color_picker.dart';
import '../../../routing/menu.dart';
import '../../../core/widgets/ios_kit.dart';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/filial_field.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/date_range.dart';
import '../../../core/widgets/search_row.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../batches/data/batch_providers.dart';
import '../data/raw_materials_repository.dart';
import '../domain/raw_material.dart';

/// Xomashyo (TZ 6.3).
class RawMaterialsScreen extends ConsumerStatefulWidget {
  const RawMaterialsScreen({super.key});

  @override
  ConsumerState<RawMaterialsScreen> createState() => _RawMaterialsScreenState();
}

class _RawMaterialsScreenState extends ConsumerState<RawMaterialsScreen> {
  String _q = '';
  bool _inStock = true;
  DateTimeRange? _range;

  Future<void> _open([RawMaterial? r]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => RawMaterialFormScreen(item: r)),
    );
    if (saved == true) {
      invalidateLists(ref);
      ref.invalidate(rawInStockProvider);
    }
  }

  Future<void> _delete(RawMaterial r) async {
    final l = AppL10n.of(context);
    if (!await confirmDelete(
      context,
      l.rawWhat(r.name, formatKg(r.weightKg)),
    )) {
      return;
    }
    if (!mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(rawMaterialsRepositoryProvider).delete(r.id),
      success: "O'chirildi",
    );
    if (ok) {
      invalidateLists(ref);
      ref.invalidate(rawInStockProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filial = ref.watch(selectedFilialProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.rawMaterials));
    final hidePrice = isManagerRole(ref.watch(currentUserProvider)?.role);
    return SectionScaffold(
      section: AppSection.rawMaterials,
      title: l.sectionRawMaterials,
      fab: FloatingActionButton.extended(
        onPressed: () => _open(),
        icon: const Icon(Icons.add),
        label: Text(l.commonAdd),
      ),
      body: Column(
        children: [
          SearchBarRow(
            onChanged: (v) => setState(() => _q = v),
            chips: [
              FilterOption(
                l.rawInStock,
                _inStock,
                () => setState(() => _inStock = true),
              ),
              FilterOption(
                l.commonAll,
                !_inStock,
                () => setState(() => _inStock = false),
              ),
              dateRangeOption(
                context,
                _range,
                (r) => setState(() => _range = r),
              ),
            ],
          ),
          Expanded(
            child: QueryList<RawMaterial>(
              query: PagedQuery('/raw-materials', {
                'q': _q,
                'in_stock': _inStock ? true : null,
                'filial_id': filial,
                ...rangeParams(_range),
              }, RawMaterial.fromJson),
              empty: EmptyState(
                text: l.rawEmpty,
                actionLabel: readOnly ? null : l.commonAdd,
                onAction: readOnly ? null : () => _open(),
              ),
              itemBuilder: (context, r) {
                // Boshqa odam kiritgani: narxi yashirin (server 0 beradi),
                // manager uni o'zgartira olmaydi.
                final locked =
                    readOnly ||
                    (hidePrice && (double.tryParse(r.pricePerKg) ?? 0) == 0);
                return RecordTile(
                  leading: IconBadge(
                    icon: sectionIcon(AppSection.rawMaterials),
                    color: sectionColor(AppSection.rawMaterials),
                    size: 38,
                  ),
                  title: r.color == null ? r.name : '${r.name}, ${r.color}',
                  subtitle: formatDate(DateTime.parse(r.date)),
                  lines: [
                    ValueLine('Qoldiq', formatKg(r.remainingKg), strong: true),
                    ValueLine('Olingan', formatKg(r.weightKg)),
                    if (!hidePrice)
                      ValueLine(
                        '1 kg narxi',
                        formatMoney(r.pricePerKg, r.currency),
                      ),
                  ],
                  onTap: locked ? null : () => _open(r),
                  onLongPress: locked
                      ? null
                      : () => showActionsSheet(
                          context,
                          title: r.name,
                          actions: [
                            LongPressAction(
                              label: l.commonEdit,
                              icon: Icons.edit_outlined,
                              onTap: () => _open(r),
                            ),
                            LongPressAction(
                              label: l.commonDelete,
                              icon: Icons.delete_outline,
                              destructive: true,
                              onTap: () => _delete(r),
                            ),
                          ],
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class RawMaterialFormScreen extends ConsumerStatefulWidget {
  const RawMaterialFormScreen({super.key, this.item});

  final RawMaterial? item;

  @override
  ConsumerState<RawMaterialFormScreen> createState() =>
      _RawMaterialFormScreenState();
}

class _RawMaterialFormScreenState extends ConsumerState<RawMaterialFormScreen>
    with SaveFormMixin {
  late final _name = TextEditingController(text: widget.item?.name);
  late final _color = TextEditingController(text: widget.item?.color);
  late final _kg = TextEditingController(
    text: widget.item == null
        ? ''
        : formatDecimal(widget.item!.weightKg).replaceAll(' ', ''),
  );
  late final _price = TextEditingController(
    text: widget.item == null
        ? ''
        : formatDecimal(widget.item!.pricePerKg).replaceAll(' ', ''),
  );
  late final _note = TextEditingController(text: widget.item?.note);
  // Mato ko'pincha dollarda keladi.
  late Currency _currency = widget.item == null
      ? Currency.usd
      : Currency.parse(widget.item!.currency);
  late DateTime _date = widget.item == null
      ? today()
      : DateTime.parse(widget.item!.date);
  int? _filialPick;

  @override
  void dispose() {
    _name.dispose();
    _color.dispose();
    _kg.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(rawMaterialsRepositoryProvider);
    final body = {
      'name': _name.text.trim(),
      'color': _color.text.trim().isEmpty ? null : _color.text.trim(),
      'weight_kg': parseDecimal(_kg.text).toString(),
      'price_per_kg': parseDecimal(_price.text).toString(),
      'currency': _currency.api,
      'date': apiDate(_date),
      'note': _note.text.trim().isEmpty ? null : _note.text.trim(),
    };
    final ok = await runSave((key) async {
      if (widget.item == null) {
        final filial = ref.read(createFilialProvider) ?? _filialPick;
        await repo.create({...body, 'filial_id': filial}, key);
      } else {
        await repo.update(widget.item!.id, body);
      }
    });
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final kg = parseDecimal(_kg.text);
    final price = parseDecimal(_price.text);
    // Jami o'z valyutasida: so'mga o'girilmaydi.
    final Widget? preview = (kg != null && price != null)
        ? Text(
            '= ${formatMoney(kg * price, _currency.api)}',
            style: Theme.of(context).textTheme.titleSmall,
          )
        : null;
    return FormPage(
      title: widget.item == null ? l.rawNew : l.rawEdit,
      formKey: formKey,
      saving: saving,
      onSave: _save,
      children: [
        if (widget.item == null)
          FilialFormField(
            value: _filialPick,
            onChanged: (v) => setState(() => _filialPick = v),
            serverError: err('filial_id'),
          ),
        AppTextField(
          controller: _name,
          label: l.commonName,
          required: true,
          serverError: err('name'),
        ),
        // Rang shu yerda yoziladi: omborga o'zi shu rang bilan tushadi.
        ColorPickerField(
          controller: _color,
          label: l.commonColor,
          required: true,
          serverError: err('color'),
        ),
        AppTextField(
          controller: _kg,
          label: l.rawKg,
          required: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [decimalInput],
          onChanged: (_) => setState(() {}),
          serverError: err('weight_kg'),
          validator: (v) =>
              (parseDecimal(v ?? '') ?? Decimal.zero) <= Decimal.zero
              ? l.commonRequired
              : null,
        ),
        CurrencyToggle(
          value: _currency,
          onChanged: (c) => setState(() => _currency = c),
        ),
        AppTextField(
          controller: _price,
          label: l.rawPrice,
          required: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [decimalInput],
          onChanged: (_) => setState(() {}),
          serverError: err('price_per_kg'),
          validator: (v) =>
              (parseDecimal(v ?? '') ?? Decimal.zero) <= Decimal.zero
              ? l.commonRequired
              : null,
        ),
        DateField(
          label: l.commonDate,
          value: _date,
          onChanged: (d) => setState(() => _date = d),
          serverError: err('date'),
        ),
        if (preview != null)
          Padding(padding: const EdgeInsets.only(bottom: 14), child: preview),
        AppTextField(
          controller: _note,
          label: l.commonNote,
          maxLines: 2,
          serverError: err('note'),
        ),
      ],
    );
  }
}
