import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'tokens.dart';

ThemeData buildTheme([AppThemeMode mode = AppThemeMode.light]) {
  final palette = AppPalette.forMode(mode);
  final brightness = mode == AppThemeMode.light
      ? Brightness.light
      : Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: palette.accent,
    onPrimary: palette.onAccent,
    secondary: palette.accent,
    onSecondary: palette.onAccent,
    secondaryContainer: palette.fill,
    onSecondaryContainer: palette.text,
    error: palette.danger,
    onError: palette.onAccent,
    surface: palette.surface,
    onSurface: palette.text,
    surfaceContainerHighest: palette.surface2,
    outline: palette.outline,
    outlineVariant: palette.outline,
    onSurfaceVariant: palette.muted,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: palette.text,
    onInverseSurface: palette.surface,
    inversePrimary: palette.accent,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [palette],
    scaffoldBackgroundColor: palette.bg,
    visualDensity: VisualDensity.standard,
    splashFactory: NoSplash.splashFactory,
    highlightColor: palette.fill,
    hoverColor: palette.surface2,
  );
  OutlineInputBorder border([Color? color]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: color == null
        ? BorderSide.none
        : BorderSide(color: color, width: 1.5),
  );
  const cupertino = CupertinoPageTransitionsBuilder();
  final text = base.textTheme
      .merge(
        const TextTheme(
          displaySmall: TextStyle(
            fontSize: AppFont.display,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.37,
          ),
          headlineMedium: TextStyle(
            fontSize: AppFont.headlineLarge,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: TextStyle(
            fontSize: AppFont.titleLarge,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            fontSize: AppFont.title,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            fontSize: AppFont.body,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(fontSize: AppFont.bodyLarge),
          bodyMedium: TextStyle(fontSize: AppFont.body),
          bodySmall: TextStyle(fontSize: AppFont.label),
          labelLarge: TextStyle(
            fontSize: AppFont.body,
            fontWeight: FontWeight.w600,
          ),
          labelMedium: TextStyle(fontSize: AppFont.label),
          labelSmall: TextStyle(fontSize: AppFont.caption),
          headlineSmall: TextStyle(
            fontSize: AppFont.headline,
            fontWeight: FontWeight.w700,
          ),
        ),
      )
      .apply(bodyColor: palette.text, displayColor: palette.text);

  return base.copyWith(
    textTheme: text,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: cupertino,
        TargetPlatform.iOS: cupertino,
        TargetPlatform.windows: cupertino,
        TargetPlatform.macOS: cupertino,
        TargetPlatform.linux: cupertino,
      },
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: palette.accent,
      scaffoldBackgroundColor: palette.bg,
      barBackgroundColor: palette.surface,
      textTheme: CupertinoTextThemeData(
        primaryColor: palette.accent,
        tabLabelTextStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.bg,
      foregroundColor: palette.accent,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      toolbarHeight: 64,
      titleSpacing: 16,
      titleTextStyle: text.headlineMedium!.copyWith(color: palette.text),
      iconTheme: IconThemeData(color: palette.accent, size: 26),
      actionsIconTheme: IconThemeData(color: palette.accent, size: 26),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) =>
          const Icon(CupertinoIcons.chevron_back, size: 28),
    ),
    // Ro'yxat qatori eski ilovadagi GroupRow kabi: sarlavha 20, izoh 16.
    listTileTheme: ListTileThemeData(
      minVerticalPadding: 14,
      minTileHeight: 60,
      iconColor: palette.accent,
      titleTextStyle: TextStyle(
        fontSize: AppFont.title,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      subtitleTextStyle: TextStyle(
        fontSize: AppFont.label,
        color: palette.muted,
      ),
      leadingAndTrailingTextStyle: TextStyle(
        fontSize: AppFont.bodyLarge,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(
      color: palette.outline,
      space: 1,
      thickness: 0.5,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface2,
      border: border(),
      enabledBorder: border(),
      focusedBorder: border(palette.accent),
      errorBorder: border(palette.danger),
      labelStyle: TextStyle(color: palette.muted, fontSize: AppFont.body),
      floatingLabelStyle: TextStyle(
        color: palette.accent,
        fontSize: AppFont.body,
      ),
      hintStyle: TextStyle(color: palette.muted, fontSize: AppFont.body),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: AppFont.body,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.accent,
        backgroundColor: palette.surface,
        side: BorderSide.none,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: AppFont.body,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.accent,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: AppFont.body,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: palette.accent),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: palette.accent,
      foregroundColor: palette.onAccent,
      elevation: 2,
      extendedTextStyle: const TextStyle(
        fontSize: AppFont.body,
        fontWeight: FontWeight.w600,
      ),
      shape: const StadiumBorder(),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.surface2,
      contentTextStyle: TextStyle(
        color: palette.text,
        fontSize: AppFont.label,
        fontWeight: FontWeight.w500,
      ),
      behavior: SnackBarBehavior.floating,
      // Kutib o'tirmasdan yon tomonga surib yoki × bilan yopiladi.
      dismissDirection: DismissDirection.horizontal,
      showCloseIcon: true,
      closeIconColor: palette.text,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      titleTextStyle: TextStyle(
        fontSize: AppFont.title,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      contentTextStyle: TextStyle(fontSize: AppFont.body, color: palette.text),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.bg,
      modalBackgroundColor: palette.bg,
      dragHandleColor: palette.chevron,
      dragHandleSize: const Size(40, 5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: palette.surface,
      indicatorColor: Colors.transparent,
      selectedIconTheme: IconThemeData(color: palette.accent, size: 26),
      unselectedIconTheme: IconThemeData(color: palette.gray, size: 26),
      selectedLabelTextStyle: TextStyle(
        color: palette.accent,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: palette.gray,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: palette.surface2,
        selectedBackgroundColor: kSelectedColor,
        selectedForegroundColor: Colors.white,
        foregroundColor: palette.text,
        side: BorderSide.none,
        textStyle: const TextStyle(
          fontSize: AppFont.caption,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      tabAlignment: TabAlignment.start,
      labelPadding: const EdgeInsets.symmetric(horizontal: 14),
      labelColor: palette.accent,
      unselectedLabelColor: palette.muted,
      indicatorColor: palette.accent,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: palette.outline,
      labelStyle: const TextStyle(
        fontSize: AppFont.body,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: AppFont.body,
        fontWeight: FontWeight.w500,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(palette.onAccent),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? palette.success
            : palette.fill,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.surface,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      selectedColor: kSelectedColor,
      checkmarkColor: Colors.white,
      showCheckmark: true,
      // Tanlangan chipda yozuv oq, aks holda ko'k.
      labelStyle: TextStyle(
        fontSize: AppFont.label,
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? Colors.white : palette.accent,
        ),
      ),
      secondaryLabelStyle: const TextStyle(
        fontSize: AppFont.label,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.accent,
      // Yo'lakcha kulrang: to'lmagan qism to'lgandek ko'rinmasin.
      linearTrackColor: palette.fill,
    ),
  );
}
