import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  /// Bos (serverda): qo'shimcha xizmat va nastel — tannarx hisobi uchun.
  List<Widget> _bossFields(AppL10n l, CatalogItem? m) {
    const dec = TextInputType.numberWithOptions(decimal: true);
    final fabrics = ref.watch(fabricsProvider).value ?? const <Fabric>[];
    return [
      _FormHeader(l.extraService),
      _FieldsCard(
        children: [
          TextField(
            controller: _extraName,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l.whColName),
          ),
          TextField(
            controller: _extraPrice,
            keyboardType: dec,
            decoration: InputDecoration(
              labelText: l.extraServicePrice,
              suffixText: l.som,
            ),
          ),
        ],
      ),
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
      // Tannarx avtomatik (mato + ish haqi + umumiy xarajat).
      if (m != null) ...[
        const SizedBox(height: AppSpace.md),
        ModelCostCard(modelId: m.id),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = widget.model;
    final showRates =
        m != null &&
        ref.read(apiModeProvider) &&
        (ref.watch(ratesAllowedProvider).value ?? false);
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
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
                    _FormHeader(l.model, first: true),
                    _FieldsCard(
                      children: [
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
                        if (_bossApi)
                          TextField(
                            controller: _code,
                            decoration: InputDecoration(
                              labelText: l.modelCode,
                            ),
                          ),
                      ],
                    ),
                    _FormHeader(l.modelPhoto),
                    if (m != null)
                      ModelPhoto(modelId: m.id, editable: true)
                    else
                      NewModelPhotoPicker(
                        path: _newPhoto,
                        onPicked: (p) => setState(() => _newPhoto = p),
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
                    // Narx maydoni faqat bosga (_showPrice avvalgidek).
                    // Yangi modelda narx bir komplekt uchun, qismlarga o'zi
                    // bo'linadi.
                    if (_showPrice) ...[
                      _FormHeader(l.pieceRates),
                      _FieldsCard(
                        children: [
                          TextField(
                            controller: _rate,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: _priceNew ? l.setPrice : l.unitPrice,
                              suffixText: l.som,
                            ),
                          ),
                          if (_priceNew) _Hint(l.setPriceHint),
                        ],
                      ),
                    ],
                    // Bo'lim (bosqich) va qism bo'yicha narxlar — alohida oynada.
                    if (showRates) ...[
                      _FormHeader(l.pieceRates),
                      GroupSection(
                        children: [
                          GroupRow(
                            title: l.stagesTitle,
                            subtitle: l.pieceRatesHint,
                            icon: CupertinoIcons.money_dollar_circle,
                            iconColor: AppColors.green,
                            onTap: () => showPieceRates(context, m),
                          ),
                        ],
                      ),
                    ],
                    if (_bossApi) ..._bossFields(l, m),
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
    style: TextStyle(
      fontSize: AppFont.label,
      color: context.appPalette.muted,
    ),
  );
}

/// Bos: model uchun ishbay narxlar — har bo'lim va qism uchun alohida.
Future<void> showPieceRates(BuildContext context, CatalogItem model) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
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
                l.pieceRates,
                style: const TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                context.tr(model.name),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFont.body,
                  color: context.appPalette.muted,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xs,
                  AppSpace.sm,
                  AppSpace.xs,
                  0,
                ),
                child: Text(
                  l.byDepartmentHint,
                  style: TextStyle(
                    fontSize: AppFont.label,
                    color: context.appPalette.muted,
                  ),
                ),
              ),
              for (final d in depts) ...[
                const SizedBox(height: AppSpace.xl),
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
