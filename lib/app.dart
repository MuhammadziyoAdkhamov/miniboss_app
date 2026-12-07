import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/widgets/ui.dart';
import 'core/router/app_router.dart';
import 'core/storage/settings.dart';
import 'core/sync/sync_controller.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/user.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'l10n/app_localizations.dart';

class MiniBossApp extends ConsumerStatefulWidget {
  const MiniBossApp({super.key});
  @override
  ConsumerState<MiniBossApp> createState() => _MiniBossAppState();
}

class _MiniBossAppState extends ConsumerState<MiniBossApp>
    with WidgetsBindingObserver {
  static const _lockAfter = Duration(minutes: 5);
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (s == AppLifecycleState.resumed) {
      final p = _pausedAt;
      if (p != null && DateTime.now().difference(p) > _lockAfter) {
        ref.read(authProvider.notifier).lock();
      }
      _pausedAt = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(syncProvider);
    final settings = ref.watch(settingsProvider);
    // Omborchi — daftardek to'q ekran (o'zi mavzu tanlamagan bo'lsa).
    final auth = ref.watch(authProvider);
    final theme =
        auth is AuthLoggedIn &&
            auth.user.role == Role.omborchi &&
            !ref.read(sharedPrefsProvider).containsKey('theme_mode')
        ? AppThemeMode.dark
        : settings.theme;
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'MINI BOSS',
      theme: buildTheme(theme),
      themeMode: ThemeMode.light,
      locale: settings.locale,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: const [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      scrollBehavior: const _IosScroll(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => AppTextScale(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        ),
      ),
    );
  }
}

class _IosScroll extends MaterialScrollBehavior {
  const _IosScroll();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
