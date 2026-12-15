import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../../moliya/data/cost_repository.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../data/model_details_repository.dart';
import '../data/model_prices_repository.dart';
import '../domain/model_prices.dart';
import 'model_prices_editor.dart';
import 'models_screen.dart';

/// Modelning alohida "Narxlar" sahifasi (faqat bos, serverda): bosqich
/// narxlari (1 komplekt), qo'shimcha xizmat, DTF, nastel va tannarx.
/// Model ma'lumoti (rasm, kod, nom, tarkib) — alohida formada (✎).
class ModelPricesScreen extends ConsumerStatefulWidget {
  const ModelPricesScreen({super.key, required this.modelId});
  final int modelId;

  @override
  ConsumerState<ModelPricesScreen> createState() => _ModelPricesScreenState();
}

class _ModelPricesScreenState extends ConsumerState<ModelPricesScreen> {
  final _prices = ModelPricesDraft();
  final _nastelKg = TextEditingController();
  final _nastelPcs = TextEditingController();
  int? _nastelFabric;
  bool _busy = false;

  /// Serverdagi tafsilot (tarkib, nastel). Kelguncha null — saqlanmaydi.
  ModelDetails? _details;

  int get _id => widget.modelId;

  @override
  void initState() {
    super.initState();
    _loadDetails();
    // Narxlar bir marta formaga yuklanadi (keyin foydalanuvchi o'zgartiradi).
    ref.listenManual(modelPricesProvider(_id), (_, next) {
      if (next.hasValue && _prices.loaded == null) _prices.load(next.value!);
    }, fireImmediately: true);
  }

  /// Tafsilot (tarkib model formasida o'zgarishi mumkin — qaytganda qayta).
  Future<void> _loadDetails({bool keepNastel = false}) async {
    try {
      final all = await ref.read(modelDetailsProvider.future);
      final d = all[_id] ?? const ModelDetails(tarkib: []);
      if (!mounted) return;
      setState(() {
        _details = d;
        if (!keepNastel) {
          _nastelKg.text = d.nastelKg?.toString() ?? '';
          _nastelPcs.text = d.nastelPcs?.toString() ?? '';
          _nastelFabric = d.nastelFabricId;
        }
      });
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  @override
  void dispose() {
    _prices.dispose();
    _nastelKg.dispose();
    _nastelPcs.dispose();
    super.dispose();
  }

  bool get _isBoss => switch (ref.read(authProvider)) {
    AuthLoggedIn(:final user) => user.role == Role.bos,
    _ => false,
  };

  /// Model filialida bo'limi bor bosqichlar (narx faqat ularga yoziladi).
  Set<String> _allowed(CatalogItem? model) {
    final deps = ref.read(departmentsProvider).value ?? const <Department>[];
    if (deps.isEmpty) return priceStages.toSet();
    return stagesWithDepartments(deps, model?.branchId);
  }

  Future<void> _save(CatalogItem? model) async {
    final l = context.l10n;
    final details = _details;
    if (details == null) return;
    if (_prices.hasInvalid) {
      context.toastError(ApiException(status: 400, detail: l.invalidAmount));
      return;
    }
    // Server komplekt narxini qismlarga bo'ladi: tarkibsiz narx yozilmaydi.
    if (_prices.hasStagePrice && (details.tarkib?.isEmpty ?? true)) {
      context.toastError(ApiException(status: 400, detail: l.tarkibRequired));
      return;
    }
    setState(() => _busy = true);
    try {
      final value = _prices.value(defaultExtraName: l.extraService);
      // 1) Qo'shimcha xizmat va nastel (kod va tarkib tegilmaydi).
      await saveModelDetails(
        ref,
        _id,
        ModelDetails(
          keepCode: true,
          extraName: value.extra > Decimal.zero ? value.extraName : null,
          extraPrice: value.extra,
          nastelKg: parseMoney(_nastelKg.text),
          nastelPcs: int.tryParse(_nastelPcs.text.replaceAll(' ', '')),
          nastelFabricId: _nastelFabric,
        ),
      );
      ref.invalidate(modelCostsProvider);
      // 2) Bosqich narxlari — o'zgargan bo'lsa.
      final loaded = _prices.loaded;
      // O'chirilgan bosqich 0 bilan ketadi — server eski narxni yopadi.
      final body = value.toPutJson(
        date: tashkentToday(),
        allowed: _allowed(model),
        previous: loaded,
      );
      if (body != null && (loaded == null || !value.sameAs(loaded))) {
        await saveModelPrices(ref, _id, body);
        _prices.loaded = value;
      }
      // Saqlangan holat — yangi boshlang'ich nuqta ([_dirty]).
      _prices.loaded = value;
      await _loadDetails(keepNastel: true);
      if (mounted) context.toast(l.saved);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Saqlanmagan narx yoki nastel bormi (orqaga chiqishda so'raladi).
  bool get _dirty {
    final loaded = _prices.loaded;
    final details = _details;
    if (loaded == null || details == null) return false;
    final value = _prices.value(defaultExtraName: context.l10n.extraService);
    return !value.sameAs(loaded) ||
        parseMoney(_nastelKg.text) != details.nastelKg ||
        int.tryParse(_nastelPcs.text.replaceAll(' ', '')) !=
            details.nastelPcs ||
        _nastelFabric != details.nastelFabricId;
  }

  Future<void> _back() async {
    if (_dirty &&
        !await confirmDialog(
          context,
          context.l10n.discardChangesQuestion,
          confirmLabel: context.l10n.discardChanges,
        )) {
      return;
    }
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.models);
    }
  }

  Future<void> _openInfo(CatalogItem model) async {
    await openModelForm(context, ref, model: model);
    if (!mounted) return;
    // Forma ichida model o'chirilgan bo'lsa — ro'yxatga qaytiladi.
    final catalog = await ref.read(catalogProvider.future);
    if (!mounted) return;
    if (!catalog.models.any((m) => m.id == _id)) {
      context.go(Routes.models);
      return;
    }
    // Tarkib o'zgargan bo'lishi mumkin; yozilgan nastel saqlanib qoladi.
    ref.invalidate(modelDetailsProvider);
    await _loadDetails(keepNastel: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    CatalogItem? model;
    for (final m in catalog?.models ?? const <CatalogItem>[]) {
      if (m.id == _id) model = m;
    }
    final title = model == null ? l.modelPrices : context.tr(model.name);

    if (!_isBoss || !ref.watch(apiModeProvider)) {
      return AppShell(
        title: title,
        activePath: Routes.models,
        child: const EmptyState(icon: CupertinoIcons.lock),
      );
    }

    ref.watch(departmentsProvider);
    final fabrics = ref.watch(fabricsProvider).value ?? const <Fabric>[];
    final pricesAsync = ref.watch(modelPricesProvider(_id));
    final cost = ref.watch(modelCostsProvider).value?[_id];
    final material = cost?.material == null || cost!.partCount == 0
        ? null
        : cost.material! * Decimal.fromInt(cost.partCount);
    final allowed = _allowed(model);
    final stages = [
      for (final s in priceStages)
        if (allowed.contains(s) ||
            _prices.base[s]!.text.trim().isNotEmpty ||
            _prices.dtf.any((d) => d.stage == s))
          s,
    ];
    final details = _details;
    final noTarkib = details != null && (details.tarkib?.isEmpty ?? true);
    final ready = details != null && pricesAsync.hasValue;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: _page(
        l,
        model,
        title,
        noTarkib,
        ready,
        stages,
        fabrics,
        material,
        pricesAsync,
      ),
    );
  }

  Widget _page(
    AppL10n l,
    CatalogItem? model,
    String title,
    bool noTarkib,
    bool ready,
    List<String> stages,
    List<Fabric> fabrics,
    Decimal? material,
    AsyncValue<ModelPrices> pricesAsync,
  ) {
    return AppShell(
      title: title,
      activePath: Routes.models,
      onBack: _back,
      actions: [
        if (model != null)
          IconButton(
            tooltip: l.openModelInfo,
            onPressed: () => _openInfo(model),
            icon: const Icon(CupertinoIcons.pencil),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: !ready
                // Narx kelguncha maydon ko'rsatilmaydi — bo'sh forma eski
                // narxni ustidan yozmasin.
                ? AsyncValueView(
                    value: pricesAsync,
                    onRetry: () {
                      ref.invalidate(modelPricesProvider(_id));
                      _loadDetails();
                    },
                    builder: (_) => const LoadingState(),
                  )
                : PageList(
                    spacing: 0,
                    children: [
                      if (noTarkib)
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              FormHint(l.tarkibFirstHint),
                              if (model != null) ...[
                                const SizedBox(height: AppSpace.sm),
                                OutlinedButton.icon(
                                  onPressed: () => _openInfo(model),
                                  icon: const Icon(CupertinoIcons.pencil),
                                  label: Text(l.openModelInfo),
                                ),
                              ],
                            ],
                          ),
                        ),
                      FormHeader(l.stagePricesTitle, first: !noTarkib),
                      ModelPricesEditor(draft: _prices, stages: stages),
                      FormHeader(l.nastelSection),
                      FieldsCard(
                        children: [
                          TextField(
                            controller: _nastelKg,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(labelText: l.nastelKg),
                          ),
                          TextField(
                            controller: _nastelPcs,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: l.nastelPcs),
                          ),
                          DropdownButtonFormField<int?>(
                            key: ValueKey(_nastelFabric),
                            initialValue:
                                fabrics.any((f) => f.id == _nastelFabric)
                                ? _nastelFabric
                                : null,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: l.nastelFabric,
                            ),
                            items: [
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text(l.notSelected),
                              ),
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
                          FormHint(l.nastelHint),
                        ],
                      ),
                      // Jami: ish haqi, DTF, mato va tannarx — yozilgan zahoti.
                      FormHeader(l.costPriceSet),
                      ModelPriceSummary(
                        draft: _prices,
                        material: material,
                        stages: stages,
                      ),
                    ],
                  ),
          ),
          // Saqlash doim pastda, klaviatura ustida.
          SafeArea(
            top: false,
            child: Padding(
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
                onPressed: ready ? () => _save(model) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
