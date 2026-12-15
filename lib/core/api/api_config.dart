/// Server manzili build vaqtida beriladi:
/// `flutter run --dart-define=API_URL=https://.../api/v1`.
const String kApiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://189-74-101-44.sslip.io/api/v1',
);

/// So'rov kutish vaqtlari.
const Duration kConnectTimeout = Duration(seconds: 15);
const Duration kReceiveTimeout = Duration(seconds: 30);

/// Ro'yxatlar uchun standart sahifa hajmi.
const int kPageLimit = 50;
