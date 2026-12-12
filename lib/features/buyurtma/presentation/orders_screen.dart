import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../catalog/presentation/model_photo.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/order_repository.dart';
import '../data/order_seen.dart';
import '../domain/order_models.dart';
import '../../../core/theme/tokens.dart';

String orderStatusLabel(AppL10n l, OrderStatus s) => switch (s) {
  OrderStatus.yangi => l.statusNew,
  OrderStatus.jarayonda => l.statusActive,
  OrderStatus.tugadi => l.statusDone,
  OrderStatus.bekor => l.statusCancelled,
};

Color orderStatusColor(BuildContext context, OrderStatus s) => switch (s) {
  OrderStatus.yangi => context.appPalette.text,
  OrderStatus.jarayonda => context.appPalette.accent,
  OrderStatus.tugadi => context.appPalette.success,
  OrderStatus.bekor => context.appPalette.muted,
};

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  OrderStatus? _filter;
  int _branch = 0;

  Future<void> _delete(Order o, String name) async {
    final l = context.l10n;
    if (!await confirmDialog(
          context,
          l.deleteQuestionNamed(name),
          confirmLabel: l.delete,
        ) ||
        !mounted) {
      return;
    }
    try {
      await ref.read(orderRepositoryProvider).delete(o.id);
      if (mounted) context.toast(l.deleted);
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final canManage = state is AuthLoggedIn && state.user.role.managesOrders;
    final canSeeAllBranches =
        state is AuthLoggedIn &&
        (state.user.role == Role.bos || state.user.role == Role.admin);
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final orders = ref.watch(ordersProvider);
    final catalog = ref.watch(catalogProvider).value;
    final today = tashkentToday();

    return AppShell(
      title: l.orders,
      activePath: Routes.orders,
      fab: canManage
          ? FloatingActionButton.extended(
              onPressed: () => showOrderForm(context),
              icon: const Icon(CupertinoIcons.add),
              label: Text(l.newOrder),
            )
          : null,
      child: AsyncValueView(
        value: orders,
        onRetry: () => ref.invalidate(ordersProvider),
        builder: (all) {
          if (state is AuthLoggedIn && state.user.role == Role.boshqaruvchi) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(seenOrdersProvider.notifier).markSeen([
                for (final o in all) o.id,
              ]);
            });
          }
          final branchRows = canSeeAllBranches && _branch != 0
              ? all.where((o) => o.branchId == _branch)
              : all;
          final list = branchRows
              .where((o) => _filter == null || o.status == _filter)
              .toList();
          return PageList(
            onRefresh: () => ref.invalidate(ordersProvider),
            withFab: canManage,
            children: [
              // Filtrlar: avval filial (faqat bos/admin), keyin holat.
              if (canSeeAllBranches && branches.length > 1)
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.allBranches),
                    for (final b in branches)
                      Choice(b.id, branchName(context, b.id, branches)),
                  ],
                  value: _branch,
                  onChanged: (v) => setState(() => _branch = v),
                ),
              ChoiceGroup<OrderStatus?>(
                choices: [
                  Choice<OrderStatus?>(null, l.all),
                  for (final s in OrderStatus.values)
                    Choice<OrderStatus?>(s, orderStatusLabel(l, s)),
                ],
                value: _filter,
                onChanged: (v) => setState(() => _filter = v),
              ),
              if (list.isEmpty)
                EmptyState(
                  icon: CupertinoIcons.doc_text,
                  message: l.noOrders,
                  // Filtr tanlanmagan va zakaz yo'q bo'lsa — darhol yaratish.
                  actionLabel: canManage && _filter == null ? l.newOrder : null,
                  onAction: canManage && _filter == null
                      ? () => showOrderForm(context)
                      : null,
                ),
              for (final o in list)
                _OrderCard(
                  order: o,
                  title: catalog == null
                      ? ''
                      : productLabel(context, catalog, modelId: o.modelId),
                  branch: canSeeAllBranches && o.branchId != null
                      ? branchName(context, o.branchId!, branches)
                      : null,
                  today: today,
                  onTap: () => context.push(Routes.order(o.id)),
                  onLongPress: canManage
                      ? () => _delete(
                          o,
                          catalog == null
                              ? ''
                              : productLabel(
                                  context,
                                  catalog,
                                  modelId: o.modelId,
                                ),
                        )
                      : null,
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Zakaz qatori: nom + holat, mijoz, progress, son va muddat.
/// Eng muhimi (qaysi model, qaysi holatda) yuqorida.
class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.title,
    required this.today,
    required this.onTap,
    this.branch,
    this.onLongPress,
  });
  final Order order;
  final String title;
  final String? branch;
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final o = order;
    final overdue = o.isOverdue(today);
    final complete = o.plan <= o.ready;
    final progressColor = complete
        ? p.success
        : overdue
        ? p.danger
        : p.accent;
    final subtitle = [
      if (o.customerName != null && o.customerName!.trim().isNotEmpty)
        context.tr(o.customerName!),
      ?branch,
    ].join(' · ');
    return AppCard(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.title,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Pill(
                orderStatusLabel(l, o.status),
                color: orderStatusColor(context, o.status),
              ),
            ],
          ),
          if (subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.xs),
              child: Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: AppFont.body, color: p.muted),
              ),
            ),
          const SizedBox(height: AppSpace.md),
          ProgressLine(percent: o.percent, color: progressColor),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${o.ready} / ${l.pcsShort(o.plan)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.bodyLarge,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              // Qisqa matn: chapdagi asosiy son joyni ko'proq oladi.
              Text(
                complete
                    ? l.orderComplete
                    : l.orderLeft(l.pcsShort(o.plan - o.ready)),
                maxLines: 1,
                style: TextStyle(
                  fontSize: AppFont.label,
                  fontWeight: FontWeight.w600,
                  color: complete
                      ? p.success
                      : overdue
                      ? p.danger
                      : p.muted,
                ),
              ),
            ],
          ),
          if (o.deadline != null || o.sold > 0) ...[
            const SizedBox(height: AppSpace.sm),
            // Joy yetmasa "Sotildi" keyingi qatorga tushadi (kesilmaydi).
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpace.md,
                runSpacing: AppSpace.xs,
                children: [
                  if (o.deadline != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          overdue
                              ? CupertinoIcons.exclamationmark_triangle_fill
                              : CupertinoIcons.calendar,
                          size: AppIcon.sm,
                          color: overdue ? p.danger : p.muted,
                        ),
                        const SizedBox(width: AppSpace.xs),
                        Flexible(
                          child: Text(
                            overdue
                                ? '${shortDate(o.deadline!)} · ${l.overdue}'
                                : shortDate(o.deadline!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFont.label,
                              fontWeight: overdue
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: overdue ? p.danger : p.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (o.sold > 0)
                    Text(
                      l.soldPieces(o.sold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: AppFont.label, color: p.muted),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> showOrderForm(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const _OrderForm(),
);

class _OrderForm extends ConsumerStatefulWidget {
  const _OrderForm();

  @override
  ConsumerState<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends ConsumerState<_OrderForm> {
  String? _photo;
  DateTime? _deadline;
  bool _busy = false;

  /// Zakaz filiali. Filialga biriktirilgan foydalanuvchida o'zinikiga qo'yiladi
  /// (tanlanmaydi); bos va filialsiz adminda tanlanadi.
  late int? _branch = _ownBranch;

  int? get _ownBranch {
    final a = ref.read(authProvider);
    if (a is! AuthLoggedIn) return null;
    if (a.user.role == Role.bos || a.user.role == Role.admin) return null;
    final b = a.user.branch;
    return b == null || b == 0 ? null : b;
  }

  bool get _canPickBranch {
    final auth = ref.read(authProvider);
    return ref.read(apiModeProvider) &&
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
  }

  final _modelName = TextEditingController();
  final _plan = TextEditingController();
  final _customer = TextEditingController();
  final _note = TextEditingController();

  /// Rang qatorlari: rang + son. Bo'lsa, umumiy son ularning yig'indisi.
  final _rows = <({int? color, TextEditingController qty})>[];

  /// O'chirilgan qatorlar controlleri (forma yopilganda dispose qilinadi).
  final _removed = <TextEditingController>[];

  int get _rowsTotal =>
      _rows.fold(0, (a, r) => a + (int.tryParse(r.qty.text) ?? 0));

  int? get _planValue => _rows.isEmpty ? int.tryParse(_plan.text) : _rowsTotal;

  @override
  void dispose() {
    for (final c in [for (final r in _rows) r.qty, ..._removed]) {
      c.dispose();
    }
    _modelName.dispose();
    _plan.dispose();
    _customer.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = tashkentToday();
    final d = await showDatePicker(
      context: context,
      initialDate: _deadline ?? today.add(const Duration(days: 14)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 730)),
    );
    if (d != null) setState(() => _deadline = DateTime(d.year, d.month, d.day));
  }

  /// Yozilgan raqam yoki nom bo'yicha modelni topadi, yo'q bo'lsa yangisini
  /// ochadi. Rasm tanlangan bo'lsa, modelga yuklanadi.
  Future<int> _resolveModel() async {
    final name = _modelName.text.trim();
    final repo = ref.read(catalogRepositoryProvider);
    final models = (ref.read(catalogProvider).value?.models ?? const [])
        .where(
          (m) => m.branchId == null || _branch == null || m.branchId == _branch,
        )
        .toList();
    int? id = models
        .where((m) => m.name.trim().toLowerCase() == name.toLowerCase())
        .firstOrNull
        ?.id;
    id ??= await repo.saveModel(CatalogItem(0, name, branchId: _branch));
    if (id == 0) {
      final fresh = await ref.refresh(catalogProvider.future);
      id = fresh.models
          .where((m) => m.name.trim().toLowerCase() == name.toLowerCase())
          .firstOrNull
          ?.id;
    }
    if (id == null || id == 0) throw const ApiException(status: 400);
    if (_photo != null) {
      // Rasm yuklanmasa ham zakaz saqlanadi — xato keyin ko'rsatiladi.
      try {
        await repo.setModelPhoto(id, _photo!);
      } on Object catch (e) {
        _photoError = e;
      }
    }
    return id;
  }

  Object? _photoError;

  Future<void> _pickPhoto() async {
    final path = await pickModelPhotoPath(context);
    if (path != null && mounted) setState(() => _photo = path);
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    _photoError = null;
    try {
      if (_canPickBranch) {
        final branches = await ref.read(branchesProvider.future);
        if (_branch == null || !branches.any((b) => b.id == _branch)) {
          if (mounted) context.toast(context.l10n.branchRequired);
          return;
        }
      }
      final auth = ref.read(authProvider);
      if (auth is AuthLoggedIn &&
          auth.user.role != Role.bos &&
          auth.user.role != Role.admin &&
          auth.user.branch == null) {
        if (mounted) context.toast(context.l10n.branchNotAssigned);
        return;
      }
      final modelId = await _resolveModel();
      // Zakaz formasida tur tanlanmaydi: server har qatorga tur talab qiladi,
      // shuning uchun katalogdagi birinchi tur olinadi. Katalog yuklanmaguncha
      // Saqlash o'chiq (build), aks holda rang qatorlari jim tashlanardi.
      final typeId =
          ref.read(catalogProvider).value?.types.firstOrNull?.id ?? 0;
      if (_rows.isNotEmpty && typeId == 0) {
        throw const ApiException(status: 400);
      }
      await ref
          .read(orderRepositoryProvider)
          .create(
            modelId: modelId,
            plan: _planValue!,
            lines: [
              // Server har qatorga mahsulot turini talab qiladi.
              if (typeId != 0)
                for (final r in _rows)
                  if ((int.tryParse(r.qty.text) ?? 0) > 0)
                    OrderLine(
                      typeId: typeId,
                      colorId: r.color,
                      plan: int.parse(r.qty.text),
                      ready: 0,
                    ),
            ],
            branchId: _branch,
            customerName: _customer.text.trim().isEmpty
                ? null
                : _customer.text.trim(),
            deadline: _deadline,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          );
      if (!mounted) return;
      final photoError = _photoError;
      Navigator.pop(context);
      if (photoError == null) {
        context.toast(context.l10n.saved);
      } else {
        context.toastError(photoError);
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final plan = _planValue;
    final catalog = ref.watch(catalogProvider).value;
    final branchState = ref.watch(branchesProvider);
    final colors = catalog?.colors ?? const [];
    final selectedBranchValid =
        !_canPickBranch ||
        (branchState.value?.any((b) => b.id == _branch) ?? false);
    final canSave =
        _modelName.text.trim().isNotEmpty &&
        plan != null &&
        plan > 0 &&
        selectedBranchValid &&
        catalog != null;
    // Klaviatura ochilganda forma uning ustida qoladi; Saqlash tugmasi doim
    // pastda (bosh barmoq yetadigan joyda), maydonlar esa skroll bo'ladi.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                0,
                AppSpace.xl,
                AppSpace.md,
              ),
              child: Text(
                l.newOrder,
                style: TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: context.appPalette.text,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xl,
                  AppSpace.xs,
                  AppSpace.xl,
                  AppSpace.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Filial (faqat bos/admin): model shu filialdan qidiriladi.
                    if (_canPickBranch) ...[
                      _FieldLabel(l.branchLabel),
                      branchState.when(
                        data: (branches) => branches.isEmpty
                            ? Text(
                                l.branchUnavailable,
                                style: TextStyle(
                                  fontSize: AppFont.body,
                                  color: context.appPalette.muted,
                                ),
                              )
                            : ChoiceGroup<int>(
                                choices: [
                                  for (final b in branches)
                                    Choice(
                                      b.id,
                                      branchName(context, b.id, branches),
                                    ),
                                ],
                                value: _branch,
                                onChanged: (v) => setState(() => _branch = v),
                              ),
                        error: (_, _) => Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => ref.invalidate(branchesProvider),
                            icon: const Icon(CupertinoIcons.refresh),
                            label: Text(l.retry),
                          ),
                        ),
                        loading: () => const LinearProgressIndicator(),
                      ),
                      const SizedBox(height: AppSpace.xl),
                    ],
                    // 2. Model va uning rasmi.
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _modelName,
                            autofocus: true,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: l.modelCodeOrName,
                              hintText: l.modelCodeHint,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpace.md),
                        _PhotoButton(
                          photo: _photo,
                          label: l.addPhoto,
                          onTap: _pickPhoto,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                    // 3. Soni: umumiy yoki ranglar bo'yicha.
                    if (_rows.isEmpty)
                      TextField(
                        controller: _plan,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(labelText: l.planQty),
                      )
                    else
                      InputDecorator(
                        decoration: InputDecoration(labelText: l.planByColors),
                        child: Text(
                          '$_rowsTotal',
                          style: const TextStyle(
                            fontSize: AppFont.titleLarge,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    for (final (i, r) in _rows.indexed)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.md),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: DropdownButtonFormField<int>(
                                // Qator o'chirilganda qolganlari o'z rangini
                                // saqlasin.
                                key: ObjectKey(r.qty),
                                initialValue: r.color,
                                isExpanded: true,
                                decoration: InputDecoration(labelText: l.color),
                                items: [
                                  for (final c in colors)
                                    DropdownMenuItem(
                                      value: c.id,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: AppSpace.lg,
                                            height: AppSpace.lg,
                                            decoration: BoxDecoration(
                                              color:
                                                  c.color ??
                                                  context.appPalette.fill,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color:
                                                    context.appPalette.outline,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppSpace.sm),
                                          Flexible(
                                            child: Text(
                                              context.tr(c.name),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                                onChanged: (v) => setState(
                                  () => _rows[i] = (color: v, qty: r.qty),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpace.md),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: r.qty,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: l.planQty,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l.delete,
                              constraints: const BoxConstraints(
                                minWidth: kMinTap,
                                minHeight: kMinTap,
                              ),
                              onPressed: () => setState(
                                () => _removed.add(_rows.removeAt(i).qty),
                              ),
                              icon: Icon(
                                CupertinoIcons.minus_circle_fill,
                                color: context.appPalette.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(kMinTap, kMinTap),
                        ),
                        onPressed: colors.isEmpty
                            ? null
                            : () => setState(
                                () => _rows.add((
                                  color: null,
                                  qty: TextEditingController(),
                                )),
                              ),
                        icon: const Icon(CupertinoIcons.add_circled),
                        label: Text(
                          l.addColor,
                          style: const TextStyle(fontSize: AppFont.body),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                    // 4. Mijoz, muddat va izoh (ixtiyoriy).
                    TextField(
                      controller: _customer,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.customerName),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    _DateField(
                      label: l.deadline,
                      value: _deadline == null ? null : shortDate(_deadline!),
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: AppSpace.lg),
                    TextField(
                      controller: _note,
                      maxLength: 255,
                      minLines: 1,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l.note,
                        counterText: '',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                AppSpace.sm,
                AppSpace.xl,
                AppSpace.lg,
              ),
              child: AppButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                busy: _busy,
                onPressed: canSave ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Forma ichidagi kichik sarlavha (masalan, "Filial").
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.sm),
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppFont.body,
        fontWeight: FontWeight.w600,
        color: context.appPalette.text,
      ),
    ),
  );
}

/// Sana maydoni: matn maydonlari bilan bir xil ko'rinishda, bosilsa
/// kalendar ochiladi.
class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.onTap, this.value});
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: InputDecorator(
      isEmpty: value == null,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: Icon(
          CupertinoIcons.calendar,
          color: context.appPalette.accent,
        ),
      ),
      child: Text(
        value ?? '',
        style: TextStyle(
          fontSize: AppFont.body,
          color: context.appPalette.text,
        ),
      ),
    ),
  );
}

/// Model rasmi: bo'sh bo'lsa kamera belgisi, tanlansa kichik rasm.
class _PhotoButton extends StatelessWidget {
  const _PhotoButton({
    required this.photo,
    required this.label,
    required this.onTap,
  });
  final String? photo;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const side = kMinTap + AppSpace.sm;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: context.appPalette.surface2,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: side,
            child: photo == null
                ? Icon(
                    CupertinoIcons.camera,
                    size: AppIcon.lg,
                    color: context.appPalette.accent,
                  )
                : PickedPhoto(photo!, height: side),
          ),
        ),
      ),
    );
  }
}
