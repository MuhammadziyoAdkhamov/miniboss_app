import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../data/model_prices_repository.dart';
import '../domain/model_prices.dart';
import 'model_prices_editor.dart';
import '../../../l10n/app_localizations.dart';
import '../../moliya/data/cost_repository.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../data/model_details_repository.dart';
import 'model_photo.dart';
import '../../../core/theme/tokens.dart';

bool _isBoss(WidgetRef ref) => switch (ref.read(authProvider)) {
  AuthLoggedIn(:final user) => user.role == Role.bos,
  _ => false,
};

class ModelsScreen extends ConsumerStatefulWidget {
  const ModelsScreen({super.key});

  @override
  ConsumerState<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends ConsumerState<ModelsScreen> {
  int _branch = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider);
    final boss = _isBoss(ref);
    final auth = ref.watch(authProvider);
    final allBranches =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final manyBranches = allBranches && branches.length > 1;
    // Model kodi faqat bosga (serverda) keladi — model formasidagi kabi.
    final details = boss && ref.watch(apiModeProvider)
        ? ref.watch(modelDetailsProvider).value ?? const <int, ModelDetails>{}
        : const <int, ModelDetails>{};

    // Qator izohi: kod · filial · narx (bori ko'rinadi).
    String? subtitle(CatalogItem m) {
      final parts = [
        if (details[m.id]?.code case final c? when c.trim().isNotEmpty)
          '${l.modelCode}: ${c.trim()}',
        if (manyBranches)
          m.branchId == null
              ? l.allBranches
              : branchName(context, m.branchId!, branches),
        if (boss && m.rate != null) l.pieceRate(fmtNum(m.rate)),
      ];
      // Qism ichida qator bo'linmaydi ("12 000 so'm" yaxlit), faqat " · " da.
      return parts.isEmpty
          ? null
          : parts.map((t) => t.replaceAll(' ', '\u00A0')).join(' · ');
    }

    return AppShell(
      title: l.models,
      activePath: Routes.models,
      fab: FloatingActionButton.extended(
        onPressed: () => openModelForm(context, ref),
        icon: const Icon(CupertinoIcons.plus),
        label: Text(l.addModel),
      ),
      child: AsyncValueView(
        value: catalog,
        onRetry: () => ref.invalidate(catalogProvider),
        builder: (c) {
          final models = _branch == 0
              ? c.models
              : c.models
                    .where((m) => m.branchId == null || m.branchId == _branch)
                    .toList();
          return PageList(
            withFab: true,
            children: [
              if (manyBranches)
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.allBranches),
                    for (final b in branches)
                      Choice(b.id, branchName(context, b.id, branches)),
                  ],
                  value: _branch,
                  onChanged: (v) => setState(() => _branch = v),
                ),
              if (models.isEmpty)
                // Qo'shish tugmasi — pastdagi FAB (takror tugma yo'q).
                const EmptyState(icon: CupertinoIcons.square_stack_3d_up)
              else
                GroupSection(
                  children: [
                    for (final model in models)
                      _ModelRow(
                        model: model,
                        subtitle: subtitle(model),
                        onTap: () => openModelForm(context, ref, model: model),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Model qatori: rasm (yo'q bo'lsa — kulrang belgi), nomi, izoh va ›.
/// Bosish va bosib turish — tahrirlash oynasi; rasm bosilsa kattalashadi.
class _ModelRow extends StatelessWidget {
  const _ModelRow({
    required this.model,
    required this.subtitle,
    required this.onTap,
  });
  final CatalogItem model;
  final String? subtitle;
  final VoidCallback onTap;

  static const double _thumb = 56;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return InkWell(
      onTap: onTap,
      onLongPress: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _thumb + AppSpace.xl),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.md,
            AppSpace.md,
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: _thumb,
                child: model.photo != null
                    ? ModelPhoto(modelId: model.id, height: _thumb)
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.fill,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(
                          CupertinoIcons.photo,
                          size: AppIcon.md,
                          color: p.chevron,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(model.name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFont.title,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.xxs),
                        child: Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFont.label,
                            color: p.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Icon(
                CupertinoIcons.chevron_forward,
                size: AppIcon.sm,
                color: p.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Model qo'shish / tahrirlash / o'chirish. Narx faqat bosga ko'rinadi.
Future<void> openModelForm(
  BuildContext context,
  WidgetRef ref, {
  CatalogItem? model,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _ModelForm(
      model: model,
      editRate: _isBoss(ref) && !ref.read(apiModeProvider),
    ),
  );
  if (saved == true && context.mounted) context.toast(context.l10n.saved);
}

class _ModelForm extends ConsumerStatefulWidget {
  const _ModelForm({this.model, required this.editRate});
  final CatalogItem? model;

  /// Demo rejimidagi bos: modelga bitta "1 dona narx" (server narxlari yo'q).
  final bool editRate;

  @override
  ConsumerState<_ModelForm> createState() => _ModelFormState();
}

class _ModelFormState extends ConsumerState<_ModelForm> {
  late final _name = TextEditingController(text: widget.model?.name);
  late final _rate = TextEditingController(
    text: widget.model?.rate == null ? '' : '${widget.model!.rate}',
  );
  bool _busy = false;
  String? _newPhoto;

  // Bos (serverda): kod, tarkib, nastel; bosqich narxlari, qo'shimcha xizmat
  // va DTF — [_prices] da.
  final _code = TextEditingController();
  final _nastelKg = TextEditingController();
  final _nastelPcs = TextEditingController();
  int? _nastelFabric;
  final _prices = ModelPricesDraft();

  /// Komplekt qismlari (mahsulot turi id). Tahrirda serverdan kelguncha null
  /// — saqlashda o'zgartirilmaydi.
  late Set<int>? _tarkib = widget.model == null ? <int>{} : null;
  Set<int>? _loadedTarkib;

  /// Yangi model yaratilib, narx saqlanmay qolsa: qayta bosilganda yana
  /// yaratilmaydi, shu model yangilanadi.
  int? _createdId;

  int? get _modelId => widget.model?.id ?? _createdId;

  bool get _bossApi => _isBoss(ref) && ref.read(apiModeProvider);

  @override
  void initState() {
    super.initState();
    final id = widget.model?.id;
    if (id == null || !_bossApi) return;
    ref.read(modelDetailsProvider.future).then((all) {
      final d = all[id];
      if (d == null || !mounted) return;
      setState(() {
        _code.text = d.code ?? '';
        _tarkib = {...?d.tarkib};
        _loadedTarkib = {...?d.tarkib};
        _nastelKg.text = d.nastelKg?.toString() ?? '';
        _nastelPcs.text = d.nastelPcs?.toString() ?? '';
        _nastelFabric = d.nastelFabricId;
      });
    }, onError: (_) {});
    // Narxlar bir marta formaga yuklanadi (keyin foydalanuvchi o'zgartiradi).
    ref.listenManual(modelPricesProvider(id), (_, next) {
      if (next.hasValue && _prices.loaded == null) _prices.load(next.value!);
    }, fireImmediately: true);
  }

  ModelDetails _details(AppL10n l) {
    final v = _prices.value(defaultExtraName: l.extraService);
    return ModelDetails(
      code: _code.text,
      tarkib: _tarkib?.toList(),
      extraName: v.extra > Decimal.zero ? v.extraName : null,
      extraPrice: v.extra,
      nastelKg: parseMoney(_nastelKg.text),
      nastelPcs: int.tryParse(_nastelPcs.text.replaceAll(' ', '')),
      nastelFabricId: _nastelFabric,
    );
  }

  /// Filial (0 — hamma filialga umumiy). Filialga biriktirilgan foydalanuvchi
  /// uchun tanlanmaydi: server o'z filialini qo'yadi.
  late int _branch = widget.model?.branchId ?? 0;

  int? get _ownBranch => switch (ref.read(authProvider)) {
    AuthLoggedIn(:final user) => user.branch,
    _ => null,
  };

  bool get _canPickBranch =>
      ref.read(apiModeProvider) &&
      switch (ref.read(authProvider)) {
        AuthLoggedIn(:final user) =>
          user.role == Role.bos || user.role == Role.admin,
        _ => false,
      };

  /// Model filialida bo'limi bor bosqichlar (narx faqat ularga yoziladi).
  /// Bo'limlar hali kelmagan bo'lsa — hammasi (server o'zi tekshiradi).
  Set<String> get _allowedStages {
    final deps = ref.read(departmentsProvider).value ?? const <Department>[];
    if (deps.isEmpty) return priceStages.toSet();
    final branch = _canPickBranch
        ? (_branch == 0 ? null : _branch)
        : widget.model?.branchId ?? _ownBranch;
    return stagesWithDepartments(deps, branch);
  }

  @override
  void dispose() {
    _name.dispose();
    _rate.dispose();
    _code.dispose();
    _nastelKg.dispose();
    _nastelPcs.dispose();
    _prices.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final bossApi = _bossApi;
    if (bossApi) {
      if (_prices.hasInvalid) {
        context.toastError(ApiException(status: 400, detail: l.invalidAmount));
        return;
      }
      // Server komplekt narxini qismlarga bo'ladi: tarkibsiz narx yozilmaydi.
      if (_prices.hasStagePrice && (_tarkib?.isEmpty ?? false)) {
        context.toastError(ApiException(status: 400, detail: l.tarkibRequired));
        return;
      }
    }
    setState(() => _busy = true);
    try {
      final rate = widget.editRate
          ? parseMoney(_rate.text)
          : widget.model?.rate;
      final repo = ref.read(catalogRepositoryProvider);
      final id = await repo.saveModel(
        CatalogItem(
          _modelId ?? 0,
          _name.text.trim(),
          color: widget.model?.color,
          rate: rate,
          // Filial boshqaruvchisining yangi modeli — o'z filialiga (server
          // o'zi qo'ymaydi). Tahrirda null — filial o'zgarmaydi.
          branchId: _canPickBranch
              ? (_branch != 0 ? _branch : null)
              : _modelId == null
              ? _ownBranch
              : null,
        ),
      );
      if (widget.model == null && id != 0) _createdId = id;
      if (bossApi && id != 0) {
        // 1) Kod, tarkib, qo'shimcha xizmat, nastel (PUT /modellar/{id}).
        await saveModelDetails(ref, id, _details(l));
        ref.invalidate(modelCostsProvider);
        // 2) Bosqich narxlari (PUT /modellar/{id}/narxlar) — o'zgargan
        // bo'lsa yoki tarkib o'zgargan bo'lsa (server qismlarga qayta
        // bo'ladi).
        final value = _prices.value(defaultExtraName: l.extraService);
        final body = value.toPutJson(
          date: tashkentToday(),
          allowed: _allowedStages,
        );
        final tarkibChanged =
            _tarkib != null &&
            !(_loadedTarkib?.containsAll(_tarkib!) == true &&
                _tarkib!.containsAll(_loadedTarkib!));
        final loaded = _prices.loaded;
        if (body != null &&
            (loaded == null || !value.sameAs(loaded) || tarkibChanged)) {
          await saveModelPrices(ref, id, body);
          _prices.loaded = value;
        }
        _loadedTarkib = _tarkib == null ? null : {..._tarkib!};
      }
      if (_newPhoto != null && id != 0) {
        try {
          await repo.setModelPhoto(id, _newPhoto!);
          _newPhoto = null;
        } catch (e) {
          if (mounted) context.toastError(e);
        }
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      // Oyna yopilmaydi: xatoni tuzatib, qayta saqlash mumkin.
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    if (!await confirmDialog(
      context,
      l.deleteModelQuestion,
      confirmLabel: l.delete,
    )) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(catalogRepositoryProvider).deleteModel(widget.model!.id);
      if (!mounted) return;
      Navigator.pop(context, false);
      context.toast(l.deleted);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Bos (serverda): tarkib, bosqich narxlari, qo'shimcha xizmat, nastel va
  /// pastda jami karta.
  List<Widget> _bossFields(AppL10n l, CatalogItem? m) {
    const dec = TextInputType.numberWithOptions(decimal: true);
    final fabrics = ref.watch(fabricsProvider).value ?? const <Fabric>[];
    final types = ref.watch(catalogProvider).value?.types ?? const [];
    // Ko'rinadigan bosqichlar: filialda bo'limi borlari va narxi borlari.
    ref.watch(departmentsProvider);
    final allowed = _allowedStages;
    final stages = [
      for (final s in priceStages)
        if (allowed.contains(s) ||
            _prices.base[s]!.text.trim().isNotEmpty ||
            _prices.dtf.any((d) => d.stage == s))
          s,
    ];
    final id = m?.id;
    final pricesAsync = id == null ? null : ref.watch(modelPricesProvider(id));
    final cost = id == null ? null : ref.watch(modelCostsProvider).value?[id];
    final material = cost?.material == null || cost!.partCount == 0
        ? null
        : cost.material! * Decimal.fromInt(cost.partCount);
    return [
      _FormHeader(l.komplektParts),
      _FieldsCard(
        children: [
          if (_tarkib == null)
            const LoadingState()
          else
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final t in types)
                  FilterChip(
                    label: Text(
                      context.tr(t.name),
                      style: const TextStyle(fontSize: AppFont.body),
                    ),
                    selected: _tarkib!.contains(t.id),
                    onSelected: (on) => setState(
                      () => on ? _tarkib!.add(t.id) : _tarkib!.remove(t.id),
                    ),
                  ),
              ],
            ),
        ],
      ),
      _FormHeader(l.stagePricesTitle),
      // Tahrirda narxlar serverdan kelguncha (yoki xato bo'lsa) maydon
      // ko'rsatilmaydi — bo'sh forma eski narxni ustidan yozmasin.
      if (pricesAsync != null && !pricesAsync.hasValue)
        AsyncValueView(
          value: pricesAsync,
          onRetry: () => ref.invalidate(modelPricesProvider(id!)),
          builder: (_) => const LoadingState(),
        )
      else
        ModelPricesEditor(draft: _prices, stages: stages),
      _FormHeader(l.nastelSection),
      _FieldsCard(
        children: [
          TextField(
            controller: _nastelKg,
            keyboardType: dec,
            decoration: InputDecoration(labelText: l.nastelKg),
          ),
          TextField(
            controller: _nastelPcs,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.nastelPcs),
          ),
          DropdownButtonFormField<int?>(
            key: ValueKey(_nastelFabric),
            initialValue: fabrics.any((f) => f.id == _nastelFabric)
                ? _nastelFabric
                : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.nastelFabric),
            items: [
              DropdownMenuItem<int?>(value: null, child: Text(l.notSelected)),
              for (final f in fabrics)
                DropdownMenuItem<int?>(
                  value: f.id,
                  child: Text(
                    context.tr(f.name),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _nastelFabric = v),
          ),
          _Hint(l.nastelHint),
        ],
      ),
      // Jami: ish haqi (komplekt), DTF, mato va tannarx — yozilgan zahoti.
      _FormHeader(l.costPriceSet),
      ModelPriceSummary(
        draft: _prices,
        material: material,
        stages: stages,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = widget.model;
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final bossApi = _bossApi;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                0,
                AppSpace.xl,
                AppSpace.sm,
              ),
              child: Text(
                m == null ? l.addModel : context.tr(m.name),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  0,
                  AppSpace.lg,
                  AppSpace.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tartib: rasm, kod, nomi, tarkib, bosqich narxlari.
                    _FormHeader(l.modelPhoto, first: true),
                    if (m != null)
                      ModelPhoto(modelId: m.id, editable: true)
                    else
                      NewModelPhotoPicker(
                        path: _newPhoto,
                        onPicked: (p) => setState(() => _newPhoto = p),
                      ),
                    _FormHeader(l.model),
                    _FieldsCard(
                      children: [
                        if (bossApi)
                          TextField(
                            controller: _code,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(labelText: l.modelCode),
                          ),
                        TextField(
                          controller: _name,
                          autofocus: m == null,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: l.modelCodeOrName,
                            hintText: l.modelCodeHint,
                          ),
                        ),
                      ],
                    ),
                    if (_canPickBranch) ...[
                      _FormHeader(l.branchLabel),
                      _FieldsCard(
                        children: [
                          ChoiceGroup<int>(
                            choices: [
                              Choice(0, l.allBranches),
                              for (final b in branches)
                                Choice(
                                  b.id,
                                  branchName(context, b.id, branches),
                                ),
                            ],
                            value: _branch,
                            onChanged: (v) => setState(() => _branch = v),
                          ),
                        ],
                      ),
                    ],
                    // Demo rejimi: serverdagi bosqich narxlari yo'q — modelga
                    // bitta 1 dona narx (ish haqi shundan hisoblanadi).
                    if (widget.editRate) ...[
                      _FormHeader(l.pieceRates),
                      _FieldsCard(
                        children: [
                          TextField(
                            controller: _rate,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: l.unitPrice,
                              suffixText: l.som,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (bossApi) ..._bossFields(l, m),
                    // Model hamma filialga umumiy: o'chirish faqat bos va adminda.
                    if (m != null && _canPickBranch) ...[
                      const SizedBox(height: AppSpace.xl),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.appPalette.danger,
                          side: BorderSide(color: context.appPalette.danger),
                        ),
                        onPressed: _busy ? null : _delete,
                        icon: const Icon(CupertinoIcons.delete),
                        label: Text(l.delete),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Saqlash doim pastda, klaviatura ustida — skrolsiz ko'rinadi.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.lg,
              ),
              child: AppButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                busy: _busy,
                onPressed: _name.text.trim().isEmpty ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Forma bo'limi sarlavhasi (iOS sozlamalaridagidek, kartaning ustida).
class _FormHeader extends StatelessWidget {
  const _FormHeader(this.text, {this.first = false});
  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpace.xs,
      first ? 0 : AppSpace.xl,
      AppSpace.xs,
      AppSpace.sm,
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppFont.bodyLarge,
        fontWeight: FontWeight.w700,
        color: context.appPalette.text,
      ),
    ),
  );
}

/// Oq karta ichida maydonlar ustma-ust (kichik telefonda ham sig'adi).
class _FieldsCard extends StatelessWidget {
  const _FieldsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpace.md),
          children[i],
        ],
      ],
    ),
  );
}

/// Maydon ostidagi tushuntirish (o'qiladigan o'lchamda).
class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(fontSize: AppFont.label, color: context.appPalette.muted),
  );
}
