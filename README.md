# Tikuv sexi (mini BOSS 2.0)

Tikuv sexining xomashyo, ishlab chiqarish (8 bosqich), ombor, sotuv va oylik
hisobini yurituvchi Flutter ilova (Android, planshet, web). Faqat online:
barcha ma'lumot backend'da (`/api/v1`).

- Talablar: [docs/TZ.md](docs/TZ.md)
- Arxitektura va reja: [docs/ARXITEKTURA.md](docs/ARXITEKTURA.md)
- API: [docs/openapi.json](docs/openapi.json)

Ishga tushirish:

```
flutter pub get
dart run build_runner build
flutter run --dart-define=API_URL=https://189-74-101-44.sslip.io/api/v1
```

Eski ilova (1.0.12) kodi `legacy/` papkada faqat ma'lumot uchun saqlangan.
