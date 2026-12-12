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
              if (list.isEmpty) const EmptyState(),
              for (final o in list)
                AppCard(
                  onTap: () => context.push(Routes.order(o.id)),
                  onLongPress: canManage
                      ? () async {
                          if (!await confirmDialog(
                                context,
                                l.deleteQuestionNamed(
                                  catalog == null
                                      ? ''
                                      : productLabel(
                                          context,
                                          catalog,
                                          modelId: o.modelId,
                                        ),
                                ),
                                confirmLabel: l.delete,
                              ) ||
                              !context.mounted) {
                            return;
                          }
                          try {
                            await ref
                                .read(orderRepositoryProvider)
                                .delete(o.id);
                            if (context.mounted) context.toast(l.deleted);
                          } catch (e) {
                            if (context.mounted) context.toastError(e);
                          }
                        }
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        catalog == null
                            ? ''
                            : productLabel(
                                context,
                                catalog,
                                modelId: o.modelId,
                              ),
                        style: const TextStyle(
                          fontSize: AppFont.title,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (o.isOverdue(today))
                            Pill(
                              l.overdue,
                              color: context.appPalette.danger,
                              icon:
                                  CupertinoIcons.exclamationmark_triangle_fill,
                            ),
                          Pill(
                            orderStatusLabel(l, o.status),
                            color: orderStatusColor(context, o.status),
                          ),
                          if (o.branchId != null &&
                              state is AuthLoggedIn &&
                              (state.user.role == Role.bos ||
                                  state.user.role == Role.admin))
                            Pill(
                              branchName(
                                context,
                                o.branchId!,
                                ref.watch(branchesProvider).value,
                              ),
                              color: context.appPalette.muted,
                            ),
                        ],
                      ),
                      if (o.customerName != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpace.xxs),
                          child: Text(
                            context.tr(o.customerName!),
                            style: TextStyle(color: context.appPalette.muted),
                          ),
                        ),
                      const SizedBox(height: AppSpace.md),
                      ProgressLine(percent: o.percent),
                      const SizedBox(height: AppSpace.sm),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${l.ready}: ${l.pcsShort(o.ready)} / ${l.pcsShort(o.plan)}',
                              style: const TextStyle(
                                fontSize: AppFont.label,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${l.sold}: ${l.pcsShort(o.sold)}',
                            style: TextStyle(
                              fontSize: AppFont.label,
                              color: context.appPalette.muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Pill(
                          o.plan > o.ready
                              ? l.orderLeft(l.pcsShort(o.plan - o.ready))
                              : l.orderComplete,
                          color: o.plan <= o.ready
                              ? context.appPalette.success
                              : o.isOverdue(today)
                              ? context.appPalette.danger
                              : context.appPalette.accent,
                          icon: o.plan <= o.ready
                              ? CupertinoIcons.checkmark_circle_fill
                              : o.isOverdue(today)
                              ? CupertinoIcons.exclamationmark_triangle_fill
                              : CupertinoIcons.clock,
                        ),
                      ),
                      if (o.deadline != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpace.xs),
                          child: Text(
                            shortDate(o.deadline!),
                            style: TextStyle(
                              fontSize: AppFont.label,
                              color: context.appPalette.muted,
                            ),
                          ),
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

Future<void> showOrderForm(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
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
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
              l.newOrder,
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            TextField(
              controller: _modelName,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.modelCodeOrName,
                hintText: l.modelCodeHint,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            if (_rows.isEmpty)
              TextField(
                controller: _plan,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                        // Qator o'chirilganda qolganlari o'z rangini saqlasin.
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
                                  CircleAvatar(
                                    radius: 8,
                                    backgroundColor:
                                        c.color ?? context.appPalette.fill,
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
                        onChanged: (v) =>
                            setState(() => _rows[i] = (color: v, qty: r.qty)),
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
                        decoration: InputDecoration(labelText: l.planQty),
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          setState(() => _removed.add(_rows.removeAt(i).qty)),
                      icon: const Icon(CupertinoIcons.minus_circle),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: colors.isEmpty
                    ? null
                    : () => setState(
                        () => _rows.add((
                          color: null,
                          qty: TextEditingController(),
                        )),
                      ),
                icon: const Icon(CupertinoIcons.add_circled),
                label: Text(l.addColor),
              ),
            ),
            if (_canPickBranch) ...[
              const SizedBox(height: AppSpace.md),
              Text(
                l.branchLabel,
                style: const TextStyle(
                  fontSize: AppFont.body,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpace.md),
              branchState.when(
                data: (branches) => branches.isEmpty
                    ? Text(l.branchUnavailable)
                    : ChoiceGroup<int>(
                        choices: [
                          for (final b in branches)
                            Choice(b.id, branchName(context, b.id, branches)),
                        ],
                        value: _branch,
                        onChanged: (v) => setState(() => _branch = v),
                      ),
                error: (_, _) => TextButton.icon(
                  onPressed: () => ref.invalidate(branchesProvider),
                  icon: const Icon(CupertinoIcons.refresh),
                  label: Text(l.retry),
                ),
                loading: () => const LinearProgressIndicator(),
              ),
            ],
            const SizedBox(height: AppSpace.md),
            TextField(
              controller: _customer,
              decoration: InputDecoration(labelText: l.customerName),
            ),
            const SizedBox(height: AppSpace.md),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(CupertinoIcons.calendar),
              label: Text(
                _deadline == null ? l.deadline : shortDate(_deadline!),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    controller: _note,
                    maxLength: 255,
                    decoration: InputDecoration(
                      labelText: l.note,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                GestureDetector(
                  onTap: _pickPhoto,
                  child: Container(
                    width: 56,
                    height: 56,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: context.appPalette.fill,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: _photo == null
                        ? Icon(
                            CupertinoIcons.camera,
                            color: context.appPalette.accent,
                          )
                        : PickedPhoto(_photo!, height: 56),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            AppButton(
              label: l.save,
              icon: CupertinoIcons.checkmark,
              busy: _busy,
              onPressed:
                  _modelName.text.trim().isNotEmpty &&
                      plan != null &&
                      plan > 0 &&
                      selectedBranchValid &&
                      catalog != null
                  ? _save
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
