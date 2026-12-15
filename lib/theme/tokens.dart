/// Dizayn tokenlari: matn o'lchami, oraliq, radius, ikonka.
/// Ekranlarda raqam o'rniga shular ishlatiladi.
library;

/// Matn o'lchamlari. Eng kichigi 15: mijoz kichik matnni yoqtirmaydi.
/// `AppTextScale` bularni telefonda ×1.15, planshetda ×1.3 qiladi.
abstract final class AppFont {
  /// Izoh, ikkilamchi ma'lumot.
  static const double caption = 15;

  /// Yorliq, kichik tugma, ro'yxat izohi.
  static const double label = 16;

  /// Asosiy matn.
  static const double body = 17;

  /// Ta'kidlangan asosiy matn.
  static const double bodyLarge = 18;

  /// Karta sarlavhasi.
  static const double title = 20;

  /// Bo'lim sarlavhasi, katta son.
  static const double titleLarge = 22;

  /// Sahifa ichidagi katta sarlavha.
  static const double headline = 26;

  /// Ekran sarlavhasi.
  static const double headlineLarge = 28;

  /// Asosiy ko'rsatkich (summa, dona).
  static const double display = 36;

  /// Eng katta raqam (PIN, asosiy summa).
  static const double hero = 40;
}

/// Oraliqlar: 4/8/12/16/24/32 shkalasi.
abstract final class AppSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Burchak radiuslari.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;

  /// Doira shaklidagi 44 px elementlar.
  static const double round = 22;
  static const double pill = 26;
}

/// Ikonka o'lchamlari.
abstract final class AppIcon {
  static const double sm = 18;
  static const double md = 22;
  static const double lg = 26;
  static const double xl = 32;
  static const double empty = 48;
}

/// Bosiladigan joyning eng kichik o'lchami.
const double kMinTap = 48;
