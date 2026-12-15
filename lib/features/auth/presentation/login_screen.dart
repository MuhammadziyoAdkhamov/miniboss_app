import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error.dart';
import '../../../core/auth/session.dart';
import '../../../core/widgets/banners.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/save_button.dart';
import '../../../l10n/app_localizations.dart';

/// Kirish: telefon raqami + parol (TZ 6.1).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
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
          .login(phone: _phone.text, password: _password.text);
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
    final theme = Theme.of(context);
    return Scaffold(
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _form,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.asset('assets/logo.png', height: 88),
                          const SizedBox(height: 16),
                          Text(
                            l.appTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 32),
                          AppTextField(
                            controller: _phone,
                            label: l.loginPhone,
                            hint: l.loginPhoneHint,
                            prefixIcon: CupertinoIcons.phone,
                            required: true,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            serverError: _fieldErrors['phone'],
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
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          SaveButton(
                            label: l.loginButton,
                            saving: _saving,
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
