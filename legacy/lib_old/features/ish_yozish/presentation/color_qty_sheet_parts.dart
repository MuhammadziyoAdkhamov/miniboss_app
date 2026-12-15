part of 'color_qty_sheet.dart';

/// Ro'yxat qatoridagi ajratuvchi chiziq boshlanishi: belgi + oraliqdan keyin.
const double _kRowIndent = AppSpace.lg + AppIcon.lg + AppSpace.md;

/// Rang bo'yicha son maydonining kengligi (5 xonali son sig'adi).
const double _kColorQtyWidth = 120;

/// Bichuv maydoni yorlig'i ("1 qavatdagi dona") to'liq sig'adigan eng kichik
/// kenglik: bundan tor bo'lsa maydonlar bittadan, ustma-ust turadi.
const double _kCutFieldMinWidth = 200;

/// Oyna sarlavhasi: model nomi, bichuvda — model rasmi ham.
class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title, this.modelId});
  final String title;

  /// Berilsa, sarlavha ostida model rasmi (bichuvchi nimani kesayotganini
  /// ko'rib turadi).
  final int? modelId;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: AppFont.headline,
            fontWeight: FontWeight.w700,
            color: context.appPalette.text,
          ),
        ),
        if (modelId case final id?) ...[
          const SizedBox(height: AppSpace.md),
          ModelPhoto(modelId: id, height: 120, editable: true),
        ],
      ],
    ),
  );
}

/// iOS "inset grouped" bo'lim: tepada sarlavha, ostida oq karta, pastda izoh.
class _Section extends StatelessWidget {
  const _Section({
    required this.child,
    this.title,
    this.footer,
    this.padding = const EdgeInsets.all(AppSpace.lg),
  });
  final String? title;
  final String? footer;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                0,
                AppSpace.xs,
                AppSpace.sm,
              ),
              child: Text(
                title!,
                style: TextStyle(
                  fontSize: AppFont.title,
                  fontWeight: FontWeight.w700,
                  color: p.text,
                ),
              ),
            ),
          Material(
            color: p.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            clipBehavior: Clip.antiAlias,
            child: Padding(padding: padding, child: child),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                AppSpace.sm,
                AppSpace.xs,
                0,
              ),
              child: Text(
                footer!,
                style: TextStyle(fontSize: AppFont.caption, color: p.muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tanlanadigan qator (qism): chapda belgi, o'rtada nom, o'ngda qoldiq.
/// Bosish — tanlash, bosib turish — tahrirlash.
class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.title,
    required this.selected,
    required this.multi,
    required this.onTap,
    this.onLongPress,
    this.trailing,
  });
  final String title;
  final bool selected;

  /// Bir nechtasini tanlash mumkin — kvadrat belgi, aks holda doira.
  final bool multi;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Oldingi bosqichdan qolgani ("qoldi 120 ta").
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final icon = switch ((multi, selected)) {
      (true, true) => CupertinoIcons.checkmark_square_fill,
      (true, false) => CupertinoIcons.square,
      (false, true) => CupertinoIcons.checkmark_circle_fill,
      (false, false) => CupertinoIcons.circle,
    };
    return Semantics(
      checked: selected,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        onLongPress: onLongPress == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onLongPress!();
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.md,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: AppIcon.lg,
                  color: selected ? p.accent : p.chevron,
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFont.title,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: p.text,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpace.sm),
                  Text(
                    trailing!,
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      fontWeight: FontWeight.w700,
                      color: p.success,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ro'yxat ichidagi harakat qatori: "Yangi qism", "Rasm qo'shish", "O'chirish".
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.busy = false,
    this.danger = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final color = onTap == null && !busy
        ? p.muted
        : danger
        ? p.danger
        : p.accent;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          child: Row(
            children: [
              SizedBox(
                width: AppIcon.lg,
                child: busy
                    ? const CupertinoActivityIndicator()
                    : Icon(icon, size: AppIcon.md, color: color),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.bodyLarge,
                    fontWeight: FontWeight.w600,
                    color: color,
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

/// Rang tugmasi: rangli doira, nom va (bo'lsa) qoldiq. Bir nechtasi tanlanadi.
class _ColorChip extends StatelessWidget {
  const _ColorChip({
    required this.item,
    required this.selected,
    required this.onTap,
    this.onLongPress,
    this.count,
  });
  final CatalogItem item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Shu rangdan qolgani ("qoldi 120 ta") — oldingi bosqich yozgan bo'lsa.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final fg = selected ? p.onAccent : p.text;
    return Semantics(
      checked: selected,
      child: Material(
        color: selected ? p.accent : p.fill,
        borderRadius: BorderRadius.circular(AppRadius.round),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.round),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          onLongPress: onLongPress == null
              ? null
              : () {
                  HapticFeedback.mediumImpact();
                  onLongPress!();
                },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinTap),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.sm,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ColorDot(item.color, onAccent: selected),
                  const SizedBox(width: AppSpace.sm),
                  Flexible(
                    child: Text(
                      context.tr(item.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: AppSpace.sm),
                    Text(
                      count!,
                      style: TextStyle(
                        fontSize: AppFont.label,
                        fontWeight: FontWeight.w700,
                        color: selected ? p.onAccent : p.success,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rangli doira (rang tanlash va rang bo'yicha son qatorlarida).
class _ColorDot extends StatelessWidget {
  const _ColorDot(this.color, {this.onAccent = false});
  final Color? color;

  /// Ko'k (tanlangan) fonda — oq hoshiya.
  final bool onAccent;

  @override
  Widget build(BuildContext context) => Container(
    width: AppIcon.lg,
    height: AppIcon.lg,
    decoration: BoxDecoration(
      color: color ?? context.appPalette.surface2,
      shape: BoxShape.circle,
      border: Border.all(
        color: onAccent ? Colors.white : context.appPalette.outline,
        width: 1.5,
      ),
    ),
  );
}

/// "+ Rang qo'shish" — rang tugmalari qatorida, ular bilan bir xil balandlikda.
class _AddChip extends StatelessWidget {
  const _AddChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Material(
      color: p.accent.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(AppRadius.round),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.round),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinTap),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.add, size: AppIcon.sm, color: p.accent),
                const SizedBox(width: AppSpace.xs),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      fontWeight: FontWeight.w600,
                      color: p.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Asosiy son maydoni: katta raqam, ko'p yozilsa — qizil hoshiya.
/// Tez qo'shish: +10 / +14 / +15 sonni ustiga qo'shadi (pachka sanog'i).
class _QuickAdd extends StatelessWidget {
  const _QuickAdd({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final VoidCallback onChanged;

  void _add(int n) {
    final sum = (int.tryParse(controller.text) ?? 0) + n;
    // Maydon 5 xonagacha.
    controller.text = '${sum > 99999 ? 99999 : sum}';
    onChanged();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, n) in const [10, 14, 15].indexed) ...[
        if (i > 0) const SizedBox(width: AppSpace.sm),
        Expanded(
          child: OutlinedButton(
            key: ValueKey('quick_$n'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, kMinTap),
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              _add(n);
            },
            child: Text(
              '+$n',
              style: const TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

class _QtyField extends StatelessWidget {
  const _QtyField({
    required this.controller,
    required this.focusNode,
    required this.autofocus,
    required this.over,
    required this.onChanged,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;
  final bool over;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final danger = over
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(color: p.danger, width: 2),
          )
        : null;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(5),
      ],
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: AppFont.display,
        fontWeight: FontWeight.w700,
        color: over ? p.danger : p.text,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        hintText: '0',
        hintStyle: TextStyle(
          fontSize: AppFont.display,
          fontWeight: FontWeight.w700,
          color: p.muted,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        enabledBorder: danger,
        focusedBorder: danger,
      ),
      onChanged: (_) => onChanged(),
    );
  }
}

/// Bir nechta rang tanlanganda — har rangning o'z soni (bo'sh qolsa umumiy son).
class _ColorQtyRow extends StatelessWidget {
  const _ColorQtyRow({
    required this.name,
    required this.color,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });
  final String name;
  final Color? color;
  final TextEditingController controller;
  final String hint;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: Row(
        children: [
          _ColorDot(color),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFont.bodyLarge,
                fontWeight: FontWeight.w600,
                color: p.text,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          SizedBox(
            width: _kColorQtyWidth,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppFont.titleLarge,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: p.muted,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: AppSpace.md,
                ),
              ),
              onChanged: (_) => onChanged(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Raqam maydoni (mato kg, qavat, metr...): butun yoki kasr son.
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.onChanged,
    this.suffix,
    this.decimal = false,
    this.large = false,
    this.error,
  });
  final TextEditingController controller;
  final String label;
  final VoidCallback onChanged;
  final String? suffix;
  final bool decimal;

  /// Asosiy qiymat (mato kg) — kattaroq raqam.
  final bool large;
  final String? error;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
    inputFormatters: [
      decimal
          ? FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
          : FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(8),
    ],
    style: TextStyle(
      fontSize: large ? AppFont.headline : AppFont.title,
      fontWeight: large ? FontWeight.w700 : FontWeight.w600,
      color: context.appPalette.text,
    ),
    decoration: InputDecoration(
      labelText: label,
      suffixText: suffix,
      errorText: error,
      errorStyle: const TextStyle(fontSize: AppFont.caption),
    ),
    onChanged: (_) => onChanged(),
  );
}

/// Son ostida: qayerdan nechta kelgan, nechtasi yozilgan va qancha qoldi.
/// Ko'p yozilsa — qizil, saqlash tugmasi o'chadi.
class _ChainInfo extends StatelessWidget {
  const _ChainInfo({
    required this.from,
    required this.part,
    required this.came,
    required this.done,
    required this.left,
    required this.over,
  });
  final String from;
  final String part;
  final int came;
  final int done;
  final int left;
  final bool over;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final color = over || left == 0 ? p.danger : p.success;
    return Container(
      margin: const EdgeInsets.only(top: AppSpace.md),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Eng muhimi — qancha yozish mumkin; tafsilot ostida.
          Text(
            over
                ? l.chainOnlyLeft(left)
                : left == 0
                ? l.chainNoneLeft(from)
                : l.chainLeft(left),
            style: TextStyle(
              fontSize: AppFont.title,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            [
              if (part.isNotEmpty) part,
              // Generatsiya qilingan imzo: (came, done, from).
              l.chainCame(came, done, from),
            ].join(' · '),
            style: TextStyle(fontSize: AppFont.label, color: p.muted),
          ),
        ],
      ),
    );
  }
}

/// Bichuv "Qo'shimcha": yig'iq turadi, ochilsa qavat, bir qavatdagi dona,
/// mato metr va buklangan eni. Taxmin va farq darhol ko'rinadi.
class _CutFields extends StatelessWidget {
  const _CutFields({
    required this.layers,
    required this.perLayer,
    required this.meters,
    required this.width,
    required this.actual,
    required this.estimate,
    required this.onChanged,
  });
  final TextEditingController layers;
  final TextEditingController perLayer;
  final TextEditingController meters;
  final TextEditingController width;
  final int actual;
  final int? estimate;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final est = estimate;
    final diff = est == null || actual <= 0 ? null : actual - est;
    final fields = [
      _NumberField(
        controller: layers,
        label: l.layersCount,
        onChanged: onChanged,
      ),
      _NumberField(
        controller: perLayer,
        label: l.perLayerCount,
        onChanged: onChanged,
      ),
      _NumberField(
        controller: meters,
        label: l.fabricMeters,
        suffix: l.meter,
        decimal: true,
        onChanged: onChanged,
      ),
      _NumberField(
        controller: width,
        label: l.foldedWidth,
        suffix: l.cm,
        decimal: true,
        onChanged: onChanged,
      ),
    ];
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      shape: const Border(),
      collapsedShape: const Border(),
      childrenPadding: const EdgeInsets.only(bottom: AppSpace.lg),
      title: Text(
        l.cutDetails,
        style: TextStyle(
          fontSize: AppFont.bodyLarge,
          fontWeight: FontWeight.w600,
          color: p.text,
        ),
      ),
      subtitle: est == null
          ? null
          : Text(
              l.cutEstimate(est),
              style: TextStyle(fontSize: AppFont.label, color: p.muted),
            ),
      children: [
        // Keng joyda ikki ustun, tor telefonda bittadan.
        LayoutBuilder(
          builder: (context, box) {
            final half = (box.maxWidth - AppSpace.md) / 2;
            final w = half >= _kCutFieldMinWidth ? half : box.maxWidth;
            return Wrap(
              spacing: AppSpace.md,
              runSpacing: AppSpace.md,
              children: [for (final f in fields) SizedBox(width: w, child: f)],
            );
          },
        ),
        if (est != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.md),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                diff == null
                    ? l.cutEstimate(est)
                    : '${l.cutEstimate(est)} · '
                          '${l.cutDiff(diff > 0 ? '+$diff' : '$diff')}',
                style: TextStyle(
                  fontSize: AppFont.bodyLarge,
                  fontWeight: FontWeight.w700,
                  color: diff != null && diff < 0 ? p.danger : p.text,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Pastki qotgan panel: yagona asosiy tugma. Nega bosilmasligi (qism
/// tanlanmagan) tugma ustida yoziladi.
class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.label, required this.onPressed, this.hint});
  final String label;
  final VoidCallback? onPressed;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(top: BorderSide(color: p.outline, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.lg,
            AppSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        CupertinoIcons.exclamationmark_circle_fill,
                        size: AppIcon.sm,
                        color: AppColors.orange,
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Flexible(
                        child: Text(
                          hint!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFont.label,
                            fontWeight: FontWeight.w600,
                            color: p.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              AppButton(
                label: label,
                icon: CupertinoIcons.gear,
                onPressed: onPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
