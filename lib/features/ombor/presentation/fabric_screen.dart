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
                for (final t in tabs) Tab(height: kMinTap, text: t.$2),
                if (!wide) Tab(height: kMinTap, text: l.stockTab),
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
    final l = context.l10n;
    final p = context.appPalette;
    // Inventarizatsiya (/ombor/tuzatish) — bos va asosiy boshqaruvchi.
    final auth = ref.watch(authProvider);
    final canCorrect =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
    // Filialsiz (bos/admin) — mato qaysi filialniki ekani ko'rinadi.
    final showBranch = auth is AuthLoggedIn && auth.user.picksBranch;
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    return SectionCard(
      title: l.fabricStock,
      child: AsyncValueView(
        value: ref.watch(fabricsProvider),
        onRetry: () => ref.invalidate(fabricsProvider),
        builder: (list) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (list.isEmpty) EmptyState(message: l.noData),
            for (final (i, f) in list.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _StockRow(
                fabric: f,
                branch: showBranch && f.branchId != null
                    ? branchName(context, f.branchId!, branches)
                    : null,
                onTap: canCorrect ? () => _correct(context, ref, f) : null,
                onLongPress: () => _editFabric(context, ref, f),
              ),
            ],
            // Jami (kg'dagi matolar) — alohida "umumiy hisob" kartasi o'rniga.
            if (list.where((f) => f.unit == 'kg').toList() case final kgs
                when kgs.isNotEmpty) ...[
              Divider(height: 1, thickness: 1, color: p.outline),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.pcsTotal,
                        style: TextStyle(
                          fontSize: AppFont.title,
                          fontWeight: FontWeight.w800,
                          color: p.text,
                        ),
                      ),
                    ),
                    Text(
                      '${fmtNum(kgs.fold<Decimal>(Decimal.zero, (a, f) => a + f.stock))} ${l.kg}',
                      style: TextStyle(
                        fontSize: AppFont.titleLarge,
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // Tuzatish: qoldiqni haqiqiy sanoq bilan to'g'rilash (bos/admin).
            if (canCorrect)
              Row(
                children: [
                  Icon(
                    CupertinoIcons.pencil_circle,
                    size: AppIcon.sm,
                    color: p.muted,
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Text(
                      l.tapToCorrect,
                      style: TextStyle(
                        fontSize: AppFont.caption,
                        color: p.muted,
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpace.md),
            AppButton(
              label: l.addFabric,
              icon: CupertinoIcons.plus,
              kind: AppButtonKind.text,
              onPressed: () => _newFabric(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bitta mato: nomi va qoldig'i (katta), ostida harakatlar —
/// keldi, bichuvga, qaytdi, brak. Bosilsa tuzatish, uzoq bosilsa tahrir.
class _StockRow extends StatelessWidget {
  const _StockRow({
    required this.fabric,
    required this.onLongPress,
    this.branch,
    this.onTap,
  });
  final Fabric fabric;
  final String? branch;
  final VoidCallback? onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final f = fabric;
    // Balans: келди − бичувга + қайтди − брак = қолдиқ.
    final moves = <(String, Decimal)>[
      if (f.received case final x?) (l.fabricInShort, x),
      if (f.toCutting case final x? when x > Decimal.zero) (l.toCutting, x),
      if (f.returned case final x? when x > Decimal.zero) (l.fabricReturned, x),
      if (f.defect case final x? when x > Decimal.zero) (l.defectShort, x),
    ];
    return InkWell(
      onTap: onTap,
      onLongPress: () {
        HapticFeedback.mediumImpact();
        onLongPress();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(f.name),
                          style: TextStyle(
                            fontSize: AppFont.body,
                            fontWeight: FontWeight.w600,
                            color: p.text,
                          ),
                        ),
                        if (branch != null)
                          Text(
                            branch!,
                            style: TextStyle(
                              fontSize: AppFont.caption,
                              color: p.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Text(
                    '${fmtNum(f.stock)} ${_unit(context, f.unit)}',
                    style: TextStyle(
                      fontSize: AppFont.titleLarge,
                      fontWeight: FontWeight.w800,
                      // Nol — kulrang (tugagan), manfiy — qizil (xato).
                      color: f.stock < Decimal.zero
                          ? p.danger
                          : f.stock == Decimal.zero
                          ? p.muted
                          : p.text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              if (moves.isNotEmpty) ...[
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.lg,
                  runSpacing: AppSpace.xs,
                  children: [
                    for (final (label, value) in moves)
                      // Yorliq va son bitta matnda: o'qilishi oson.
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '$label '),
                            TextSpan(
                              text: fmtNum(value),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.text,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: AppFont.label,
                          color: p.muted,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Uzoq bosilganda: nomini o'zgartirish yoki o'chirish (tasdiq bilan).
Future<void> _editFabric(BuildContext context, WidgetRef ref, Fabric f) async {
  final l = context.l10n;
  // Maydonda nom joriy yozuvda (kirill/lotin) ko'rinadi; o'zgarmasa serverga
  // qayta yozilmaydi (aks holda asl yozuv ko'ringaniga almashib qolardi).
  final shown = context.tr(f.name);
  final name = TextEditingController(text: shown);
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
            AppButton(
              label: l.save,
              icon: CupertinoIcons.checkmark,
              onPressed: () => Navigator.pop(ctx, 'save'),
            ),
            // O'chirish «Saqlash»dan uzoqroq; u ham confirmDialog dan o'tadi.
            const SizedBox(height: AppSpace.xl),
            AppButton(
              label: l.delete,
              icon: CupertinoIcons.delete,
              kind: AppButtonKind.danger,
              onPressed: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    ),
  );
  // Controller yopilish animatsiyasi tugaguncha ishlatiladi — GC yig'adi
  // (oldin darhol dispose qilinardi va animatsiyada xato berardi).
  final text = name.text.trim();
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
    } else if (text.length >= 2 && text != shown.trim() && text != f.name) {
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
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final colors = ref.read(catalogProvider).value?.colors ?? const [];
        final sectionStyle = TextStyle(
          fontSize: AppFont.bodyLarge,
          fontWeight: FontWeight.w700,
          color: ctx.appPalette.text,
        );
        // Tartib: nomi → filial → rangi → «Saqlash» (pastda). Klaviatura
        // ochilsa varaq yuqoriga ko'tariladi va ichi aylantiriladi.
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.lg,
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
                      color: ctx.appPalette.text,
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  TextField(
                    controller: name,
                    autofocus: true,
                    style: const TextStyle(fontSize: AppFont.bodyLarge),
                    decoration: InputDecoration(
                      labelText: ctx.l10n.whFabricName,
                    ),
                    onChanged: (_) => set(() {}),
                  ),
                  if (canChooseBranch) ...[
                    const SizedBox(height: AppSpace.xl),
                    Text(ctx.l10n.branchLabel, style: sectionStyle),
                    const SizedBox(height: AppSpace.sm),
                    ChoiceGroup<int>(
                      choices: [
                        for (final b in branches)
                          Choice(b.id, branchName(ctx, b.id, branches)),
                      ],
                      value: branchId,
                      onChanged: (v) => set(() => branchId = v),
                    ),
                  ],
                  if (colors.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.xl),
                    Text(ctx.l10n.whColor, style: sectionStyle),
                    const SizedBox(height: AppSpace.sm),
                    ChoiceGroup<int>(
                      choices: [
                        for (final c in colors) Choice(c.id, ctx.tr(c.name)),
                      ],
                      value: color,
                      // Qayta bosilsa rang olib tashlanadi (ixtiyoriy).
                      onChanged: (v) =>
                          set(() => color = color == v ? null : v),
                    ),
                  ],
                  const SizedBox(height: AppSpace.xl),
                  // Filial tanlanmaguncha «Saqlash» yopiq (mato filialga
                  // tegishli).
                  AppButton(
                    label: ctx.l10n.save,
                    icon: CupertinoIcons.checkmark,
                    onPressed: name.text.trim().length < 2 || branchId == null
                        ? null
                        : () => Navigator.pop(ctx, true),
                  ),
                ],
              ),
            ),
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
    // Qadam sarlavhalari ("1. Qaysi mato?") — bir xil, aniq ko'rinadi.
    final stepStyle = TextStyle(
      fontSize: AppFont.bodyLarge,
      fontWeight: FontWeight.w700,
      color: context.appPalette.text,
    );
    final smallStyle = TextStyle(
      fontSize: AppFont.caption,
      color: context.appPalette.muted,
    );

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.xxl + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.fabricStep1, style: stepStyle),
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
                AppButton(
                  label: l.whNewFabric,
                  icon: CupertinoIcons.plus,
                  kind: AppButtonKind.text,
                  onPressed: () async {
                    final id = await _newFabric(context, ref);
                    if (id != null && mounted) setState(() => _fabric = id);
                  },
                ),
              ],
              if (fabric != null) ...[
                if (canChooseBranch) ...[
                  const SizedBox(height: AppSpace.lg),
                  Text(l.branchLabel, style: stepStyle),
                  const SizedBox(height: AppSpace.sm),
                  if (fabric.branchId != null)
                    // Mato filialga bog'langan: o'zgartirib bo'lmaydi,
                    // shuning uchun tugma emas, belgi.
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Pill(
                        branchName(context, fabric.branchId!, branches),
                        icon: CupertinoIcons.building_2_fill,
                      ),
                    )
                  else
                    branchesState.when(
                      data: (loaded) => loaded.isEmpty
                          ? Text(
                              l.branchUnavailable,
                              style: TextStyle(
                                fontSize: AppFont.body,
                                color: context.appPalette.danger,
                              ),
                            )
                          : ChoiceGroup<int>(
                              choices: [
                                for (final b in loaded)
                                  Choice(
                                    b.id,
                                    branchName(context, b.id, loaded),
                                  ),
                              ],
                              value: branchId,
                              onChanged: (v) => setState(() => _branch = v),
                            ),
                      error: (_, _) => AppButton(
                        label: l.retry,
                        icon: CupertinoIcons.refresh,
                        kind: AppButtonKind.text,
                        onPressed: () => ref.invalidate(branchesProvider),
                      ),
                      loading: () => const LoadingState(),
                    ),
                ] else if (!branchReady) ...[
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    l.branchNotAssigned,
                    style: TextStyle(
                      fontSize: AppFont.body,
                      color: context.appPalette.danger,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.xl),
                Text(l.fabricStep2(unit), style: stepStyle),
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
                    suffixStyle: TextStyle(
                      fontSize: AppFont.title,
                      color: context.appPalette.muted,
                    ),
                    errorText: overStock ? l.notEnough : null,
                    errorStyle: TextStyle(
                      fontSize: AppFont.caption,
                      color: context.appPalette.danger,
                    ),
                  ),
                ),
              ],
              if (fabric != null && widget.action == FabricAction.receive) ...[
                const SizedBox(height: AppSpace.md),
                // O'lcham (ixtiyoriy): keng ekranda bir qatorda, torda
                // ikki ustunda — yorliqlar kesilmaydi.
                LayoutBuilder(
                  builder: (context, box) {
                    final cols = box.maxWidth >= 420 ? 3 : 2;
                    final w =
                        (box.maxWidth - AppSpace.md * (cols - 1)) / cols - 0.01;
                    return Wrap(
                      spacing: AppSpace.md,
                      runSpacing: AppSpace.md,
                      children: [
                        for (final (c, label, suffix, decimal) in [
                          (_length, l.fabricLength, 'm', true),
                          (_width, l.fabricWidth, 'sm', true),
                          (_count, l.fabricCount, l.pcsUnit, false),
                        ])
                          SizedBox(
                            width: w,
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
                      ],
                    );
                  },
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
                Text(l.orderLabel, style: stepStyle),
                const SizedBox(height: AppSpace.md),
                ChoiceGroup<int>(
                  choices: [
                    for (final o in orders)
                      Choice(
                        o.id,
                        '№${o.id} · ${context.tr(catalog?.model(o.modelId) ?? '')}',
                      ),
                  ],
                  value: _order,
                  // Qayta bosilsa tanlov olib tashlanadi (zakaz ixtiyoriy).
                  onChanged: (v) =>
                      setState(() => _order = _order == v ? null : v),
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
                Text(l.fabricStep3(unit), style: stepStyle),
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
                    helperStyle: smallStyle,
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
