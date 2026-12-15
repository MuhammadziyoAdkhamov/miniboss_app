import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/token_storage.dart';
import '../theme/app_colors.dart';

final sharedPrefsProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError(),
);
final tokenStorageProvider = Provider<TokenStorage>((_) => TokenStorage());

const kCyrl = Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl');
const kLatn = Locale('uz');

class AppSettings {
  const AppSettings({
    required this.locale,
    required this.baseUrl,
    this.theme = AppThemeMode.light,
  });
  final Locale locale;
  final String baseUrl;
  final AppThemeMode theme;

  bool get isLatin => locale.scriptCode != 'Cyrl';
  String get wsUrl => baseUrl.replaceFirst(RegExp('^http'), 'ws');

  AppSettings copyWith({
    Locale? locale,
    String? baseUrl,
    AppThemeMode? theme,
  }) => AppSettings(
    locale: locale ?? this.locale,
    baseUrl: baseUrl ?? this.baseUrl,
    theme: theme ?? this.theme,
  );
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const _kLocale = 'locale', _kBase = 'base_url', _kTheme = 'theme_mode';

  /// Telefonda — asosiy server. Web'da — sayt qaysi serverdan ochilgan bo'lsa
  /// o'sha (masalan https://189-74-101-44.sslip.io/app → uning origin'i):
  /// bir manzil bo'lgani uchun CORS sozlash kerak emas.
  static String get defaultBaseUrl =>
      kIsWeb &&
          Uri.base.scheme.startsWith('http') &&
          Uri.base.host != 'localhost' &&
          Uri.base.host != '127.0.0.1'
      ? Uri.base.origin
      : 'https://189-74-101-44.sslip.io';

  @override
  AppSettings build() {
    final p = ref.watch(sharedPrefsProvider);
    final savedBase = p.getString(_kBase);
    final baseUrl = savedBase == 'https://189.74.101.44'
        ? defaultBaseUrl
        : savedBase ?? defaultBaseUrl;
    if (savedBase != null && savedBase != baseUrl) {
      Future<void>.microtask(() async {
        await p.setString(_kBase, baseUrl);
      });
    }
    return AppSettings(
      locale: p.getString(_kLocale) == 'latn' ? kLatn : kCyrl,
      baseUrl: baseUrl,
      theme: AppThemeMode.values.firstWhere(
        (mode) => mode.name == p.getString(_kTheme),
        orElse: () => AppThemeMode.light,
      ),
    );
  }

  Future<void> setLocale(Locale l) async {
    state = state.copyWith(locale: l);
    await ref
        .read(sharedPrefsProvider)
        .setString(_kLocale, l.scriptCode == 'Cyrl' ? 'cyrl' : 'latn');
  }

  Future<void> setTheme(AppThemeMode theme) async {
    state = state.copyWith(theme: theme);
    await ref.read(sharedPrefsProvider).setString(_kTheme, theme.name);
  }

  Future<void> setBaseUrl(String url) async {
    var u = url.trim();
    if (u.isEmpty) u = defaultBaseUrl;
    if (!u.startsWith('http')) u = 'https://$u';
    u = u.replaceAll(RegExp(r'/+$'), '');
    state = state.copyWith(baseUrl: u);
    await ref.read(sharedPrefsProvider).setString(_kBase, u);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
