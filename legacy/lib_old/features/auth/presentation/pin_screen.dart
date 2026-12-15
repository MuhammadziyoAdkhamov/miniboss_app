import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/logout.dart';
import '../../../core/widgets/ui.dart';
import 'auth_controller.dart';
import '../../../core/theme/tokens.dart';

enum PinMode { setup, unlock }

class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({super.key, required this.mode});
  final PinMode mode;
  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen> {
  String _pin = '';
  String? _first;
  String? _error;
  static const _len = 4;

  String _title(BuildContext c) => widget.mode == PinMode.unlock
      ? c.l10n.pinEnter
      : (_first == null ? c.l10n.pinSet : c.l10n.pinRepeat);

  Future<void> _complete() async {
    final auth = ref.read(authProvider.notifier);
    if (widget.mode == PinMode.unlock) {
      final left = await auth.unlock(_pin);
      if (left != null && mounted) {
        setState(() {
          _pin = '';
          _error = context.l10n.pinWrong(left);
        });
      }
      return;
    }
    if (_first == null) {
      setState(() {
        _first = _pin;
        _pin = '';
      });
    } else if (_first == _pin) {
      await auth.setPin(_pin);
    } else {
      setState(() {
        _first = null;
        _pin = '';
        _error = context.l10n.pinMismatch;
      });
    }
  }

  void _tap(String d) {
    if (_pin.length >= _len) return;
    setState(() {
      _pin += d;
      _error = null;
    });
    if (_pin.length == _len) _complete();
  }

  void _backspace() => setState(
    () => _pin = _pin.isEmpty ? '' : _pin.substring(0, _pin.length - 1),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        // Yotiq ekran / past web oynada ham sig'adi: kerak bo'lsa aylantiriladi.
        child: LayoutBuilder(
          builder: (context, box) {
            // Tor ekranda tugmalar kichrayadi, lekin 48 dan kam bo'lmaydi.
            final keyW = ((box.maxWidth - 6 * _keyGap) / 3).clamp(
              kMinTap,
              _keyWidth,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: box.maxWidth,
                  minHeight: box.maxHeight > AppSpace.xl
                      ? box.maxHeight - AppSpace.xl
                      : 0,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.lock_fill,
                        size: AppIcon.empty,
                        color: p.accent,
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.lg,
                        ),
                        child: Text(
                          _title(context),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFont.titleLarge,
                            fontWeight: FontWeight.w700,
                            color: p.text,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      _Dots(filled: _pin.length, total: _len),
                      // Xato uchun joy doim band: chiqqanda tugmalar siljimaydi.
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: _errorSpace,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.lg,
                              vertical: AppSpace.sm,
                            ),
                            child: Text(
                              _error ?? '',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: AppFont.body,
                                fontWeight: FontWeight.w600,
                                color: p.danger,
                              ),
                            ),
                          ),
                        ),
                      ),
                      for (final row in const [
                        ['1', '2', '3'],
                        ['4', '5', '6'],
                        ['7', '8', '9'],
                      ])
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final d in row)
                              _Key(width: keyW, label: d, onTap: () => _tap(d)),
                          ],
                        ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: keyW + 2 * _keyGap,
                            height: _keyHeight,
                          ),
                          _Key(width: keyW, label: '0', onTap: () => _tap('0')),
                          _Key(
                            width: keyW,
                            icon: CupertinoIcons.delete_left,
                            semanticLabel: l.delete,
                            onTap: _backspace,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.md),
                      SizedBox(
                        width: keyW * 3 + _keyGap * 6,
                        child: widget.mode == PinMode.unlock
                            ? AppButton(
                                label: l.pinForgot,
                                kind: AppButtonKind.text,
                                onPressed: () => confirmLogout(context, ref),
                              )
                            : AppButton(
                                label: l.pinSkip,
                                kind: AppButtonKind.text,
                                onPressed: () => ref
                                    .read(authProvider.notifier)
                                    .skipPinSetup(),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Raqam tugmasi o'lchamlari (≥48, barmoq bemalol tegadi).
const double _keyWidth = 84;
const double _keyHeight = 72;
const double _keyGap = AppSpace.sm;

/// Xato matni uchun ajratilgan balandlik.
const double _errorSpace = 48;

/// Kiritilgan raqamlar soni: to'la va bo'sh doirachalar.
class _Dots extends StatelessWidget {
  const _Dots({required this.filled, required this.total});
  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    final accent = context.appPalette.accent;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            width: AppIcon.sm,
            height: AppIcon.sm,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < filled ? accent : Colors.transparent,
              border: Border.all(color: accent, width: 2),
            ),
          ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.width,
    this.label,
    this.icon,
    this.semanticLabel,
    required this.onTap,
  });
  final double width;
  final String? label;
  final IconData? icon;

  /// Ikonkali tugma uchun ekran o'quvchi matni.
  final String? semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(_keyGap),
    child: SizedBox(
      width: width,
      height: _keyHeight,
      child: MergeSemantics(
        child: AppCard(
          padding: EdgeInsets.zero,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Center(
            child: label != null
                // Katta shriftda ham raqam tugma ichida qoladi.
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label!,
                      style: TextStyle(
                        fontSize: AppFont.display,
                        fontWeight: FontWeight.w500,
                        color: context.appPalette.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  )
                : Icon(
                    icon,
                    size: AppIcon.lg,
                    color: context.appPalette.muted,
                    semanticLabel: semanticLabel,
                  ),
          ),
        ),
      ),
    ),
  );
}
