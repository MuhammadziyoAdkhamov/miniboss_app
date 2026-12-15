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
import '../../../core/theme/tokens.dart';

/// Demo kirish: faqat ishlab chiqishda yoki alohida DEMO yig'masida
/// (`--dart-define=DEMO=true`). Ish uchun APK'da ko'rinmaydi.
const _showDemo = kDebugMode || bool.fromEnvironment('DEMO');

/// Logotip kvadratining tomoni.
const double _logoSize = 96;

/// Forma kengligi planshetda shundan oshmaydi.
const double _formMaxWidth = 420;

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

  /// Forma ostidagi xato (toast tez yo'qoladi, bu esa turib qoladi).
  /// Matn har chizishda olinadi: til almashsa xato ham yangi yozuvda chiqadi.
  String Function(BuildContext)? _error;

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
      setState(() => _error = (c) => c.l10n.loginPhoneInvalid);
      return;
    }
    if (_pass.text.isEmpty) {
      setState(() => _error = (c) => c.l10n.loginPasswordEmpty);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).login(phone, _pass.text);
    } catch (e) {
      if (mounted) setState(() => _error = (c) => c.errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  /// Oq maydon: kulrang fonda aniq ko'rinadi.
  InputDecoration _decoration(
    BuildContext context, {
    required String label,
    required IconData icon,
    Widget? suffix,
  }) => InputDecoration(
    labelText: label,
    fillColor: context.appPalette.surface,
    prefixIcon: Icon(icon, color: context.appPalette.accent, size: AppIcon.md),
    suffixIcon: suffix,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final fieldStyle = TextStyle(color: p.text, fontSize: AppFont.bodyLarge);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Tema, til va server: tepada, formaga xalaqit bermaydi.
            const Align(alignment: Alignment.centerRight, child: _TopTools()),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.xl,
                    0,
                    AppSpace.xl,
                    AppSpace.xl,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _formMaxWidth),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: _logoSize,
                            height: _logoSize,
                            decoration: BoxDecoration(
                              color: p.accent,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Icon(
                              CupertinoIcons.scissors,
                              size: AppIcon.empty,
                              color: p.onAccent,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpace.lg),
                        Text(
                          l.appTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFont.headlineLarge,
                            fontWeight: FontWeight.w800,
                            color: p.text,
                          ),
                        ),
                        const SizedBox(height: AppSpace.xxl),
                        TextField(
                          controller: _phone,
                          style: fieldStyle,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[+0-9]'),
                            ),
                            LengthLimitingTextInputFormatter(13),
                          ],
                          onChanged: (_) => _clearError(),
                          decoration: _decoration(
                            context,
                            label: l.phone,
                            icon: CupertinoIcons.phone,
                          ),
                        ),
                        const SizedBox(height: AppSpace.md),
                        // Parol hech qayerda saqlanmaydi va ko'rsatilmaydi
                        // (faqat egasi ko'zcha bilan o'zi tekshiradi).
                        TextField(
                          controller: _pass,
                          obscureText: _hide,
                          enableSuggestions: false,
                          autocorrect: false,
                          style: fieldStyle,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) => _clearError(),
                          onSubmitted: (_) => _submit(),
                          decoration: _decoration(
                            context,
                            label: l.password,
                            icon: CupertinoIcons.lock,
                            suffix: IconButton(
                              icon: Icon(
                                _hide
                                    ? CupertinoIcons.eye_slash
                                    : CupertinoIcons.eye,
                                color: p.muted,
                              ),
                              onPressed: () => setState(() => _hide = !_hide),
                            ),
                          ),
                        ),
                        if (_error case final error?) ...[
                          const SizedBox(height: AppSpace.md),
                          _ErrorBox(error(context)),
                        ],
                        const SizedBox(height: AppSpace.xl),
                        AppButton(
                          label: l.loginBtn,
                          busy: _busy,
                          onPressed: _submit,
                        ),
                        if (_showDemo) ...[
                          const SizedBox(height: AppSpace.xxl),
                          GroupSection(
                            children: [
                              for (final u in kQuickLogins)
                                GroupRow(
                                  icon: CupertinoIcons.person_fill,
                                  title: u.branch == null
                                      ? roleLabel(l, u.role)
                                      : '${roleLabel(l, u.role)} · ${l.branchN(u.branch!)}',
                                  subtitle: context.tr(u.fio),
                                  onTap: () => ref
                                      .read(authProvider.notifier)
                                      .enterDemo(u),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.sm),
                          Text(
                            l.quickLogin,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppFont.caption,
                              color: p.muted,
                            ),
                          ),
                        ],
                      ],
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

/// Xato matni: qizil, katta, och qizil fonda.
class _ErrorBox extends StatelessWidget {
  const _ErrorBox(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      decoration: BoxDecoration(
        color: p.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle_fill,
            color: p.danger,
            size: AppIcon.md,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: AppFont.body,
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

Future<void> _serverDialog(BuildContext context, WidgetRef ref) async {
  final url = await askText(
    context,
    title: context.l10n.serverAddress,
    initial: ref.read(settingsProvider).baseUrl,
    keyboardType: TextInputType.url,
  );
  if (url != null) await ref.read(settingsProvider.notifier).setBaseUrl(url);
}

/// Tepadagi uchta kichik tugma: tema, til, server manzili.
class _TopTools extends ConsumerWidget {
  const _TopTools();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(settingsProvider);
    final muted = context.appPalette.muted;
    return Padding(
      padding: const EdgeInsets.all(AppSpace.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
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
            icon: Icon(Icons.palette_outlined, color: muted),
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
            icon: Icon(CupertinoIcons.textformat, color: muted),
          ),
          IconButton(
            tooltip: l.serverAddress,
            onPressed: () => _serverDialog(context, ref),
            icon: Icon(CupertinoIcons.globe, color: muted),
          ),
        ],
      ),
    );
  }
}
