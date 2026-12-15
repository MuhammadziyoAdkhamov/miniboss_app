# Tikuv sexi — Flutter ilovasini qayta loyihalash (arxitektura va reja)

Sana: 15.12.2026. Asos: `docs/TZ.md` (v2, API bilan moslashtirilgan) va backend Swagger (`https://189-74-101-44.sslip.io/api/v1`, 52 yo'l).

Qaror (15.12): ilova TZ bo'yicha **yangidan quriladi**. Hozirgi kod (1.0.12) `main` da qoladi, yangi ilova `tz-v2` branchida yoziladi. Eskidan faqat dizayn tokenlari, shriftlar va ikonka ko'chiriladi.

---

## 1. Texnologiya

| Qism | Tanlov | Izoh |
|---|---|---|
| State + DI | flutter_riverpod 3 (Notifier / AsyncNotifier) | `riverpod_generator` ishlatilmaydi, qo'lda yoziladi |
| Navigatsiya | go_router, `StatefulShellRoute.indexedStack` | Web'da har ekranning URL manzili |
| HTTP | dio + interceptorlar | Auth, refresh, Idempotency-Key, xato xaritasi |
| Modellar | freezed + json_serializable | Pul `int` (so'm), dollar/kg `Decimal` (satrdan) |
| Grafik | fl_chart | Faqat Statistika |
| Rasm | image_picker + `image` (1600 px ga kichraytirish) | Web'da fayl tanlash |
| Token | flutter_secure_storage | Web'da ham ishlaydi |
| Til | gen-l10n, `app_uz.arb` (lotin) | Kirill yo'q |
| Lokal baza | **yo'q** | drift, websocket, offline navbat olib tashlanadi |

Olib tashlanadigan paketlar: `drift`, `drift_flutter`, `drift_dev`, `web_socket_channel`, `cached_network_image` (kerak bo'lsa qoladi), `open_filex`, `crypto`, `shared_preferences`.
Qo'shiladigan: `freezed`, `freezed_annotation`, `json_serializable`, `json_annotation`, `build_runner`, `fl_chart`, `image`.

---

## 2. Papka tuzilishi

```
lib/
  main.dart                 # bootstrap(): xato ushlagichlar, ProviderScope, runApp
  app.dart                  # MaterialApp.router, tema, l10n
  core/
    api/                    # dio_client.dart, auth_interceptor.dart, idempotency.dart, api_error.dart, page.dart
    auth/                   # session (token + /me), role.dart, permissions.dart
    format/                 # money.dart (1 250 000 so'm), kg.dart (12,5 kg), date.dart
    widgets/                # AsyncBody (4 holat), SaveButton, NumField, DateField, ReadOnlyBanner, OfflineBanner, ConfirmDelete
  routing/                  # app_router.dart, menu.dart (rol → bo'limlar), guards
  theme/                    # tokens, ThemeData
  l10n/                     # app_uz.arb
  features/
    auth/                   # login, profil, parol
    home/                   # rolga qarab bosh ekran
    raw_materials/          # xomashyo
    expenses/               # xarajatlar
    workers/                # hodimlar
    models/                 # modellar (8 bosqich jadvali)
    batches/                # partiya ro'yxati, yangi partiya, partiya sahifasi, Bajarildi/Brak oynalari
    stock/                  # tayyor mahsulot ombori + harakatlar
    sales/                  # zaxiram, narx, sotuv (3 qadam), tarix, mijozlar
    payroll/                # oylik, hodim tafsiloti, avans, oylik berish
    users/                  # foydalanuvchilar (boshliq)
    activity/               # faoliyat lentasi
    stats/                  # statistika tablari
```

Har feature ichida: `data/` (repository: dio chaqiruvlari), `domain/` (freezed modellar), `presentation/` (ekranlar, notifierlar, widgetlar).

---

## 3. Umumiy qatlam (core)

**Dio interceptorlari (tartib bilan):**

1. `BaseUrl` — `--dart-define=API_URL` (standart: staging `/api/v1`).
2. `AuthInterceptor` — `Authorization: Bearer`. 401 da bitta umumiy `Completer` orqali `/auth/refresh` (bir vaqtda faqat bitta), so'rovni qaytaradi; refresh yiqilsa — tokenlar o'chiriladi, router loginga.
3. `IdempotencyInterceptor` — POST (`/auth/*` dan tashqari) uchun `Idempotency-Key`. Kalitni **forma** yaratadi (`SaveAction` bosilganda), qayta urinishda o'sha kalit ketadi.
4. `ErrorMapper` — `{error:{code,message,details}}` → `ApiFailure(code, message, field?)`. 422/409 `details` dagi maydon nomi forma maydoniga bog'lanadi.

**Formalar:** `SaveController` — holat (idle / saving / error), idempotency kaliti, server xatosini maydonga tarqatish. "Saqlash" saving paytida o'chiq.

**Ro'yxatlar:** `PagedList<T>` notifier — `page`, `limit=50`, pastga aylantirganda keyingi sahifa, pull-to-refresh, filtrlar o'zgarsa qayta yuklash.

**Internet:** `OfflineBanner` — dio `connectionError` bo'lsa tepada qizil "Internet yo'q", forma ma'lumoti saqlanadi, "Qayta urinish".

**Rol va ruxsat:** `Role {boss, headManager, assistantManager, storekeeper, seller}`. `Permissions` — `canEdit(section, filialId)`; Bosh manager 2/3-filial tanlasa `readOnly = true` (banner, FAB va long-press yashirin).

---

## 4. Ekran → endpoint xaritasi

| Ekran | GET | Yozish |
|---|---|---|
| Kirish | — | `POST /auth/login`, `/auth/refresh`, `/auth/logout` |
| Profil | `GET /me` | `POST /me/password` |
| Bosh ekran (manager) | `GET /batches?status=open`, `GET /stage-works?from=bugun` | — |
| Bosh ekran (omborchi) | `GET /raw-materials?in_stock=true`, `GET /stock` | — |
| Bosh ekran (sotuvchi) | `GET /seller/stock`, `GET /sales?from=bugun` | — |
| Xomashyo | `GET /raw-materials`, `GET /currency-rates?date=` | `POST/PATCH/DELETE /raw-materials` |
| Xarajatlar | `GET /expenses` | `POST/PATCH/DELETE /expenses` |
| Hodimlar | `GET /workers`, `GET /payroll/{id}?month=` (kartochka) | `POST/PATCH /workers` (bo'shatish: `is_active=false`) |
| Modellar | `GET /models` | `POST/PATCH/DELETE /models`, `POST /models/{id}/photo` |
| Partiyalar | `GET /batches` | `POST /batches` |
| Partiya sahifasi | `GET /batches/{id}` | `POST /batches/{id}/stage-works`, `PATCH/DELETE /stage-works/{id}`, `POST /batches/{id}/defects`, `DELETE /defects/{id}`, `PATCH /batches/{id}` (model), `PUT /batches/{id}/overhead` (boshliq) |
| Tayyor mahsulot | `GET /stock`, `GET /stock/moves` | — |
| Zaxiram | `GET /seller/stock` | `PUT /seller/prices/{model_id}` |
| Sotuv | `GET /clients`, `GET /seller/stock` | `POST /clients`, `POST /sales` |
| Sotuvlar tarixi | `GET /sales`, `GET /sales/{id}` | `POST /sales/{id}/cancel` |
| Mijozlar | `GET /clients`, `GET /sales?client_id=` | `POST/PATCH /clients` |
| Oylik | `GET /payroll?month=`, `GET /payroll/{worker_id}?month=` | `POST /advances`, `PATCH/DELETE /advances/{id}`, `POST /salary-payments`, `DELETE /salary-payments/{id}` |
| Foydalanuvchilar | `GET /users`, `GET /filials` | `POST/PATCH /users`, `POST /users/{id}/reset-password` |
| Faoliyat lentasi | `GET /activity` | — |
| Statistika | `GET /stats/overview|production|workers|stock|sales|finance|profit|batch-costs` | — |

---

## 5. Rollar va marshrutlar

| Marshrut | boss | head_manager | assistant_manager | storekeeper | seller |
|---|---|---|---|---|---|
| `/home` | → `/stats` | ✓ | ✓ | ✓ | ✓ |
| `/stats` | ✓ | | | | |
| `/batches`, `/batches/:id` | ✓ | ✓ (2/3 ko'rish) | ✓ | | |
| `/raw-materials`, `/expenses` | ✓ | ko'rish | ✓ | ✓ | |
| `/stock` | ✓ | ko'rish | ✓ | ✓ | |
| `/workers`, `/payroll` | ✓ | ✓ | ✓ | | |
| `/models` | ✓ | ✓ | ✓ | ko'rish | |
| `/sales`, `/seller-stock`, `/clients` | ✓ (`/sales`) | | | | ✓ |
| `/users` | ✓ | | | | |
| `/activity` | ✓ | ✓ | | | |
| `/profile` | ✓ | ✓ | ✓ | ✓ | ✓ |

Ruxsatsiz marshrutga kirilsa `redirect` → `/home`. Server baribir 403 qaytaradi.

---

## 6. Ishlash bosqichlari (TZ 10-bo'lim tartibida)

| # | Bosqich | Natija | Taxminiy hajm |
|---|---|---|---|
| 0 | Poydevor | `tz-v2` branch, eski `lib/` arxivga, pubspec tozalash, core (dio, auth, xato, format, widgetlar), tema, l10n, router skeleti | 1–2 kun |
| 1 | Kirish, rollar, foydalanuvchilar | Login (telefon), avtomatik kirish, menyu rolga qarab, profil, parol, Foydalanuvchilar CRUD | 1–2 kun |
| 2 | Ombor | Xomashyo (USD → so'm jonli), Xarajatlar (oylar bo'yicha guruh) | 1–2 kun |
| 3 | Modellar, hodimlar | Model formasi (rasm, qismlar chip, 8 bosqich jadvali, stavka), hodimlar (8 lavozim, bo'shatish) | 2 kun |
| 4 | Partiya | Ro'yxat (8 katakli progress), yangi partiya (bir nechta lot), partiya sahifasi, Bajarildi/Brak oynalari, tarix, tannarx (boshliq) | 3 kun |
| 5 | Ombor va sotuv | Tayyor mahsulot + harakatlar, Zaxiram va narx, sotuv 3 qadam, tarix, bekor qilish, mijozlar | 2–3 kun |
| 6 | Oylik | Oy jadvali, tafsilot, avans, oylik berish | 1–2 kun |
| 7 | Statistika, faoliyat | 7 ta tab (fl_chart), faoliyat lentasi | 2–3 kun |
| 8 | Sifat | Widget testlar (forma, menyu, ko'rish rejimi), `flutter analyze` toza, release APK + web | 1–2 kun |

Har bosqich oxirida: `flutter analyze` toza, staging serverda shu rol bilan qo'lda tekshiruv, commit.

---

## 7. Sinov uchun foydalanuvchilar

Staging'da har rol uchun test akkaunt bor (boshliq, bosh manager, 2 ta yordamchi manager, omborchi, sotuvchi) va har bosqich uchun 1 tadan hodim. Telefon va parollar faqat foydalanuvchida, repoga yozilmaydi.

---

## 8. Ochiq savollar

1. `/stats/*` javoblari Swagger'da sxemasiz — staging'dan namunani olib, freezed modellarini shunga qarab yozamiz.
2. Bosh manager Omborni ko'rganda 1-filialmi yoki hammasi — server qaytarganini ko'rsatamiz.
