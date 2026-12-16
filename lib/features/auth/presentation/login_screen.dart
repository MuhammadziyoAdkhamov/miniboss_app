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
            // Ko'rinish va yozuv o'lchami: tepada, formaga xalaqit bermaydi.
            const Align(alignment: Alignment.centerRight, child: LoginTools()),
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
                              validator: (v) => isPhoneComplete(v ?? '')
                                  ? null
                                  : "Raqamni to'liq kiriting: +998 90 123 45 67",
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

/// Kirish sahifasi tepasidagi tugmalar: ko'rinish (Oq, Qora, Qora va
/// tillarang) va yozuv o'lchami. Profilda ham shu sozlamalar bor.
class LoginTools extends ConsumerWidget {
  const LoginTools({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final muted = context.appPalette.muted;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PopupMenuButton<AppThemeMode>(
            tooltip: "Ko'rinish",
            initialValue: settings.theme,
            onSelected: notifier.setTheme,
            itemBuilder: (context) => [
              for (final m in AppThemeMode.values)
                CheckedPopupMenuItem(
                  value: m,
                  checked: settings.theme == m,
                  child: Text(themeLabel(m)),
                ),
            ],
            icon: Icon(Icons.palette_outlined, color: muted, size: 28),
          ),
          PopupMenuButton<TextSize>(
            tooltip: "Yozuv o'lchami",
            initialValue: settings.textSize,
            onSelected: notifier.setTextSize,
            itemBuilder: (context) => [
              for (final t in TextSize.values)
                CheckedPopupMenuItem(
                  value: t,
                  checked: settings.textSize == t,
                  child: Text(t.label),
                ),
            ],
            icon: Icon(CupertinoIcons.textformat_size, color: muted, size: 28),
          ),
        ],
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
