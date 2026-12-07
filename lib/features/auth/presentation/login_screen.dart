import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../../data/demo/demo_store.dart';
import 'auth_controller.dart';

/// Demo kirish: faqat ishlab chiqishda yoki alohida DEMO yig'masida
/// (`--dart-define=DEMO=true`). Ish uchun APK'da ko'rinmaydi.
const _showDemo = kDebugMode || bool.fromEnvironment('DEMO');

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController(text: '+998');
  final _pass = TextEditingController();
  bool _busy = false;
  bool _hide = true;

  @override
  void dispose() {
    _phone.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final phone = _phone.text.replaceAll(RegExp(r'[\s\-()]'), '');
    if (!RegExp(r'^\+998\d{9}$').hasMatch(phone)) {
      context.toast(context.l10n.loginPhoneInvalid);
      return;
    }
    if (_pass.text.isEmpty) {
      context.toast(context.l10n.loginPasswordEmpty);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(authProvider.notifier).login(phone, _pass.text);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _serverDialog() async {
    final url = await askText(
      context,
      title: context.l10n.serverAddress,
      initial: ref.read(settingsProvider).baseUrl,
      keyboardType: TextInputType.url,
    );
    if (url != null) await ref.read(settingsProvider.notifier).setBaseUrl(url);
  }

  InputDecoration _fieldDecoration(
    BuildContext context, {
    required String label,
    required IconData icon,
    Widget? suffix,
  }) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: context.appPalette.surface2,
    prefixIcon: Icon(icon, color: context.appPalette.accent, size: 22),
    suffixIcon: suffix,
    labelStyle: TextStyle(color: context.appPalette.muted, fontSize: 16),
    hintStyle: TextStyle(color: context.appPalette.muted, fontSize: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: context.appPalette.accent, width: 1.4),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: context.appPalette.bg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 24),
                      Center(
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: context.appPalette.accent,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: Icon(
                            CupertinoIcons.scissors,
                            size: 44,
                            color: context.appPalette.onAccent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          l.appTitle,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: context.appPalette.accent,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      ...[
                        ...[
                          TextField(
                            controller: _phone,
                            style: TextStyle(
                              color: context.appPalette.text,
                              fontSize: 17,
                            ),
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[+0-9]'),
                              ),
                              LengthLimitingTextInputFormatter(13),
                            ],
                            decoration: _fieldDecoration(
                              context,
                              label: l.phone,
                              icon: CupertinoIcons.phone,
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextField(
                          controller: _pass,
                          obscureText: _hide,
                          style: TextStyle(
                            color: context.appPalette.text,
                            fontSize: 17,
                          ),
                          onSubmitted: (_) => _submit(),
                          decoration: _fieldDecoration(
                            context,
                            label: l.password,
                            icon: CupertinoIcons.lock,
                            suffix: IconButton(
                              icon: Icon(
                                _hide
                                    ? CupertinoIcons.eye_slash
                                    : CupertinoIcons.eye,
                                color: context.appPalette.muted,
                              ),
                              onPressed: () => setState(() => _hide = !_hide),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        _GoldSubmitButton(
                          label: l.loginBtn,
                          busy: _busy,
                          onPressed: _submit,
                        ),
                      ],
                      if (_showDemo) ...[
                        const SizedBox(height: 28),
                        Divider(color: context.appPalette.outline),
                        const SizedBox(height: 12),
                        Text(
                          l.quickLogin,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.appPalette.muted),
                        ),
                        const SizedBox(height: 12),
                        for (final u in kQuickLogins)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Material(
                              color: context.appPalette.surface2,
                              borderRadius: BorderRadius.circular(12),
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                leading: Avatar(name: context.tr(u.fio)),
                                title: Text(
                                  u.branch == null
                                      ? roleLabel(l, u.role)
                                      : '${roleLabel(l, u.role)} · ${l.branchN(u.branch!)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: context.appPalette.text,
                                  ),
                                ),
                                subtitle: Text(
                                  context.tr(u.fio),
                                  style: TextStyle(
                                    color: context.appPalette.muted,
                                  ),
                                ),
                                trailing: Icon(
                                  CupertinoIcons.chevron_forward,
                                  color: context.appPalette.chevron,
                                ),
                                onTap: () => ref
                                    .read(authProvider.notifier)
                                    .enterDemo(u),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  PopupMenuButton<AppThemeMode>(
                    tooltip: l.appearance,
                    initialValue: settings.theme,
                    onSelected: ref.read(settingsProvider.notifier).setTheme,
                    itemBuilder: (context) => [
                      CheckedPopupMenuItem(
                        value: AppThemeMode.light,
                        checked: settings.theme == AppThemeMode.light,
                        child: Text(l.themeLight),
                      ),
                      CheckedPopupMenuItem(
                        value: AppThemeMode.dark,
                        checked: settings.theme == AppThemeMode.dark,
                        child: Text(l.themeDark),
                      ),
                      CheckedPopupMenuItem(
                        value: AppThemeMode.blackGold,
                        checked: settings.theme == AppThemeMode.blackGold,
                        child: Text(l.themeBlackGold),
                      ),
                    ],
                    icon: Icon(
                      Icons.palette_outlined,
                      color: context.appPalette.muted,
                    ),
                  ),
                  PopupMenuButton<Locale>(
                    tooltip: l.language,
                    initialValue: settings.locale,
                    onSelected: ref.read(settingsProvider.notifier).setLocale,
                    itemBuilder: (context) => [
                      CheckedPopupMenuItem(
                        value: kCyrl,
                        checked: settings.locale.scriptCode == 'Cyrl',
                        child: Text(l.langCyrl),
                      ),
                      CheckedPopupMenuItem(
                        value: kLatn,
                        checked: settings.locale.scriptCode != 'Cyrl',
                        child: Text(l.langLatn),
                      ),
                    ],
                    icon: Icon(
                      CupertinoIcons.textformat,
                      color: context.appPalette.muted,
                    ),
                  ),
                  IconButton(
                    onPressed: _serverDialog,
                    icon: Icon(
                      CupertinoIcons.globe,
                      color: context.appPalette.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldSubmitButton extends StatelessWidget {
  const _GoldSubmitButton({
    required this.label,
    required this.busy,
    required this.onPressed,
  });
  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = !busy;
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: context.appPalette.accent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? onPressed : null,
            child: Container(
              height: 56,
              alignment: Alignment.center,
              child: busy
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: context.appPalette.onAccent,
                      ),
                    )
                  : Text(
                      label,
                      style: TextStyle(
                        color: context.appPalette.onAccent,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
