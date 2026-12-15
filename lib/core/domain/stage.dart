/// Ishlab chiqarishning 8 bosqichi (shu tartibda). Hodim lavozimi ham
/// shu kodlardan biri.
enum Stage {
  bichuv('Bichuv', 'Bichuvchi'),
  overlok('Overlok', 'Overlokchi'),
  tikuv('Tikuv', 'Tikuvchi'),
  raspa('Raspa', 'Raspachi'),
  chistka('Chistka', 'Chistkachi'),
  piston('Piston', 'Pistonchi'),
  dazmol('Dazmol', 'Dazmolchi'),
  upakovka('Upakovka', 'Upakovkachi');

  const Stage(this.title, this.position);

  /// Bosqich nomi.
  final String title;

  /// Shu bosqichdagi hodim lavozimi.
  final String position;

  /// API kodi (`bichuv`, ...).
  String get api => name;

  /// Bichuv va Upakovka doim yoqilgan.
  bool get alwaysOn => this == Stage.bichuv || this == Stage.upakovka;

  static Stage parse(String s) =>
      Stage.values.firstWhere((e) => e.name == s, orElse: () => Stage.bichuv);

  static Stage? tryParse(String? s) {
    if (s == null) return null;
    for (final e in Stage.values) {
      if (e.name == s) return e;
    }
    return null;
  }
}
