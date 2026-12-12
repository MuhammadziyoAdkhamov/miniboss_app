import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        // Yotiq ekran / past web oynada ham sig'adi: kerak bo'lsa aylantiriladi.
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: box.maxWidth,
                minHeight: box.maxHeight > 24 ? box.maxHeight - 24 : 0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.lock,
                        size: 44,
                        color: context.appPalette.accent,
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Text(
                        _title(context),
                        style: const TextStyle(
                          fontSize: AppFont.title,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < _len; i++)
                            Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppSpace.sm,
                              ),
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < _pin.length
                                    ? context.appPalette.accent
                                    : Colors.transparent,
                                border: Border.all(
                                  color: context.appPalette.accent,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(
                        height: 36,
                        child: Center(
                          child: Text(
                            _error ?? '',
                            style: TextStyle(color: context.appPalette.danger),
                          ),
                        ),
                      ),
                      for (final row in const [
                        ['1', '2', '3'],
                        ['4', '5', '6'],
                        ['7', '8', '9'],
                      ])
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final d in row)
                              _Key(label: d, onTap: () => _tap(d)),
                          ],
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 88),
                          _Key(label: '0', onTap: () => _tap('0')),
                          _Key(
                            icon: CupertinoIcons.delete_left,
                            onTap: () => setState(
                              () => _pin = _pin.isEmpty
                                  ? ''
                                  : _pin.substring(0, _pin.length - 1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.md),
                      if (widget.mode == PinMode.unlock)
                        TextButton(
                          onPressed: () => confirmLogout(context, ref),
                          child: Text(l.pinForgot),
                        )
                      else
                        TextButton(
                          onPressed: () =>
                              ref.read(authProvider.notifier).skipPinSetup(),
                          child: Text(l.pinSkip),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({this.label, this.icon, required this.onTap});
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpace.sm),
    child: SizedBox(
      width: 76,
      height: 64,
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Center(
          child: label != null
              ? Text(
                  label!,
                  style: const TextStyle(
                    fontSize: AppFont.headline,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : Icon(icon, color: context.appPalette.muted),
        ),
      ),
    ),
  );
}
