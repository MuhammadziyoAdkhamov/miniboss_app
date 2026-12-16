import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_config.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/color_picker.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/stage_style.dart';
import '../../batches/data/batch_providers.dart';
import '../domain/garment_model.dart';
import 'part_prices_demo.dart';

/// Rasm manzili: server nisbiy yo'l bersa, server ildiziga qo'shiladi.
String? absoluteUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  final root = Uri.parse(kApiUrl).replace(path: '').toString();
  return '${root.endsWith('/') ? root.substring(0, root.length - 1) : root}'
      '${path.startsWith('/') ? '' : '/'}$path';
}

class ModelThumb extends StatelessWidget {
  const ModelThumb({super.key, required this.url, this.size = 52});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final u = absoluteUrl(url);
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: size,
        height: size,
        color: scheme.surfaceContainerHighest,
        child: u == null
            ? Icon(Icons.checkroom, color: scheme.outline)
            : Image.network(
                u,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    Icon(Icons.checkroom, color: scheme.outline),
              ),
      ),
    );
  }
}

/// Modellar (TZ 6.6).
class ModelsScreen extends ConsumerStatefulWidget {
  const ModelsScreen({super.key});

  @override
  ConsumerState<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends ConsumerState<ModelsScreen> {
  String _q = '';
  bool _active = true;

  Future<void> _open([GarmentModel? m]) async {
    final readOnly = ref.read(readOnlyProvider(AppSection.models));
    if (readOnly) return;
    final saved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => ModelFormScreen(model: m)));
    if (saved == true) {
      invalidateLists(ref);
      ref.invalidate(activeModelsProvider);
    }
  }

  Future<void> _delete(GarmentModel m) async {
    final l = AppL10n.of(context);
    if (!await confirmDelete(context, l.modelWhat(m.name))) return;
    if (!mounted) return;
    try {
      final res = await ref.read(modelsRepositoryProvider).delete(m.id);
      if (!mounted) return;
      final deactivated = res is Map && res['deactivated'] == true;
      showSnack(context, deactivated ? l.modelDeactivated : l.commonSaved);
      invalidateLists(ref);
      ref.invalidate(activeModelsProvider);
    } catch (e) {
      if (mounted) showFailure(context, e);
    }
  }

  void _actions(GarmentModel m) {
    final l = AppL10n.of(context);
    showActionsSheet(
      context,
      title: m.name,
      actions: [
        LongPressAction(
          label: l.commonEdit,
          icon: Icons.edit_outlined,
          onTap: () => _open(m),
        ),
        LongPressAction(
          label: l.commonDelete,
          icon: Icons.delete_outline,
          destructive: true,
          onTap: () => _delete(m),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final readOnly = ref.watch(readOnlyProvider(AppSection.models));
    return SectionScaffold(
      section: AppSection.models,
      title: l.sectionModels,
      showFilialPicker: false,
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
                l.modelActive,
                _active,
                () => setState(() => _active = true),
              ),
              FilterOption(
                l.modelInactive,
                !_active,
                () => setState(() => _active = false),
              ),
            ],
          ),
          Expanded(
            child: QueryList<GarmentModel>(
              query: PagedQuery('/models', {
                'q': _q,
                'is_active': _active,
              }, GarmentModel.fromJson),
              empty: EmptyState(
                text: l.modelEmpty,
                actionLabel: readOnly ? null : l.commonAdd,
                onAction: readOnly ? null : () => _open(),
              ),
              gridItemBuilder: (context, m) => _ModelCard(
                model: m,
                onTap: readOnly ? null : () => _open(m),
                onLongPress: readOnly ? null : () => _actions(m),
              ),
              itemBuilder: (context, m) => ListTile(
                minTileHeight: 72,
                leading: ModelThumb(url: m.thumbUrl ?? m.photoUrl),
                title: Text(m.color == null ? m.name : '${m.name}, ${m.color}'),
                subtitle: Text(
                  [
                    if (m.parts.isNotEmpty)
                      m.parts.map((p) => p.name).join(' + '),
                    l.modelUnitWage(formatSum(m.unitWage)),
                  ].join(' · '),
                ),
                onTap: readOnly ? null : () => _open(m),
                onLongPress: readOnly ? null : () => _actions(m),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Planshet/web uchun model katagi.
class _ModelCard extends StatelessWidget {
  const _ModelCard({required this.model, this.onTap, this.onLongPress});

  final GarmentModel model;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    final m = model;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) =>
                    ModelThumb(url: m.thumbUrl ?? m.photoUrl, size: c.maxWidth),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.color == null ? m.name : '${m.name}, ${m.color}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    l.modelUnitWage(formatSum(m.unitWage)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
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

class _StageRow {
  _StageRow(this.stage, ModelStage? s)
    : enabled = stage.alwaysOn || (s?.enabled ?? true),
      price = TextEditingController(
        text: s == null || s.priceUzs == 0 ? '' : '${s.priceUzs}',
      ),
      extra = TextEditingController(
        text: s == null || s.extraUzs == 0 ? '' : '${s.extraUzs}',
      );

  final Stage stage;
  bool enabled;
  final TextEditingController price;
  final TextEditingController extra;

  int get priceValue => parseIntInput(price.text) ?? 0;
  int get extraValue => parseIntInput(extra.text) ?? 0;
}

/// Model formasi: rasm, nomi, rangi, qismlar (chip), 8 bosqich narxi.
class ModelFormScreen extends ConsumerStatefulWidget {
  const ModelFormScreen({super.key, this.model});

  final GarmentModel? model;

  @override
  ConsumerState<ModelFormScreen> createState() => _ModelFormScreenState();
}

class _ModelFormScreenState extends ConsumerState<ModelFormScreen>
    with SaveFormMixin {
  late final _name = TextEditingController(text: widget.model?.name);
  late final _color = TextEditingController(text: widget.model?.color);
  late final _dtf = TextEditingController(
    text: (widget.model?.dtfPriceUzs ?? 0) == 0
        ? ''
        : '${widget.model!.dtfPriceUzs}',
  );
  final _partCtrl = TextEditingController();
  late final List<String> _parts = [
    for (final p in widget.model?.parts ?? const <ModelPart>[]) p.name,
  ];
  late final _rows = [
    for (final s in Stage.values) _StageRow(s, widget.model?.stageOf(s)),
  ];
  late bool _active = widget.model?.isActive ?? true;
  Uint8List? _photo;
  bool _edited = false;
  bool _checking = false;

  @override
  void dispose() {
    _name.dispose();
    _color.dispose();
    _dtf.dispose();
    _partCtrl.dispose();
    for (final r in _rows) {
      r.price.dispose();
      r.extra.dispose();
    }
    super.dispose();
  }

  int _rate(_StageRow r) {
    if (!r.enabled) return 0;
    var v = r.priceValue + r.extraValue;
    if (r.stage == Stage.bichuv) v += parseIntInput(_dtf.text) ?? 0;
    return v;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    var out = bytes;
    final decoded = img.decodeImage(bytes);
    if (decoded != null) {
      final resized = decoded.width > 1600 || decoded.height > 1600
          ? img.copyResize(
              decoded,
              width: decoded.width >= decoded.height ? 1600 : null,
              height: decoded.height > decoded.width ? 1600 : null,
            )
          : decoded;
      out = img.encodeJpg(resized, quality: 85);
    }
    setState(() {
      _photo = out;
      _edited = true;
    });
  }

  void _addPart() {
    final t = _partCtrl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _parts.add(t);
      _edited = true;
      _partCtrl.clear();
    });
  }

  /// Shu nomli model (faol yoki nofaol) bormi. Tahrirlashda nom
  /// o'zgarmagan bo'lsa tekshirilmaydi.
  Future<bool> _nameTaken() async {
    String norm(String s) => s.trim().toLowerCase();
    final name = norm(_name.text);
    final old = widget.model;
    if (old != null && norm(old.name) == name) return false;
    final page = await ref.read(modelsRepositoryProvider).list({
      'q': _name.text.trim(),
      'limit': 500,
    });
    return page.items.any((m) => m.id != old?.id && norm(m.name) == name);
  }

  /// 0 so'mlik bosqich haqida ogohlantiradi (to'smaydi).
  Future<bool> _confirmFreeStages() async {
    final free = [
      for (final r in _rows)
        if (r.enabled && _rate(r) == 0) r.stage.title,
    ];
    if (free.isEmpty) return true;
    return confirmAction(
      context,
      title: 'Tekshirib oling',
      body:
          "Narxi 0 so'm: ${free.join(', ')}. "
          "Bu bo'limlarda hodimga haq yozilmaydi.",
      confirmLabel: 'Baribir saqlash',
    );
  }

  /// Saqlashdan oldingi tekshiruvlar; `false` — saqlanmaydi.
  Future<bool> _canSave() async {
    if (fieldErrors.isNotEmpty) setState(() => fieldErrors = const {});
    if (!(formKey.currentState?.validate() ?? true)) return false;
    try {
      if (await _nameTaken()) {
        if (!mounted) return false;
        const text = 'Bu model avval yozilgan';
        setState(() => fieldErrors = const {'name': text});
        showSnack(context, text);
        return false;
      }
    } catch (e) {
      if (mounted) showFailure(context, e);
      return false;
    }
    if (!mounted) return false;
    return _confirmFreeStages();
  }

  Future<void> _save() async {
    if (saving || _checking) return;
    _checking = true;
    final go = await _canSave();
    _checking = false;
    if (!go || !mounted) return;
    final repo = ref.read(modelsRepositoryProvider);
    final dtf = parseIntInput(_dtf.text);
    final body = {
      'name': _name.text.trim(),
      'color': _color.text.trim().isEmpty ? null : _color.text.trim(),
      'dtf_price_uzs': dtf == null || dtf == 0 ? null : dtf,
      'is_active': _active,
      'parts': [
        for (var i = 0; i < _parts.length; i++) {'name': _parts[i], 'sort': i},
      ],
      'stages': [
        for (final r in _rows)
          {
            'stage': r.stage.api,
            'enabled': r.enabled,
            'price_uzs': r.priceValue,
            'extra_uzs': r.extraValue,
          },
      ],
    };
    final ok = await runSave((key) async {
      final m = widget.model == null
          ? await repo.create(body, key)
          : await repo.update(widget.model!.id, body);
      if (_photo != null) {
        await repo.uploadPhoto(m.id, _photo!);
      }
    }, codeToField: const {'MODEL_LOCKED': 'stages'});
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    final total = _rows.fold(0, (a, r) => a + _rate(r));
    return FormPage(
      title: widget.model == null ? l.modelNew : l.modelEdit,
      formKey: formKey,
      saving: saving,
      dirty: _edited,
      onSave: _save,
      children: [
        Row(
          children: [
            _photo != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      _photo!,
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                    ),
                  )
                : ModelThumb(
                    url: widget.model?.thumbUrl ?? widget.model?.photoUrl,
                    size: 88,
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(l.modelCamera),
                    onPressed: () => _pickPhoto(ImageSource.camera),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l.modelGallery),
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _name,
          label: l.commonName,
          required: true,
          serverError: err('name'),
        ),
        MultiColorTile(
          controller: _color,
          label: l.commonColor,
          serverError: err('color'),
        ),
        Text(l.modelParts, style: theme.textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (var i = 0; i < _parts.length; i++)
              InputChip(
                label: Text(_parts[i]),
                onDeleted: () => setState(() {
                  _parts.removeAt(i);
                  _edited = true;
                }),
              ),
          ],
        ),
        const SizedBox(height: 6),
        AppTextField(
          controller: _partCtrl,
          label: l.modelAddPart,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _addPart(),
          suffix: IconButton(
            tooltip: l.commonAdd,
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _addPart,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(l.modelStages, style: theme.textTheme.titleMedium),
            ),
            TextButton(
              onPressed: () async {
                final v = await _askNumber(context, l.modelExtraAll);
                if (v == null) return;
                setState(() {
                  for (final r in _rows) {
                    if (r.enabled) r.extra.text = v == 0 ? '' : '$v';
                  }
                });
              },
              child: Text(l.modelExtraAll),
            ),
          ],
        ),
        if (err('stages') != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              err('stages')!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        for (final r in _rows)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Column(
                children: [
                  Row(
                    children: [
                      StageBadge(r.stage, size: 32, enabled: r.enabled),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          r.stage.title,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (!r.enabled)
                        Text(
                          l.stageSkipped,
                          style: const TextStyle(color: kSkippedStageColor),
                        ),
                      Switch(
                        value: r.enabled,
                        onChanged: r.stage.alwaysOn
                            ? null
                            : (v) => setState(() {
                                r.enabled = v;
                                _edited = true;
                              }),
                      ),
                    ],
                  ),
                  if (r.enabled) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: r.price,
                            label: l.modelPrice,
                            keyboardType: TextInputType.number,
                            inputFormatters: [digitsOnly],
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: AppTextField(
                            controller: r.extra,
                            label: l.modelExtra,
                            keyboardType: TextInputType.number,
                            inputFormatters: [digitsOnly],
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    if (r.stage == Stage.bichuv)
                      AppTextField(
                        controller: _dtf,
                        label: l.modelDtf,
                        keyboardType: TextInputType.number,
                        inputFormatters: [digitsOnly],
                        onChanged: (_) => setState(() {}),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${[groupDigits(r.priceValue), if (r.extraValue > 0) groupDigits(r.extraValue), if (r.stage == Stage.bichuv && (parseIntInput(_dtf.text) ?? 0) > 0) groupDigits(parseIntInput(_dtf.text)!)].join(' + ')} = ${groupDigits(_rate(r))}',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        Card(
          child: ListTile(
            title: Text(l.modelUnitTotal),
            trailing: Text(
              formatSum(total),
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
        if (widget.model != null)
          Card(
            child: ListTile(
              minTileHeight: 56,
              leading: const Icon(Icons.grid_on_outlined),
              title: const Text(
                'Qism narxlari',
                style: TextStyle(fontSize: 16),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PartPricesDemoScreen(model: widget.model!),
                ),
              ),
            ),
          ),
        if (widget.model != null)
          SwitchListTile(
            title: Text(l.modelActive),
            value: _active,
            onChanged: (v) => setState(() {
              _active = v;
              _edited = true;
            }),
          ),
      ],
    );
  }
}

Future<int?> _askNumber(BuildContext context, String title) async {
  final l = AppL10n.of(context);
  final ctrl = TextEditingController();
  final text = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [digitsOnly],
        style: const TextStyle(fontSize: 18),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text),
          child: Text(l.commonSave),
        ),
      ],
    ),
  );
  return text == null ? null : (parseIntInput(text) ?? 0);
}
