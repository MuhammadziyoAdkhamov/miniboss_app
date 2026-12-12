import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/finance/currency_rate.dart';
import '../../../core/data/branch_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/data/catalog_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../data/fabric_repository.dart';
import '../domain/fabric_models.dart';
import '../../../core/theme/tokens.dart';

String _unit(BuildContext c, String unit) =>
    unit == 'kg' ? c.l10n.kg : c.l10n.meter;

class FabricScreen extends ConsumerWidget {
  const FabricScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final wide = isWide(context);
    final tabs = [
      (FabricAction.receive, l.fabricReceived),
      (FabricAction.toCutting, l.toCutting),
      (FabricAction.defect, l.defectWrite),
      (FabricAction.returned, l.fabricReturned),
    ];
    return DefaultTabController(
      length: wide ? 4 : 5,
      child: AppShell(
        title: l.warehouse,
        activePath: Routes.fabric,
        child: Column(
          children: [
            TabBar(
              isScrollable: true,
              tabs: [
                for (final t in tabs) Tab(text: t.$2),
                if (!wide) Tab(text: l.stockTab),
              ],
            ),
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: TabBarView(
                            children: [
                              for (final t in tabs) _FabricForm(action: t.$1),
                            ],
                          ),
                        ),
                        const Expanded(
                          flex: 2,
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(AppSpace.lg),
                            child: Column(children: [_StockCard()]),
                          ),
                        ),
                      ],
                    )
                  : TabBarView(
                      children: [
                        for (final t in tabs) _FabricForm(action: t.$1),
                        const SingleChildScrollView(
                          padding: EdgeInsets.all(AppSpace.lg),
                          child: Column(children: [_StockCard()]),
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

class _StockCard extends ConsumerWidget {
  const _StockCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Inventarizatsiya (/ombor/tuzatish) — bos va asosiy boshqaruvchi.
    final auth = ref.watch(authProvider);
    final canCorrect =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
    // Filialsiz (bos/admin) — mato qaysi filialniki ekani ko'rinadi.
    final showBranch = auth is AuthLoggedIn && auth.user.picksBranch;
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    return SectionCard(
      title: context.l10n.fabricStock,
      child: AsyncValueView(
        value: ref.watch(fabricsProvider),
        onRetry: () => ref.invalidate(fabricsProvider),
        builder: (list) => Column(
          children: [
            for (final f in list)
              InkWell(
                onTap: canCorrect ? () => _correct(context, ref, f) : null,
                onLongPress: () => _editFabric(context, ref, f),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              showBranch && f.branchId != null
                                  ? '${context.tr(f.name)} · ${branchName(context, f.branchId!, branches)}'
                                  : context.tr(f.name),
                              style: const TextStyle(fontSize: AppFont.label),
                            ),
                            // Balans: келди − бичувга + қайтди − брак = қолдиқ.
                            if (f.received != null)
                              Text(
                                [
                                  '${context.l10n.fabricInShort} ${fmtNum(f.received!)}',
                                  if (f.toCutting case final x?
                                      when x > Decimal.zero)
                                    '${context.l10n.toCutting} ${fmtNum(x)}',
                                  if (f.returned case final x?
                                      when x > Decimal.zero)
                                    '${context.l10n.fabricReturned} ${fmtNum(x)}',
                                  if (f.defect case final x?
                                      when x > Decimal.zero)
                                    '${context.l10n.defectShort} ${fmtNum(x)}',
                                ].join(' · '),
                                style: TextStyle(
                                  fontSize: AppFont.caption,
                                  color: context.appPalette.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        '${fmtNum(f.stock)} ${_unit(context, f.unit)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.appPalette.text,
                          fontSize: AppFont.label,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // Jami (kg'dagi matolar) — alohida "umumiy hisob" kartasi o'rniga.
            if (list.where((f) => f.unit == 'kg').toList() case final kgs
                when kgs.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.pcsTotal,
                        style: TextStyle(
                          fontSize: AppFont.bodyLarge,
                          fontWeight: FontWeight.w800,
                          color: context.appPalette.text,
                        ),
                      ),
                    ),
                    Text(
                      '${fmtNum(kgs.fold<Decimal>(Decimal.zero, (a, f) => a + f.stock))} ${context.l10n.kg}',
                      style: TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w800,
                        color: context.appPalette.text,
                      ),
                    ),
                  ],
                ),
              ),
            if (canCorrect) ...[
              const SizedBox(height: AppSpace.xs),
              Text(
                context.l10n.tapToCorrect,
                style: TextStyle(
                  fontSize: AppFont.caption,
                  color: context.appPalette.muted,
                ),
              ),
            ],
            const SizedBox(height: AppSpace.sm),
            OutlinedButton.icon(
              onPressed: () => _newFabric(context, ref),
              icon: const Icon(CupertinoIcons.plus),
              label: Text(context.l10n.addFabric),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uzoq bosilganda: nomini o'zgartirish yoki o'chirish (tasdiq bilan).
Future<void> _editFabric(BuildContext context, WidgetRef ref, Fabric f) async {
  final l = context.l10n;
  final name = TextEditingController(text: context.tr(f.name));
  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.xl,
        0,
        AppSpace.xl,
        AppSpace.xl + MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: name,
              autofocus: true,
              style: const TextStyle(fontSize: AppFont.title),
              decoration: InputDecoration(labelText: l.fabricName),
            ),
            const SizedBox(height: AppSpace.lg),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'save'),
              child: Text(l.save),
            ),
            const SizedBox(height: AppSpace.md),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: ctx.appPalette.danger,
                side: BorderSide(color: ctx.appPalette.danger),
              ),
              onPressed: () => Navigator.pop(ctx, 'delete'),
              icon: const Icon(CupertinoIcons.delete),
              label: Text(l.delete),
            ),
          ],
        ),
      ),
    ),
  );
  final text = name.text.trim();
  name.dispose();
  if (action == null || !context.mounted) return;
  final repo = ref.read(fabricRepositoryProvider);
  try {
    if (action == 'delete') {
      if (!await confirmDialog(
            context,
            l.deleteQuestion,
            confirmLabel: l.delete,
          ) ||
          !context.mounted) {
        return;
      }
      await repo.deleteFabric(f.id);
    } else if (text.length >= 2) {
      await repo.renameFabric(f, text);
    }
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
}

/// Qoldiqni haqiqiy sanoq bo'yicha tuzatadi: haqiqiy miqdor va sabab so'raladi.
Future<void> _correct(BuildContext context, WidgetRef ref, Fabric f) async {
  final l = context.l10n;
  final auth = ref.read(authProvider);
  final canChooseBranch = auth is AuthLoggedIn && auth.user.picksBranch;
  var branchId = canChooseBranch
      ? f.branchId
      : auth is AuthLoggedIn
      ? auth.user.branch
      : null;
  if (canChooseBranch && branchId == null) {
    try {
      final branches = await ref.read(branchesProvider.future);
      if (!context.mounted || branches.isEmpty) return;
      branchId = await showModalBottomSheet<int>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final b in branches)
                ListTile(
                  title: Text(branchName(ctx, b.id, branches)),
                  onTap: () => Navigator.pop(ctx, b.id),
                ),
            ],
          ),
        ),
      );
      if (!context.mounted) return;
    } catch (e) {
      if (context.mounted) context.toastError(e);
      return;
    }
  }
  if (branchId == null || branchId <= 0) {
    context.toast(canChooseBranch ? l.branchRequired : l.branchNotAssigned);
    return;
  }
  final raw = await askText(
    context,
    title: '${context.tr(f.name)}: ${l.actualStock}',
    label: _unit(context, f.unit),
  );
  if (raw == null || !context.mounted) return;
  final actual = parseQty(raw);
  if (actual == null || actual < Decimal.zero) {
    context.toast(l.invalidAmount);
    return;
  }
  final reason = await askText(context, title: l.correctReason, label: l.note);
  if (reason == null || !context.mounted) return;
  // Server: MatoTuzatish.izoh kamida 3 belgi.
  if (reason.trim().length < 3) {
    context.toast(l.reasonMin3);
    return;
  }
  try {
    await ref
        .read(fabricRepositoryProvider)
        .correct(f.id, actual, reason, branchId: branchId);
    if (context.mounted) context.toast(l.saved);
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
}

/// Omborchi yangi matoni o'zi yozadi: nomi + rangi (rang ro'yxatdan tanlanadi).
Future<int?> _newFabric(BuildContext context, WidgetRef ref) async {
  final name = TextEditingController();
  int? color;
  final auth = ref.read(authProvider);
  final canChooseBranch = auth is AuthLoggedIn && auth.user.picksBranch;
  var branchId = auth is AuthLoggedIn ? auth.user.branch : null;
  if (auth is AuthLoggedIn &&
      !canChooseBranch &&
      (branchId == null || branchId == 0)) {
    if (context.mounted) context.toast(context.l10n.branchNotAssigned);
    return null;
  }
  var branches = const <Branch>[];
  if (canChooseBranch) {
    try {
      branches = await ref.read(branchesProvider.future);
    } catch (e) {
      if (context.mounted) context.toastError(e);
      return null;
    }
    if (!context.mounted) return null;
    // Mato filialga tegishli (server): bitta filial bo'lsa o'zi tanlanadi.
    branchId = branches.length == 1 ? branches.single.id : null;
  }
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final colors = ref.read(catalogProvider).value?.colors ?? const [];
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ctx.l10n.whNewFabric,
                style: TextStyle(
                  fontSize: AppFont.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpace.md),
              TextField(
                controller: name,
                autofocus: true,
                decoration: InputDecoration(labelText: ctx.l10n.whFabricName),
                onChanged: (_) => set(() {}),
              ),
              if (canChooseBranch) ...[
                const SizedBox(height: AppSpace.lg),
                Text(
                  ctx.l10n.branchLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final b in branches)
                      ChoiceChip(
                        label: Text(branchName(ctx, b.id, branches)),
                        selected: branchId == b.id,
                        onSelected: (_) => set(() => branchId = b.id),
                      ),
                  ],
                ),
              ],
              if (colors.isNotEmpty) ...[
                const SizedBox(height: AppSpace.lg),
                Text(
                  ctx.l10n.whColor,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final c in colors)
                      ChoiceChip(
                        label: Text(
                          ctx.tr(c.name),
                          style: const TextStyle(fontSize: AppFont.label),
                        ),
                        selected: color == c.id,
                        onSelected: (v) => set(() => color = v ? c.id : null),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpace.lg),
              FilledButton(
                onPressed: name.text.trim().length < 2 || branchId == null
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: Text(ctx.l10n.save),
              ),
            ],
          ),
        );
      },
    ),
  );
  // Controller yopilish animatsiyasi tugaguncha ishlatiladi — GC yig'adi.
  final text = name.text.trim();
  if (ok != true || !context.mounted) return null;
  try {
    return await ref
        .read(fabricRepositoryProvider)
        .addFabric(text, colorId: color, branchId: branchId);
  } catch (e) {
    if (context.mounted) context.toastError(e);
    return null;
  }
}

class _FabricForm extends ConsumerStatefulWidget {
  const _FabricForm({required this.action});
  final FabricAction action;

  @override
  ConsumerState<_FabricForm> createState() => _FabricFormState();
}

class _FabricFormState extends ConsumerState<_FabricForm>
    with AutomaticKeepAliveClientMixin {
  int? _fabric;
  int? _branch;
  int? _order;
  bool _busy = false;
  final _note = TextEditingController();
  final _qty = TextEditingController();
  final _price = TextEditingController();

  /// Narx dollarda kiritilyaptimi (kurs avtomatik).
  bool _usd = false;

  /// Kirimdagi o'lcham: uzunligi (m), eni (sm), soni. Serverda alohida
  /// maydon yo'q — izohga yoziladi ("5 м · 90 см · 12 та").
  final _length = TextEditingController();
  final _width = TextEditingController();
  final _count = TextEditingController();

  String get _dims {
    final len = parseQty(_length.text);
    final width = parseQty(_width.text);
    final count = int.tryParse(_count.text.trim());
    return [
      if (len != null && len > Decimal.zero) '${fmtNum(len)} м',
      if (width != null && width > Decimal.zero) '${fmtNum(width)} см',
      if (count != null && count > 0) '$count та',
    ].join(' · ');
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    _price.dispose();
    for (final c in [_length, _width, _count]) {
      c.dispose();
    }
    super.dispose();
  }

  Decimal? _num(TextEditingController c) => parseMoney(c.text);

  void _clear() => setState(() {
    _qty.clear();
    _price.clear();
    _note.clear();
    _length.clear();
    _width.clear();
    _count.clear();
    _order = null;
    _branch = null;
  });

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final auth = ref.read(authProvider);
      final canChooseBranch = auth is AuthLoggedIn && auth.user.picksBranch;
      final fabric = ref
          .read(fabricsProvider)
          .value
          ?.where((f) => f.id == _fabric)
          .firstOrNull;
      final branchId = canChooseBranch
          ? fabric?.branchId ?? _branch
          : auth is AuthLoggedIn
          ? auth.user.branch
          : null;
      if (branchId == null || branchId <= 0) {
        if (mounted) {
          context.toast(
            canChooseBranch
                ? context.l10n.branchRequired
                : context.l10n.branchNotAssigned,
          );
        }
        return;
      }
      if (canChooseBranch) {
        final branches = await ref.read(branchesProvider.future);
        if (!branches.any((b) => b.id == branchId)) {
          if (mounted) context.toast(context.l10n.branchRequired);
          return;
        }
      }
      final withPrice =
          widget.action == FabricAction.receive &&
          _price.text.trim().isNotEmpty;
      final rate = _usd ? ref.read(usdRateProvider).value : null;
      if (withPrice && _usd && rate == null) {
        if (mounted) context.toast(context.l10n.usdRateMissing);
        return;
      }
      final entered = withPrice ? _num(_price) : null;
      await ref
          .read(fabricRepositoryProvider)
          .submit(
            widget.action,
            _fabric!,
            parseQty(_qty.text)!,
            branchId: branchId,
            price: entered == null
                ? null
                : rate == null
                ? entered
                : rate.toSom(entered),
            usdPrice: rate == null ? null : entered,
            rate: rate?.rate,
            orderId: widget.action == FabricAction.toCutting ? _order : null,
            note: [
              if (widget.action == FabricAction.receive) _dims,
              _note.text.trim(),
            ].where((s) => s.isNotEmpty).join(' · '),
          );
      if (!mounted) return;
      context.toast(context.l10n.saved);
      _clear();
    } on QueuedWrite catch (e) {
      // Navbatga tushdi — saqlangan hisoblanadi, qayta bosib yuborilmasin.
      if (!mounted) return;
      context.toastError(e);
      _clear();
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final canChooseBranch = state is AuthLoggedIn && state.user.picksBranch;
    final branchesState = ref.watch(branchesProvider);
    final branches = branchesState.value ?? const <Branch>[];
    // Narxni bozordan olib kelgan omborchi ham, bos ham yozadi.
    final canPrice =
        state is AuthLoggedIn &&
        (state.user.role.writesWork || state.user.role == Role.omborchi);
    final showPrice = widget.action == FabricAction.receive && canPrice;
    final fabrics = ref.watch(fabricsProvider);
    final fabric = fabrics.value?.where((f) => f.id == _fabric).firstOrNull;
    final branchId = canChooseBranch
        ? fabric?.branchId ?? _branch
        : state is AuthLoggedIn
        ? state.user.branch
        : null;
    final branchReady =
        branchId != null &&
        branchId > 0 &&
        (!canChooseBranch || branches.any((b) => b.id == branchId));
    final qty = parseQty(_qty.text);
    final price = _num(_price);
    final unit = fabric == null ? '' : _unit(context, fabric.unit);
    final outgoing = !widget.action.incoming;
    final overStock =
        outgoing && fabric != null && qty != null && qty > fabric.stock;
    final remains = outgoing && fabric != null && qty != null && !overStock
        ? fabric.stock - qty
        : null;
    final orders = [
      for (final o in ref.watch(ordersProvider).value ?? const <Order>[])
        if (o.status == OrderStatus.yangi || o.status == OrderStatus.jarayonda)
          o,
    ];
    final catalog = ref.watch(catalogProvider).value;
    final ready =
        fabric != null &&
        qty != null &&
        qty > Decimal.zero &&
        !overStock &&
        branchReady;

    final decimalFormatter = FilteringTextInputFormatter.allow(
      RegExp(r'[0-9., ]'),
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.fabricStep1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpace.md),
              AsyncValueView(
                value: fabrics,
                onRetry: () => ref.invalidate(fabricsProvider),
                builder: (list) => ChoiceGroup<int>(
                  choices: [
                    for (final f in list)
                      Choice(
                        f.id,
                        '${context.tr(f.name)}${f.colorId != null && catalog != null ? ' · ${context.tr(catalog.color(f.colorId))}' : ''} · ${fmtNum(f.stock)} ${_unit(context, f.unit)}',
                      ),
                  ],
                  value: _fabric,
                  onChanged: (v) => setState(() {
                    _fabric = v;
                    _branch = list
                        .where((f) => f.id == v)
                        .firstOrNull
                        ?.branchId;
                  }),
                ),
              ),
              if (widget.action == FabricAction.receive) ...[
                const SizedBox(height: AppSpace.md),
                OutlinedButton.icon(
                  onPressed: () async {
                    final id = await _newFabric(context, ref);
                    if (id != null && mounted) setState(() => _fabric = id);
                  },
                  icon: const Icon(CupertinoIcons.plus),
                  label: Text(context.l10n.whNewFabric),
                ),
              ],
              if (fabric != null) ...[
                if (canChooseBranch) ...[
                  const SizedBox(height: AppSpace.lg),
                  Text(
                    l.branchLabel,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  if (fabric.branchId != null)
                    ChoiceChip(
                      label: Text(
                        branchName(context, fabric.branchId!, branches),
                      ),
                      selected: true,
                      onSelected: null,
                    )
                  else
                    branchesState.when(
                      data: (loaded) => loaded.isEmpty
                          ? Text(l.branchUnavailable)
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final b in loaded)
                                  ChoiceChip(
                                    label: Text(
                                      branchName(context, b.id, loaded),
                                    ),
                                    selected: branchId == b.id,
                                    onSelected: (_) =>
                                        setState(() => _branch = b.id),
                                  ),
                              ],
                            ),
                      error: (_, _) => TextButton.icon(
                        onPressed: () => ref.invalidate(branchesProvider),
                        icon: const Icon(CupertinoIcons.refresh),
                        label: Text(l.retry),
                      ),
                      loading: () => const LinearProgressIndicator(),
                    ),
                ] else if (!branchReady) ...[
                  const SizedBox(height: AppSpace.sm),
                  Text(l.branchNotAssigned),
                ],
                const SizedBox(height: AppSpace.xl),
                Text(
                  l.fabricStep2(unit),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.md),
                TextField(
                  controller: _qty,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [decimalFormatter],
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(
                    fontSize: AppFont.headlineLarge,
                    color: context.appPalette.text,
                  ),
                  decoration: InputDecoration(
                    labelText: l.fabricQty,
                    suffixText: unit,
                    errorText: overStock ? l.notEnough : null,
                  ),
                ),
              ],
              if (fabric != null && widget.action == FabricAction.receive) ...[
                const SizedBox(height: AppSpace.md),
                Row(
                  children: [
                    for (final (c, label, suffix, decimal) in [
                      (_length, l.fabricLength, 'm', true),
                      (_width, l.fabricWidth, 'sm', true),
                      (_count, l.fabricCount, l.pcsUnit, false),
                    ]) ...[
                      Expanded(
                        child: TextField(
                          controller: c,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: decimal,
                          ),
                          inputFormatters: [
                            decimal
                                ? decimalFormatter
                                : FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: const TextStyle(fontSize: AppFont.title),
                          decoration: InputDecoration(
                            labelText: label,
                            suffixText: suffix,
                          ),
                        ),
                      ),
                      if (c != _count) const SizedBox(width: AppSpace.md),
                    ],
                  ],
                ),
              ],
              if (remains != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.md),
                  child: Text(
                    l.remainsAfter('${fmtNum(remains)} $unit'),
                    style: TextStyle(
                      fontSize: AppFont.body,
                      fontWeight: FontWeight.w600,
                      color: remains == Decimal.zero
                          ? AppColors.orange
                          : context.appPalette.muted,
                    ),
                  ),
                ),
              if (fabric != null &&
                  widget.action == FabricAction.toCutting &&
                  orders.isNotEmpty) ...[
                const SizedBox(height: AppSpace.xl),
                Text(
                  l.orderLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.md),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final o in orders)
                      ChoiceChip(
                        label: Text(
                          '№${o.id} · ${context.tr(catalog?.model(o.modelId) ?? '')}',
                          style: const TextStyle(fontSize: AppFont.label),
                        ),
                        selected: _order == o.id,
                        onSelected: (v) =>
                            setState(() => _order = v ? o.id : null),
                      ),
                  ],
                ),
              ],
              if (fabric != null && outgoing) ...[
                const SizedBox(height: AppSpace.xl),
                TextField(
                  controller: _note,
                  maxLength: 255,
                  decoration: InputDecoration(
                    labelText: l.note,
                    counterText: '',
                  ),
                ),
              ],
              if (fabric != null && showPrice) ...[
                const SizedBox(height: AppSpace.xl),
                Text(
                  l.fabricStep3(unit),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.md),
                ChoiceGroup<bool>(
                  choices: [
                    Choice(false, l.currencySom),
                    Choice(true, l.currencyUsd),
                  ],
                  value: _usd,
                  onChanged: (v) => setState(() => _usd = v),
                ),
                const SizedBox(height: AppSpace.md),
                TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [decimalFormatter],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l.unitPrice,
                    suffixText: _usd ? l.currencyUsd : l.som,
                    helperText: !_usd
                        ? null
                        : switch (ref.watch(usdRateProvider).value) {
                            final r? => l.usdRateValue(fmtNum(r.rate)),
                            null => l.usdRateMissing,
                          },
                  ),
                ),
                if (_usd &&
                    qty != null &&
                    price != null &&
                    ref.watch(usdRateProvider).value != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.md),
                    child: Text(
                      '${fmtNum(qty * price)} \$ = '
                      '${somText(context, ref.watch(usdRateProvider).value!.toSom(qty * price).round())}',
                      style: TextStyle(
                        color: context.appPalette.text,
                        fontWeight: FontWeight.w700,
                        fontSize: AppFont.body,
                      ),
                    ),
                  )
                else if (qty != null && price != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.md),
                    child: Text(
                      l.fabricCalc(
                        fmtNum(price),
                        fmtNum(qty),
                        fmtNum(qty * price),
                        unit,
                      ),
                      style: TextStyle(
                        color: context.appPalette.text,
                        fontWeight: FontWeight.w700,
                        fontSize: AppFont.body,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        AppButton(
          label: l.save,
          icon: CupertinoIcons.checkmark,
          busy: _busy,
          onPressed: ready ? _save : null,
        ),
      ],
    );
  }
}
