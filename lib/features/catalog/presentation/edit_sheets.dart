import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../sotuv/data/sale_repository.dart';
import '../../sotuv/domain/sale_models.dart';
import '../../../core/theme/tokens.dart';

const _palette = <Color>[
  Color(0xFFFFFFFF),
  Color(0xFF1C1C1E),
  Color(0xFF8E8E93),
  Color(0xFFFF3B30),
  Color(0xFFFF9FC6),
  Color(0xFFFF9500),
  Color(0xFFFFCC00),
  Color(0xFF34C759),
  Color(0xFF007AFF),
  Color(0xFF1F3A93),
  Color(0xFFAF52DE),
  Color(0xFF8B5A2B),
  Color(0xFFF5E6C8),
];

/// Mijoz nomini o'zgartirish yoki o'chirish.
Future<void> editCustomer(BuildContext context, Customer c) => _show(
  context,
  _NameSheet(
    title: context.tr(c.name),
    label: context.l10n.customerName,
    initial: c.name,
    deleteQuestion: context.l10n.deleteQuestionNamed(context.tr(c.name)),
    onSave: (ref, name, _) =>
        ref.read(saleRepositoryProvider).renameCustomer(c.id, name),
    onDelete: (ref) => ref.read(saleRepositoryProvider).deleteCustomer(c.id),
  ),
);

/// Rang va qism hamma filialga umumiy: mavjudini o'zgartirish/o'chirish
/// faqat bos va adminda. Yangi rang qo'shish hammaga ochiq.
bool _sharedEditor(BuildContext context) {
  final auth = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(authProvider);
  final ok =
      auth is AuthLoggedIn &&
      (auth.user.role == Role.bos || auth.user.role == Role.admin);
  if (!ok) context.toast(context.l10n.onlyBossEdits);
  return ok;
}

/// Rang qo'shish ([c] null) yoki tahrirlash / o'chirish.
Future<void> editColor(BuildContext context, [CatalogItem? c]) async {
  if (c != null && !_sharedEditor(context)) return;
  return _show(
    context,
    _NameSheet(
      title: c == null ? context.l10n.addColor : context.tr(c.name),
      label: context.l10n.color,
      initial: c?.name ?? '',
      initialColor: c?.color ?? _palette.first,
      deleteQuestion: c == null
          ? null
          : context.l10n.deleteQuestionNamed(context.tr(c.name)),
      onSave: (ref, name, color) => ref
          .read(catalogRepositoryProvider)
          .saveColor(CatalogItem(c?.id ?? 0, name, color: color)),
      onDelete: c == null
          ? null
          : (ref) => ref.read(catalogRepositoryProvider).deleteColor(c.id),
    ),
  );
}

/// Qismni (mahsulot turi) tahrirlash yoki o'chirish.
Future<void> editType(BuildContext context, CatalogItem t) async {
  if (!_sharedEditor(context)) return;
  return _show(
    context,
    _NameSheet(
      title: context.tr(t.name),
      label: context.l10n.partLabel,
      initial: t.name,
      deleteQuestion: context.l10n.deleteQuestionNamed(context.tr(t.name)),
      onSave: (ref, name, _) =>
          ref.read(catalogRepositoryProvider).renameType(t.id, name),
      onDelete: (ref) => ref.read(catalogRepositoryProvider).deleteType(t.id),
    ),
  );
}

Future<void> _show(BuildContext context, Widget sheet) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => sheet,
    );

class _NameSheet extends ConsumerStatefulWidget {
  const _NameSheet({
    required this.title,
    required this.label,
    required this.initial,
    required this.onSave,
    this.initialColor,
    this.deleteQuestion,
    this.onDelete,
  });
  final String title;
  final String label;
  final String initial;
  final Color? initialColor;
  final String? deleteQuestion;
  final Future<void> Function(WidgetRef ref, String name, Color? color) onSave;
  final Future<void> Function(WidgetRef ref)? onDelete;

  @override
  ConsumerState<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends ConsumerState<_NameSheet> {
  late final _name = TextEditingController(text: widget.initial);
  late Color? _color = widget.initialColor;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      Navigator.pop(context);
      context.toast(done);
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
          widget.deleteQuestion!,
          confirmLabel: l.delete,
        ) ||
        !mounted) {
      return;
    }
    await _run(() => widget.onDelete!(ref), l.deleted);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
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
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: AppFont.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              TextField(
                controller: _name,
                autofocus: widget.initial.isEmpty,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: widget.label),
              ),
              if (widget.initialColor != null) ...[
                const SizedBox(height: AppSpace.lg),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final c in _palette)
                      GestureDetector(
                        onTap: () => setState(() => _color = c),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _color == c
                                  ? context.appPalette.accent
                                  : context.appPalette.outline,
                              width: _color == c ? 4 : 1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpace.lg),
              AppButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                busy: _busy,
                onPressed: _name.text.trim().isEmpty
                    ? null
                    : () => _run(
                        () => widget.onSave(ref, _name.text.trim(), _color),
                        l.saved,
                      ),
              ),
              if (widget.onDelete != null) ...[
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
