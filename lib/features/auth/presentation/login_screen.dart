import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/phone_input.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/widgets/banners.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ios_kit.dart' show AppButton;
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';

/// Kirish: telefon raqami + parol (TZ 6.1).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController(text: UzPhoneFormatter.prefix);
  final _password = TextEditingController();
  bool _obscure = true;
  bool _saving = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l = AppL10n.of(context);
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .login(phone: phoneForApi(_phone.text), password: _password.text);
    } on ApiFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = switch (e.kind) {
          FailureKind.unauthorized => l.loginWrong,
          FailureKind.rateLimited => l.loginBlocked,
          FailureKind.validation => e.fieldErrors.isEmpty ? e.message : null,
          _ => failureText(context, e),
        };
        _fieldErrors = e.fieldErrors;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final p = context.appPalette;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Form(
                      key: _form,
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  color: p.accent,
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: Icon(
                                  CupertinoIcons.scissors,
                                  size: 52,
                                  color: p.onAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l.appTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                color: p.accent,
                              ),
                            ),
                            const SizedBox(height: 36),
                            AppTextField(
                              controller: _phone,
                              label: l.loginPhone,
                              prefixIcon: CupertinoIcons.phone,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              inputFormatters: const [UzPhoneFormatter()],
                              serverError: _fieldErrors['phone'],
                              validator: (v) =>
                                  isPhoneComplete(v ?? '') ? null : "Raqamni to'liq kiriting: +998 90 123 45 67",
                            ),
                            AppTextField(
                              controller: _password,
                              label: l.loginPassword,
                              prefixIcon: CupertinoIcons.lock,
                              required: true,
                              obscure: _obscure,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(),
                              serverError: _fieldErrors['password'],
                              suffix: IconButton(
                                tooltip: _obscure
                                    ? l.loginShowPassword
                                    : l.loginHidePassword,
                                icon: Icon(
                                  _obscure
                                      ? CupertinoIcons.eye_slash
                                      : CupertinoIcons.eye,
                                  color: p.muted,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            if (_error != null) ...[
                              _ErrorBox(_error!),
                              const SizedBox(height: 12),
                            ],
                            const SizedBox(height: 8),
                            AppButton(
                              label: l.loginButton,
                              busy: _saving,
                              onPressed: _submit,
                            ),
                            const SizedBox(height: 32),
                            const LoginTools(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Xato: qizil, katta, och qizil fonda (toast kabi yo'qolib qolmaydi).
class _ErrorBox extends StatelessWidget {
  const _ErrorBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle_fill,
            color: p.danger,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: p.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kirish sahifasidagi ko'rinish tanlovi: uchta namuna kartochka (Oq, Qora,
/// Qora va tillarang) va yozuv o'lchami. Hammasi ko'rinib turadi, menyuga
/// yashirilmagan. Profilda ham shu sozlamalar bor.
class LoginTools extends ConsumerWidget {
  const LoginTools({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final p = context.appPalette;
    final label = TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: p.muted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("Ko'rinish", style: label),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final m in AppThemeMode.values) ...[
              if (m != AppThemeMode.values.first) const SizedBox(width: 10),
              Expanded(
                child: _ThemeSample(
                  mode: m,
                  selected: settings.theme == m,
                  onTap: () => notifier.setTheme(m),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Text("Yozuv o'lchami", style: label),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final t in TextSize.values) ...[
              if (t != TextSize.values.first) const SizedBox(width: 8),
              Expanded(
                child: _SizeChip(
                  size: t,
                  selected: settings.textSize == t,
                  onTap: () => notifier.setTextSize(t),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Ko'rinish namunasi: o'sha ranglarda kichik "ekran" va nomi.
class _ThemeSample extends StatelessWidget {
  const _ThemeSample({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cur = context.appPalette;
    final s = AppPalette.forMode(mode);
    return Semantics(
      button: true,
      selected: selected,
      label: themeLabel(mode),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: s.bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? cur.accent : cur.outline,
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: s.surface,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: s.accent,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                // Ikki qator joy: yozuv kattalashsa, balandlik ham o'sadi.
                height: MediaQuery.textScalerOf(context).scale(15) * 2.5,
                child: Center(
                  child: Text(
                    themeLabel(mode),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.15,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: s.text,
                    ),
                  ),
                ),
              ),
              Icon(
                selected
                    ? CupertinoIcons.check_mark_circled_solid
                    : CupertinoIcons.circle,
                color: selected ? s.accent : s.muted,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Yozuv o'lchami tugmasi: "A" o'sha o'lchamda.
class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final TextSize size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Semantics(
      button: true,
      selected: selected,
      label: size.label,
      child: Material(
        color: selected ? p.accent : p.fill,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Center(
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  'A',
                  style: TextStyle(
                    fontSize: 18 * size.factor * 1.2,
                    fontWeight: FontWeight.w700,
                    color: selected ? p.onAccent : p.text,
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

/// Ilova ochilganda: avtomatik kirish kutilmoqda yoki server javob bermadi.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final l = AppL10n.of(context);
    return Scaffold(
      body: Center(
        child: session.hasError
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48),
                  const SizedBox(height: 12),
                  Text(failureText(context, session.error!)),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: () => ref.read(sessionProvider.notifier).retry(),
                    child: Text(l.commonRetry),
                  ),
                ],
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
