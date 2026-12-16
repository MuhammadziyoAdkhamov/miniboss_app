import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/settings/app_settings.dart';
import 'core/widgets/color_picker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Ushlanmagan xato: $error\n$stack');
    return true;
  };
  await initializeDateFormatting('uz');
  // Ko'rinish va yozuv o'lchami birinchi kadrdan oldin o'qiladi.
  final settings = await SettingsStorage().load();
  unawaited(ColorPalette.instance.load());
  runApp(
    ProviderScope(
      overrides: [initialSettingsProvider.overrideWithValue(settings)],
      // Avtomatik qayta urinish o'chiq: xato ekranda "Qayta urinish" bilan.
      retry: (_, _) => null,
      child: const TikuvApp(),
    ),
  );
}
