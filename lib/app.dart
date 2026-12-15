import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/widgets/ios_kit.dart';
import 'l10n/app_localizations.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';

class TikuvApp extends ConsumerWidget {
  const TikuvApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      onGenerateTitle: (c) => AppL10n.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
      scrollBehavior: const _IosScroll(),
      // Eski ilovadagidek: yozuv kattaroq, bo'sh joy bosilsa klaviatura yopiladi.
      builder: (context, child) => AppTextScale(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        ),
      ),
      locale: const Locale('uz'),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: const [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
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
