import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/user.dart';
import '../../features/ish_yozish/domain/work_models.dart';
import '../../l10n/app_localizations.dart';
import '../models/catalog.dart';
import '../network/api_exception.dart';
import '../sync/offline_writer.dart';
import '../storage/settings.dart';
import '../theme/app_colors.dart';
import '../utils/translit.dart';

extension L10nX on BuildContext {
  AppL10n get l10n => AppL10n.of(this);
  bool get isLatin => Localizations.localeOf(this).scriptCode != 'Cyrl';

  /// Serverdan kelgan (kirill) matnni joriy yozuvga moslaydi.
  String tr(String s) => isLatin ? Translit.toLatin(s) : s;

  void toast(String msg) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));

  String errorText(Object e) {
    if (e is QueuedWrite) return l10n.queued;
    if (e is! ApiException) return l10n.errUnknown;
    if (e.showsDetail) return tr(e.detail!);
    return switch (e.status) {
      0 => l10n.errNetwork,
      401 => l10n.errUnauthorized,
      404 => l10n.errNotFound,
      413 => l10n.errTooLarge,
      422 => l10n.errValidation,
      429 => l10n.errTooMany(e.retryAfter ?? 60),
      500 => l10n.errServer(e.errorId ?? '-'),
      503 => l10n.errDbDown,
      _ => e.detail != null ? tr(e.detail!) : l10n.errUnknown,
    };
  }

  void toastError(Object e) => toast(errorText(e));
}

String roleLabel(AppL10n l, Role r) => switch (r) {
  Role.bos => l.roleBos,
  Role.admin => l.roleAdmin,
  Role.boshqaruvchi => l.roleManager,
  Role.sotuvchi => l.roleSeller,
  Role.omborchi => l.roleWarehouse,
  Role.tikuvchi => l.roleTailor,
};

bool isWide(BuildContext c) => MediaQuery.sizeOf(c).width >= 720;

/// Asosiy tugma (iOS "filled").
class GoldButton extends StatelessWidget {
  const GoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.busy = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return Material(
      color: enabled
          ? context.appPalette.accent
          : context.appPalette.accent.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        highlightColor: Colors.black.withValues(alpha: 0.12),
        onTap: enabled ? onPressed : null,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: busy
              ? const CupertinoActivityIndicator(color: Colors.white)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: context.appPalette.onAccent, size: 22),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.appPalette.onAccent,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Oq karta (bosiladigan).
class GoldCard extends StatelessWidget {
  const GoldCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(16),
    this.selected = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsets padding;
  final bool selected;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: selected
          ? BorderSide(color: context.appPalette.accent, width: 2)
          : BorderSide.none,
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Til almashtirgich (kirill / lotin).
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    Widget seg(String t) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Text(
        t,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
    return CupertinoSlidingSegmentedControl<bool>(
      groupValue: s.isLatin,
      children: {false: seg('Ўзбекча'), true: seg('Oʻzbekcha')},
      onValueChanged: (v) {
        if (v != null) {
          ref.read(settingsProvider.notifier).setLocale(v ? kLatn : kCyrl);
        }
      },
    );
  }
}

/// Mijoz katta, bir qarashda o'qiladigan yozuvni xohlaydi: telefonda hamma
/// shrift 15%, planshetda 30% kattaroq (tizim sozlamasi ham hisobga olinadi,
/// lekin haddan oshmaydi).
class AppTextScale extends StatelessWidget {
  const AppTextScale({super.key, required this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final tablet = mq.size.shortestSide >= 600;
    final scale = (mq.textScaler.scale(1) * (tablet ? 1.3 : 1.15)).clamp(
      1.0,
      1.6,
    );
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(scale)),
      child: child ?? const SizedBox.shrink(),
    );
  }
}

/// Mahsulot nomi bir xil ko'rinishda: "Model 1 · Kofta · Qora · razmer 16".
/// Faqat raqamdan iborat model kodiga "Model" so'zi qo'shiladi.
String productLabel(
  BuildContext context,
  Catalog c, {
  int? modelId,
  int? typeId,
  String? part,
  int? colorId,
  int? sizeId,
}) {
  final l = context.l10n;
  final model = c.model(modelId).trim();
  final layers = LayerCalc.parse(part);
  final type = layers == null && part?.trim().isNotEmpty == true
      ? part!.trim()
      : c.type(typeId);
  final size = c.size(sizeId);
  return [
    if (model.isNotEmpty)
      RegExp(r'[A-Za-zА-Яа-яЁёЎўҚқҒғҲҳ]').hasMatch(model)
          ? context.tr(model)
          : l.modelNamed(model),
    if (type.isNotEmpty) context.tr(type),
    if (colorId != null && c.color(colorId).isNotEmpty)
      context.tr(c.color(colorId)),
    if (size.isNotEmpty) l.sizeNamed(context.tr(size)),
    if (layers != null) l.layersNote(layers.perLayer, layers.layers),
  ].join(' · ');
}
