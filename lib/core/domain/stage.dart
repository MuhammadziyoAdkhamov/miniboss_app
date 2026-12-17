import 'package:flutter/foundation.dart';

/// Ishlab chiqarish bo'limi. Ro'yxat serverdan keladi (`/departments`) va
/// sozlanadi; quyidagi kodlar o'z rangi va ikonkasiga ega. Hodim lavozimi ham
/// shu kodlardan biri.
@immutable
class Stage {
  const Stage(this.api, this.title, [String? position]) : _position = position;

  static const bichuv = Stage('bichuv', 'Bichuv', 'Bichuvchi');
  static const overlok = Stage('overlok', 'Overlok', 'Overlokchi');
  static const tikuv = Stage('tikuv', 'Chokchi', 'Chokchi');
  static const raspa = Stage('raspa', 'Raspa', 'Raspachi');
  static const chizka = Stage('chizka', 'Chizka', 'Chizkachi');
  static const chistka = Stage('chistka', 'Chistka', 'Chistkachi');
  static const dtf = Stage('dtf', 'DTF', 'DTFchi');
  static const piston = Stage('piston', 'Piston', 'Pistonchi');
  static const dazmol = Stage('dazmol', 'Dazmol', 'Dazmolchi');
  static const upakovka = Stage('upakovka', 'Upakovka', 'Upakovkachi');

  // chizka serverda yo'q: ro'yxatda bo'lsa model saqlanmaydi (9 ta bosqich;
  // DTF 2026-12-17 dan alohida bo'lim, chistkadan keyin).
  static const _known = [
    bichuv,
    overlok,
    tikuv,
    raspa,
    chistka,
    dtf,
    piston,
    dazmol,
    upakovka,
  ];

  static List<Stage> _all = _known;
  static List<Stage> _active = _known;

  /// Faol bo'limlar, server tartibida.
  static List<Stage> get values => _active;

  /// Serverdagi ro'yxat. Ishlatilmaydigan bo'lim nomi ham saqlanadi: eski
  /// yozuvlarda uchraydi.
  static void register(Iterable<({Stage stage, bool active})> list) {
    _all = [for (final e in list) e.stage];
    _active = [
      for (final e in list)
        if (e.active) e.stage,
    ];
  }

  /// API kodi (`bichuv`, ...).
  final String api;

  /// Bo'lim nomi.
  final String title;
  final String? _position;

  /// Shu bo'limdagi hodim lavozimi.
  String get position => _position ?? title;

  /// Tartib raqami; ro'yxatda yo'q bo'lsa oxirida.
  int get index {
    final i = _all.indexOf(this);
    return i < 0 ? 999 : i;
  }

  /// Bichuv va Upakovka doim yoqilgan.
  bool get alwaysOn => this == bichuv || this == upakovka;

  /// Kod bo'yicha; noma'lum kod o'z nomi bilan chiqadi.
  static Stage parse(String s, [String? name]) =>
      tryParse(s) ?? Stage(s, name ?? s);

  static Stage? tryParse(String? s) {
    if (s == null) return null;
    for (final e in _all) {
      if (e.api == s) return e;
    }
    for (final e in _known) {
      if (e.api == s) return e;
    }
    return null;
  }

  /// Server nomi bilan; lavozim nomi ma'lum bo'lsa o'shandan.
  static Stage named(String code, String name) {
    for (final e in _known) {
      if (e.api == code) {
        return e.title == name ? e : Stage(code, name);
      }
    }
    return Stage(code, name);
  }

  @override
  bool operator ==(Object other) => other is Stage && other.api == api;

  @override
  int get hashCode => api.hashCode;

  @override
  String toString() => 'Stage($api)';
}
