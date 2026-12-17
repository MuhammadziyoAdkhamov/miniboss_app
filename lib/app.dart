import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/auth/session.dart';
import 'core/settings/app_settings.dart';
import 'core/shared/shared_docs.dart';
import 'core/widgets/color_picker.dart';
import 'core/widgets/ios_kit.dart';
import 'l10n/app_localizations.dart';
import 'routing/app_router.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class TikuvApp extends ConsumerWidget {
  const TikuvApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider);
    // Kirilganda (yoki foydalanuvchi almashganda) umumiy ranglar olinadi.
    ref.listen(currentUserProvider.select((u) => u?.id), (_, id) {
      if (id == null) return;
      unawaited(ColorPalette.instance.attach(ref.read(sharedDocsProvider)));
    });
    final dark = settings.theme != AppThemeMode.light;
    return MaterialApp.router(
      onGenerateTitle: (c) => AppL10n.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(settings.theme),
      routerConfig: router,
      scrollBehavior: const _IosScroll(),
      // Eski ilovadagidek: yozuv kattaroq, bo'sh joy bosilsa klaviatura yopiladi.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: AppTextScale(
          factor: settings.textSize.factor,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: child,
          ),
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

  // Saytda (kompyuter) yonga suriladigan ro'yxatlarni sichqoncha bilan
  // tortib ham surish mumkin bo'lsin.
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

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
