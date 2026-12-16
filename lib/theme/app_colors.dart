import 'package:flutter/material.dart';

enum AppThemeMode { light, dark, blackGold }

/// Tanlangan narsa rangi (chip, bo'lak, qator) — hamma joyda bir xil.
const kSelectedColor = Color(0xFF248A3D);

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.fill,
    required this.outline,
    required this.accent,
    required this.text,
    required this.muted,
    required this.chevron,
    required this.danger,
    required this.success,
    required this.onAccent,
    required this.gray,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color fill;
  final Color outline;
  final Color accent;
  final Color text;
  final Color muted;
  final Color chevron;
  final Color danger;
  final Color success;
  final Color onAccent;
  final Color gray;

  static const light = AppPalette(
    bg: Color(0xFFF2F2F7),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFEFEFF4),
    fill: Color(0xFFE3E3E8),
    outline: Color(0xFFD1D1D6),
    accent: Color(0xFF007AFF),
    text: Color(0xFF000000),
    muted: Color(0xFF6C6C70),
    chevron: Color(0xFFC4C4C7),
    danger: Color(0xFFFF3B30),
    success: Color(0xFF34C759),
    onAccent: Color(0xFFFFFFFF),
    gray: Color(0xFF8E8E93),
  );

  static const dark = AppPalette(
    bg: Color(0xFF101114),
    surface: Color(0xFF1C1D22),
    surface2: Color(0xFF292A30),
    fill: Color(0xFF33343B),
    outline: Color(0xFF45464F),
    accent: Color(0xFF8AB4F8),
    text: Color(0xFFF2F2F5),
    muted: Color(0xFFA0A2AB),
    chevron: Color(0xFF737681),
    danger: Color(0xFFFF6B64),
    success: Color(0xFF55D68B),
    onAccent: Color(0xFF101114),
    gray: Color(0xFFA0A2AB),
  );

  static const blackGold = AppPalette(
    bg: Color(0xFF0B0B0A),
    surface: Color(0xFF171613),
    surface2: Color(0xFF24221D),
    fill: Color(0xFF302C22),
    outline: Color(0xFF51472F),
    accent: Color(0xFFD4AF37),
    text: Color(0xFFF5F0E3),
    muted: Color(0xFFB2A88D),
    chevron: Color(0xFF796F59),
    danger: Color(0xFFF07167),
    success: Color(0xFF86B679),
    onAccent: Color(0xFF100E08),
    gray: Color(0xFFA89F8A),
  );

  static AppPalette forMode(AppThemeMode mode) => switch (mode) {
    AppThemeMode.light => light,
    AppThemeMode.dark => dark,
    AppThemeMode.blackGold => blackGold,
  };

  @override
  AppPalette copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? fill,
    Color? outline,
    Color? accent,
    Color? text,
    Color? muted,
    Color? chevron,
    Color? danger,
    Color? success,
    Color? onAccent,
    Color? gray,
  }) => AppPalette(
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    surface2: surface2 ?? this.surface2,
    fill: fill ?? this.fill,
    outline: outline ?? this.outline,
    accent: accent ?? this.accent,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    chevron: chevron ?? this.chevron,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    onAccent: onAccent ?? this.onAccent,
    gray: gray ?? this.gray,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      fill: Color.lerp(fill, other.fill, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      chevron: Color.lerp(chevron, other.chevron, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      success: Color.lerp(success, other.success, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      gray: Color.lerp(gray, other.gray, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get appPalette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  /// Rangli yozuv uchun tus: yorug' fonda to'qroq (yashil, sariq ham
  /// o'qiladi), qorong'i fonda ochroq.
  Color inkOf(Color color) => Theme.of(this).brightness == Brightness.light
      ? Color.lerp(color, const Color(0xFF000000), 0.34)!
      : Color.lerp(color, const Color(0xFFFFFFFF), 0.22)!;
}

/// iOS tizim ranglari (yorug' rejim).
abstract final class AppColors {
  static const bg = Color(0xFFF2F2F7);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFEFEFF4);
  static const fill = Color(0xFFE3E3E8);
  static const outline = Color(0xFFD1D1D6);
  static const accent = Color(0xFF007AFF);
  static const text = Color(0xFF000000);
  static const muted = Color(0xFF6C6C70);
  static const chevron = Color(0xFFC4C4C7);
  static const danger = Color(0xFFFF3B30);
  static const success = Color(0xFF34C759);
  static const onAccent = Color(0xFFFFFFFF);

  static const orange = Color(0xFFFF9500);
  static const green = Color(0xFF34C759);
  static const blue = Color(0xFF007AFF);
  static const indigo = Color(0xFF5856D6);
  static const purple = Color(0xFFAF52DE);
  static const pink = Color(0xFFFF2D55);
  static const teal = Color(0xFF30B0C7);
  static const red = Color(0xFFFF3B30);
  static const gray = Color(0xFF8E8E93);

  /// Piston bosqichi.
  static const brown = Color(0xFFA2845E);

  /// Overlok bosqichi.
  static const slate = Color(0xFF5E7A9A);

  /// "Sotuvga tayyor" panel foni.
  static const navy = Color(0xFF1C1F4A);

  /// Hammasi o'tgan rang plitasi.
  static const deepGreen = Color(0xFF1B6B3A);

  /// So'm qoldig'i kartasi: oq yozuv o'qiladi.
  static const deepBlue = Color(0xFF0B57B7);

  /// Avatar gradienti.
  static const avatarTop = Color(0xFFA5A9B1);
  static const avatarBottom = Color(0xFF858A93);
}
