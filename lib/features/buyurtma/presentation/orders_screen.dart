import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/network/api_exception.dart';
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final isBos = state is AuthLoggedIn && state.user.role == Role.bos;
    final orders = ref.watch(ordersProvider);
    final catalog = ref.watch(catalogProvider).value;
    final today = tashkentToday();

    return AppShell(
      title: l.orders,
      activePath: Routes.orders,
      fab: isBos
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
          final list = all
              .where((o) => _filter == null || o.status == _filter)
              .toList();
          return PageList(
            onRefresh: () => ref.invalidate(ordersProvider),
            withFab: isBos,
            children: [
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
                GoldCard(
                  onTap: () => context.push(Routes.order(o.id)),
                  onLongPress: isBos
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
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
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
                        ],
                      ),
                      if (o.customerName != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            context.tr(o.customerName!),
                            style: TextStyle(color: context.appPalette.muted),
                          ),
                        ),
                      const SizedBox(height: 12),
                      ProgressLine(percent: o.percent),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${l.ready}: ${l.pcsShort(o.ready)} / ${l.pcsShort(o.plan)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${l.sold}: ${l.pcsShort(o.sold)}',
                            style: TextStyle(
                              fontSize: 16,
                              color: context.appPalette.muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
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
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            shortDate(o.deadline!),
                            style: TextStyle(
                              fontSize: 16,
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
  final _modelName = TextEditingController();
  final _plan = TextEditingController();
  final _customer = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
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
    final models = ref.read(catalogProvider).value?.models ?? const [];
    int? id = models
        .where((m) => m.name.trim().toLowerCase() == name.toLowerCase())
        .firstOrNull
        ?.id;
    id ??= await repo.saveModel(CatalogItem(0, name));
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
      final modelId = await _resolveModel();
      await ref
          .read(orderRepositoryProvider)
          .create(
            modelId: modelId,
            plan: int.parse(_plan.text),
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
    final plan = int.tryParse(_plan.text);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.newOrder,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
            const SizedBox(height: 14),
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
            const SizedBox(height: 16),
            TextField(
              controller: _plan,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.planQty),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _customer,
              decoration: InputDecoration(labelText: l.customerName),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(CupertinoIcons.calendar),
              label: Text(
                _deadline == null ? l.deadline : shortDate(_deadline!),
              ),
            ),
            const SizedBox(height: 12),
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
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _pickPhoto,
                  child: Container(
                    width: 56,
                    height: 56,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: context.appPalette.fill,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _photo == null || kIsWeb
                        ? Icon(
                            CupertinoIcons.camera,
                            color: context.appPalette.accent,
                          )
                        : Image.file(File(_photo!), fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GoldButton(
              label: l.save,
              icon: CupertinoIcons.checkmark,
              busy: _busy,
              onPressed:
                  _modelName.text.trim().isNotEmpty && plan != null && plan > 0
                  ? _save
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
