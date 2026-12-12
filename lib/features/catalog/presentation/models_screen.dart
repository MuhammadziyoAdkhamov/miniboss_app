import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../moliya/presentation/model_cost_card.dart';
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
import '../data/piece_rate_repository.dart';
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
    return AppShell(
      title: l.models,
      activePath: Routes.models,
      fab: FloatingActionButton.extended(
        onPressed: () => openModelForm(context, ref),
        icon: const Icon(CupertinoIcons.plus),
        label: Text(l.model),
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
              if (allBranches && branches.length > 1)
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.allBranches),
                    for (final b in branches)
                      Choice(b.id, branchName(context, b.id, branches)),
                  ],
                  value: _branch,
                  onChanged: (v) => setState(() => _branch = v),
                ),
              if (models.isEmpty) const EmptyState(),
              for (final model in models)
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.lg,
                  ),
                  onTap: () => openModelForm(context, ref, model: model),
                  onLongPress: () => openModelForm(context, ref, model: model),
                  child: Row(
                    children: [
                      if (model.photo != null) ...[
                        SizedBox(
                          width: 56,
                          child: ModelPhoto(modelId: model.id, height: 56),
                        ),
                        const SizedBox(width: AppSpace.lg),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr(model.name),
                              style: const TextStyle(
                                fontSize: AppFont.bodyLarge,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (boss && model.rate != null)
                              Text(
                                l.pieceRate(fmtNum(model.rate)),
                                style: TextStyle(
                                  color: context.appPalette.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        CupertinoIcons.pencil,
                        color: context.appPalette.chevron,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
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

  // Bos: kod, qo'shimcha xizmat, nastel (serverdagi tannarx hisobi uchun).
  final _code = TextEditingController();
  final _extraName = TextEditingController();
  final _extraPrice = TextEditingController();
  final _nastelKg = TextEditingController();
  final _nastelPcs = TextEditingController();
  int? _nastelFabric;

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
        _extraName.text = d.extraName ?? '';
        final p = d.extraPrice;
        _extraPrice.text = p == null || p == Decimal.zero ? '' : '$p';
        _nastelKg.text = d.nastelKg?.toString() ?? '';
        _nastelPcs.text = d.nastelPcs?.toString() ?? '';
        _nastelFabric = d.nastelFabricId;
      });
    }, onError: (_) {});
  }

  static Decimal? _num(TextEditingController c) =>
      Decimal.tryParse(c.text.replaceAll(' ', '').replaceAll(',', '.'));

  ModelDetails _details() => ModelDetails(
    code: _code.text,
    extraName: _extraName.text,
    extraPrice: _num(_extraPrice),
    nastelKg: _num(_nastelKg),
    nastelPcs: int.tryParse(_nastelPcs.text.replaceAll(' ', '')),
    nastelFabricId: _nastelFabric,
  );

  /// Filial (0 — hamma filialga umumiy). Filialga biriktirilgan foydalanuvchi
  /// uchun tanlanmaydi: server o'z filialini qo'yadi.
  late int _branch = widget.model?.branchId ?? 0;

  /// Yangi modelda narx — bir komplekt uchun jami ish haqi.
  bool get _priceNew =>
      widget.model == null && _isBoss(ref) && ref.read(apiModeProvider);

  bool get _showPrice => widget.editRate || _priceNew;

  Future<void> _applyPrice(int modelId, int price) async {
    final allDepartments =
        ref.read(departmentsProvider).value ?? const <Department>[];
    final types = ref.read(catalogProvider).value?.types ?? const [];
    await setModelSetPrice(
      ref,
      modelId: modelId,
      amount: price,
      typeIds: [for (final type in types) type.id],
      departments: allDepartments,
      selectedBranchId: _branch,
      departmentsNeedBranch: context.l10n.departmentsNeedBranch,
      noPriceTargets: context.l10n.noPriceTargets,
    );
  }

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

  @override
  void dispose() {
    _name.dispose();
    _rate.dispose();
    _code.dispose();
    _extraName.dispose();
    _extraPrice.dispose();
    _nastelKg.dispose();
    _nastelPcs.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final setPrice = _priceNew
          ? int.tryParse(_rate.text.replaceAll(' ', ''))
          : null;
      if (_priceNew && _rate.text.trim().isNotEmpty) {
        if (setPrice == null || setPrice <= 0) {
          throw ApiException(
            status: 400,
            detail: context.l10n.priceMustBePositive,
          );
        }
        distributeSetPrice(
          amount: setPrice,
          typeIds: [
            for (final type
                in ref.read(catalogProvider).value?.types ?? const [])
              type.id,
          ],
          departments:
              ref.read(departmentsProvider).value ?? const <Department>[],
          selectedBranchId: _branch,
          departmentsNeedBranch: context.l10n.departmentsNeedBranch,
          noPriceTargets: context.l10n.noPriceTargets,
        );
      }
      final rate = widget.editRate
          ? Decimal.tryParse(
              _rate.text.replaceAll(' ', '').replaceAll(',', '.'),
            )
          : widget.model?.rate;
      final repo = ref.read(catalogRepositoryProvider);
      final id = await repo.saveModel(
        CatalogItem(
          widget.model?.id ?? 0,
          _name.text.trim(),
          color: widget.model?.color,
          rate: rate,
          // Filial boshqaruvchisining yangi modeli — o'z filialiga (server
          // o'zi qo'ymaydi). Tahrirda null — filial o'zgarmaydi.
          branchId: _canPickBranch
              ? (_branch != 0 ? _branch : null)
              : widget.model == null
              ? _ownBranch
              : null,
        ),
      );
      if (_priceNew && id != 0 && setPrice != null) {
        try {
          await _applyPrice(id, setPrice);
        } catch (e) {
          if (mounted) {
            context.toastError(e);
            Navigator.pop(context, false);
          }
          return;
        }
      }
      if (_bossApi && id != 0) {
        try {
          await saveModelDetails(ref, id, _details());
          ref.invalidate(modelCostsProvider);
        } catch (e) {
          if (mounted) context.toastError(e);
          return;
        }
      }
      if (_newPhoto != null && id != 0) {
        try {
          await repo.setModelPhoto(id, _newPhoto!);
        } catch (e) {
          if (mounted) context.toastError(e);
        }
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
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

  List<Widget> _bossFields(AppL10n l) {
    const dec = TextInputType.numberWithOptions(decimal: true);
    final fabrics = ref.watch(fabricsProvider).value ?? const <Fabric>[];
    return [
      const SizedBox(height: AppSpace.lg),
      TextField(
        controller: _code,
        decoration: InputDecoration(labelText: l.modelCode),
      ),
      const SizedBox(height: AppSpace.md),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: _extraName,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.extraService),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            flex: 2,
            child: TextField(
              controller: _extraPrice,
              keyboardType: dec,
              decoration: InputDecoration(
                labelText: l.extraServicePrice,
                suffixText: l.som,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpace.md),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: _nastelKg,
              keyboardType: dec,
              decoration: InputDecoration(labelText: l.nastelKg),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: TextField(
              controller: _nastelPcs,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.nastelPcs),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpace.md),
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
              child: Text(context.tr(f.name), overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) => setState(() => _nastelFabric = v),
      ),
      Padding(
        padding: const EdgeInsets.only(top: AppSpace.sm),
        child: Text(
          l.nastelHint,
          style: TextStyle(
            fontSize: AppFont.caption,
            color: context.appPalette.muted,
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = widget.model;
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                m == null ? l.addModel : context.tr(m.name),
                style: const TextStyle(
                  fontSize: AppFont.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              if (m != null)
                ModelPhoto(modelId: m.id, editable: true)
              else
                NewModelPhotoPicker(
                  path: _newPhoto,
                  onPicked: (p) => setState(() => _newPhoto = p),
                ),
              const SizedBox(height: AppSpace.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _name,
                      autofocus: m == null,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l.modelCodeOrName,
                        hintText: l.modelCodeHint,
                      ),
                    ),
                  ),
                  if (_showPrice) ...[
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _rate,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: _priceNew ? l.setPrice : l.unitPrice,
                          suffixText: l.som,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (_priceNew)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.sm),
                  child: Text(
                    l.setPriceHint,
                    style: TextStyle(
                      fontSize: AppFont.caption,
                      color: context.appPalette.muted,
                    ),
                  ),
                ),
              if (_canPickBranch) ...[
                const SizedBox(height: AppSpace.lg),
                Text(
                  l.branchLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.md),
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.allBranches),
                    for (final b
                        in ref.watch(branchesProvider).value ??
                            const <Branch>[])
                      Choice(
                        b.id,
                        branchName(
                          context,
                          b.id,
                          ref.watch(branchesProvider).value,
                        ),
                      ),
                  ],
                  value: _branch,
                  onChanged: (v) => setState(() => _branch = v),
                ),
              ],
              if (m != null &&
                  ref.read(apiModeProvider) &&
                  (ref.watch(ratesAllowedProvider).value ?? false)) ...[
                const SizedBox(height: AppSpace.md),
                OutlinedButton.icon(
                  onPressed: () => showPieceRates(context, m),
                  icon: const Icon(CupertinoIcons.money_dollar_circle),
                  label: Text(l.pieceRates),
                ),
              ],
              if (_bossApi) ..._bossFields(l),
              // Bos: tannarx avtomatik (mato + ish haqi + umumiy xarajat).
              if (m != null && _isBoss(ref) && ref.read(apiModeProvider)) ...[
                const SizedBox(height: AppSpace.lg),
                ModelCostCard(modelId: m.id),
              ],
              const SizedBox(height: AppSpace.lg),
              AppButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                busy: _busy,
                onPressed: _name.text.trim().isEmpty ? null : _save,
              ),
              // Model hamma filialga umumiy: o'chirish faqat bos va adminda.
              if (m != null && _canPickBranch) ...[
                const SizedBox(height: AppSpace.md),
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
    );
  }
}

/// Bos: model uchun ishbay narxlar — har bo'lim va qism uchun alohida.
Future<void> showPieceRates(BuildContext context, CatalogItem model) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PieceRatesSheet(model: model),
    );

class _PieceRatesSheet extends ConsumerWidget {
  const _PieceRatesSheet({required this.model});
  final CatalogItem model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final rates = ref.watch(pieceRatesProvider(model.id));
    final allDepartments =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final depts = allDepartments
        .where(
          (d) =>
              model.branchId == null ||
              d.branchId == null ||
              d.branchId == model.branchId,
        )
        .toList();
    final types = ref.watch(catalogProvider).value?.types ?? const [];

    Future<void> edit(int typeId, int deptId, Decimal? old) async {
      final v = await askNumber(
        context,
        title: l.unitPrice,
        initial: old?.toBigInt().toInt() ?? 0,
      );
      if (v == null || !context.mounted) return;
      try {
        await setPieceRate(
          ref,
          modelId: model.id,
          typeId: typeId,
          departmentId: deptId,
          price: v,
        );
        if (context.mounted) context.toast(l.saved);
      } catch (e) {
        if (context.mounted) context.toastError(e);
      }
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => AsyncValueView(
        value: rates,
        onRetry: () => ref.invalidate(pieceRatesProvider(model.id)),
        builder: (list) {
          // Qism narxi hamma bo'limda bir xil bo'lsa — o'sha; [mixed] — har xil.
          ({Decimal? price, bool mixed}) common(int typeId) {
            final ps = {
              for (final d in depts)
                list
                    .where((x) => x.departmentId == d.id && x.typeId == typeId)
                    .firstOrNull
                    ?.price,
            };
            return ps.length == 1
                ? (price: ps.first, mixed: false)
                : (price: null, mixed: true);
          }

          // Qismga bitta narx — filialning hamma bo'limiga yoziladi (eski narx
          // serverda tarix bo'lib qoladi).
          Future<void> editPart(int typeId, String name, Decimal? old) async {
            final v = await askNumber(
              context,
              title: l.partPriceAll(name),
              initial: old?.toBigInt().toInt() ?? 0,
            );
            if (v == null || !context.mounted) return;
            try {
              await Future.wait([
                for (final d in depts)
                  setPieceRate(
                    ref,
                    modelId: model.id,
                    typeId: typeId,
                    departmentId: d.id,
                    price: v,
                  ),
              ]);
              if (context.mounted) context.toast(l.saved);
            } catch (e) {
              if (context.mounted) context.toastError(e);
            }
          }

          final setTotal = types.fold(
            Decimal.zero,
            (a, t) => a + (common(t.id).price ?? Decimal.zero),
          );

          return ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              0,
              AppSpace.lg,
              AppSpace.xl,
            ),
            children: [
              Text(
                '${l.pieceRates} · ${context.tr(model.name)}',
                style: const TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              GroupSection(
                title: l.partPrices,
                children: [
                  for (final t in types)
                    () {
                      final c = common(t.id);
                      return GroupRow(
                        title: context.tr(t.name),
                        value: c.price != null
                            ? '${fmtNum(c.price!)} ${l.som}'
                            : c.mixed
                            ? l.variesByDept
                            : '—',
                        onTap: () =>
                            editPart(t.id, context.tr(t.name), c.price),
                      );
                    }(),
                  GroupRow(
                    title: l.setPrice,
                    value: '${fmtNum(setTotal)} ${l.som}',
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                l.byDepartmentHint,
                style: TextStyle(
                  fontSize: AppFont.label,
                  color: context.appPalette.muted,
                ),
              ),
              for (final d in depts) ...[
                const SizedBox(height: AppSpace.lg),
                GroupSection(
                  title: context.tr(d.fullName),
                  children: [
                    for (final t in types)
                      () {
                        final r = list
                            .where(
                              (x) => x.departmentId == d.id && x.typeId == t.id,
                            )
                            .firstOrNull;
                        return GroupRow(
                          title: context.tr(t.name),
                          value: r == null
                              ? '—'
                              : '${fmtNum(r.price)} ${l.som}',
                          valueColor: r == null
                              ? context.appPalette.muted
                              : null,
                          onTap: () => edit(t.id, d.id, r?.price),
                        );
                      }(),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
