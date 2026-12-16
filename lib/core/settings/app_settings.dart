import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../theme/app_colors.dart';

/// Yozuv o'lchami: tizim o'lchamiga qo'shiladigan ko'paytuvchi.
enum TextSize {
  small(0.9, 'Kichik'),
  normal(1.0, "O'rtacha"),
  large(1.12, 'Katta'),
  huge(1.25, 'Juda katta');

  const TextSize(this.factor, this.label);

  final double factor;
  final String label;
}

/// Ko'rinish nomi (kirish sahifasi va profilda bir xil).
String themeLabel(AppThemeMode mode) => switch (mode) {
  AppThemeMode.light => 'Oq',
  AppThemeMode.dark => 'Qora',
  AppThemeMode.blackGold => 'Qora va tillarang',
};

/// Qurilmada saqlanadigan sozlamalar: ko'rinish va yozuv o'lchami.
@immutable
class AppSettings {
  const AppSettings({
    this.theme = AppThemeMode.light,
    this.textSize = TextSize.normal,
  });

  final AppThemeMode theme;
  final TextSize textSize;

  AppSettings copyWith({AppThemeMode? theme, TextSize? textSize}) =>
      AppSettings(
        theme: theme ?? this.theme,
        textSize: textSize ?? this.textSize,
      );
}

/// Sozlamalar flutter_secure_storage'da turadi (alohida paket kerak emas).
class SettingsStorage {
  SettingsStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _themeKey = 'theme_mode';
  static const _textKey = 'text_size';

  final FlutterSecureStorage _storage;

  /// O'qib bo'lmasa (masalan, web'da ruxsat yo'q) standart qiymat qaytadi.
  Future<AppSettings> load() async {
    try {
      final theme = await _storage.read(key: _themeKey);
      final text = await _storage.read(key: _textKey);
      return AppSettings(
        theme: AppThemeMode.values.asNameMap()[theme] ?? AppThemeMode.light,
        textSize: TextSize.values.asNameMap()[text] ?? TextSize.normal,
      );
    } on Object catch (e) {
      debugPrint('Sozlamalarni o\'qib bo\'lmadi: $e');
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings s) async {
    try {
      await _storage.write(key: _themeKey, value: s.theme.name);
      await _storage.write(key: _textKey, value: s.textSize.name);
    } on Object catch (e) {
      debugPrint('Sozlamalarni saqlab bo\'lmadi: $e');
    }
  }
}

final settingsStorageProvider = Provider<SettingsStorage>(
  (ref) => SettingsStorage(),
);

/// `main()` da o'qiladi va `ProviderScope` orqali beriladi: birinchi kadrdan
/// to'g'ri ko'rinish chiqadi.
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> setTheme(AppThemeMode mode) async {
    state = state.copyWith(theme: mode);
    await ref.read(settingsStorageProvider).save(state);
  }

  Future<void> setTextSize(TextSize size) async {
    state = state.copyWith(textSize: size);
    await ref.read(settingsStorageProvider).save(state);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
