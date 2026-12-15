# mini BOSS: to'liq hujjat (hamma narsa bitta joyda)

Sana: 2026-12-11. Yozilgan manbalar: loyiha papkasi (`lib/`, `test/`, `release/`, `docs/`, ildizdagi barcha `.md` fayllar), `BACKEND_TOLIQ.md` (serverdan olingan faktlar, 2026-12-09), Lovable prompti (`/mnt/project-files/lovable/miniboss_lovable_prompt.md`), `tsex-logic` skill'i va loyiha xotirasi.

Bu hujjat boshqa fayllarni **o'rnini bosmaydi**, ularni bir joyga yig'adi. Ziddiyat bo'lsa, eng yangi sana yozilgan manba to'g'ri deb olingan va bu yerda ko'rsatilgan.

Hujjatda parol va telefon raqamlari yo'q.

---

## Mundarija

1. Qisqa xulosa
2. Maqsad va mijoz
3. Sex jarayoni (biznes)
4. Rollar
5. Texnologiya va arxitektura
6. Papka tuzilishi
7. Ekranlar va marshrutlar
8. Biznes qoidalar (formulalar bilan)
9. Ma'lumotlar modeli (server jadvallari)
10. API (endpointlar)
11. Internetsiz ishlash, sinxronizatsiya, WebSocket
12. Xavfsizlik: kirish, token, PIN
13. Dizayn va til
14. Versiyalar, yig'ish, tarqatish (APK, web, Windows)
15. Testlar
16. Holat: nima tayyor, nima yo'q
17. Xatarlar
18. Keyingi qadamlar
19. Qarorlar tarixi (xronologiya)
20. Lovable (React) varianti
21. Loyiha fayllari xaritasi
22. Ishlash qoidalari (AI va dasturchi uchun)

---

## 1. Qisqa xulosa

- **Nima:** mini BOSS — bolalar kiyimi tikadigan sex uchun boshqaruv ilovasi. Flutter (Android, Windows, web; iOS kodi bor, lekin ishlatilmaydi).
- **Nima qiladi:** ish yozish (bichuv → tikuv → … → upakovka), zanjir qoldig'i, mato ombori, tayyor mahsulot va sotuv, 15 kunlik ishbay oylik, zakazlar, xodimlar, ishbay narxlar, tannarx va foyda, brak, bozorlik xarajatlari, Excel hisobotlar, filiallar, internetsiz navbat, jonli yangilanish (WebSocket).
- **Server:** FastAPI + PostgreSQL, `https://189-74-101-44.sslip.io` (eski manzil `https://189.74.101.44`, CORS yo'q). Serverda 132 yo'l / 186 amal, 33 jadval (2026-12-09). Repodagi `docs/openapi.json` eskirgan (75 yo'l).
- **Oxirgi versiya:** `1.0.9+11` (pubspec). APK'lar `release/` da (1.0.0 dan 1.0.9 gacha), web zip 1.0.5 / 1.0.7 / 1.0.9.
- **Holat:** 5-dekabrda ~85% deb baholangan. 6–10-dekabr oralig'ida katta ish qilingan (tannarx/foyda serverga ko'chdi, brak bo'limi, komplekt sotuvi, zanjir bloklari, 278/278 test). Hozirgi baho: **~90%**. Asosiy qolgan narsa — **haqiqiy telefonda, haqiqiy serverda to'liq sinov** va bir qancha server ishlari.

---

## 2. Maqsad va mijoz

- Mijoz: kichik tikuv sexi egasi (bos). 3 ta filial. Bolalar kiyimi: dvoyka (2 qism) va troyka (3 qism, masalan Kofta + Ishton + Kostyum).
- Maqsad: qog'oz daftarni almashtirish. Kim qancha ish qildi, mol qaysi bosqichda turibdi, omborda nima bor, nima sotildi, kimga qancha oylik — bir ilovada.
- Foydalanuvchilar texnik emas. Shuning uchun (tsex-logic qoidasi): katta shrift, katta tugmalar, chiplar, `−/+` stepperlar, har ekranda bitta asosiy vazifa, kam bosish, "daftardek tushunarli".
- Mijoz "minimal ilova" so'ragan: "Berildi/topshirdi" alohida hisobi va boshliq uchun pastki menyu qo'shilmagan.
- Mijozga ko'rsatish 2026-12-06 ga rejalashtirilgan edi (natijasi hujjatlarda yozilmagan).

---

## 3. Sex jarayoni (biznes)

### 3.1. Zanjir

```
Mato ombori → Bichuv → [Averlok] → [DTF] → Tikuv → (Kichik ombor) → Chistka → Dazmol → Upakovka → Tayyor ombor → Sotuv
```

- Kvadrat qavsdagilar ixtiyoriy (model o'tmasligi mumkin; `modellar.dtf_yoqilgan` yoki shu bosqichda yozuv yo'qligi bilan aniqlanadi).
- **Kichik ombor** — zanjir bosqichi emas, chetdagi joy: tikuvdan qabul qilinib, darhol chistkaga o'tmagan mol shu yerda turadi. Chistka baribir tikuvdan oladi.
- **Upakovka** — yakuniy bosqich (`bolimlar.yakuniy_bosqich = true`). Shu yerda qabul qilingan dona tayyor omborga o'tadi.
- Ilovadagi zanjir kodi (`stock_chain.dart`): `cutting → averlok → sewing → raspa → cleaning → ironing → packaging`. Bosqich bo'lim **nomidan** aniqlanadi (regex: "бичув", "аверлок|кичик омбор", "тикув|чок", "распа", "чистка", "дазмол", "упаковка"). Nomi tanilmasa va bo'lim yakuniy bo'lsa — upakovka.
- Averlok, raspa, chok faqat oylik uchun ham ishlatiladi (ba'zi hujjatlarda "zanjirga kirmaydi" deyilgan, 2026-12-06).

### 3.2. Holatlar
Har bosqichda ish ikki holatdan o'tadi:
- **Jarayonda** — ish ishchiga berildi.
- **Qabul qilindi** — sanab olindi.

Oylik, keyingi bosqich qoldig'i va tayyor ombor **faqat "Qabul qilindi"** bo'yicha hisoblanadi.

### 3.3. Komplekt
- Komplekt soni = modelning qismlari bo'yicha **eng kam** son. Misol: 70 Kofta + 50 Ishton = 50 komplekt.
- Qismlar turli kunda yozilsa ham bir marta sanaladi.
- Sotuvda "Кофта + Иштон" bitta tanlov (sukut bo'yicha).

### 3.4. Brak
- Qabulda belgilanadi (`brak_soni`). Tuzatilgan brak o'sha bosqichda yaroqli dona bo'lib qaytadi.
- Brak va tuzatilgan donaga ish haqi yo'q.

### 3.5. Filiallar
- 3 filial, har birida bir xil zanjir. Bo'limlar filialga biriktiriladi (`bolimlar.filial_id`). Bir nechta filial bo'lsa bos ko'radigan bo'lim nomi "Тикув · Чилонзор" ko'rinishida.
- Filialga biriktirilgan xodim faqat o'z filialini ko'radi (server ajratadi). `filial_id = null` — hamma filial.

---

## 4. Rollar

Ilovadagi `Role` enum (`lib/features/auth/domain/user.dart`): `bos, admin, boshqaruvchi, sotuvchi, omborchi, tikuvchi`. Noma'lum rol bilan kirilsa "bu rol uchun bo'lim yo'q" deyiladi.

| Rol | Kim | Ilovaga kiradi | Filial | Asosiy ishi |
|---|---|---|---|---|
| `bos` (boshliq) | Sex egasi | ha | hammasi | hamma narsa: pul, narx, oylik to'lash, hisobot, tannarx/foyda, ruxsatlar, parollar, audit, bekor qilish |
| `admin` | Asosiy boshqaruvchi | ha | hammasi, yozishda tanlaydi | zanjir, bo'limlar, xodim, ombor, zakaz, ish yozish |
| `boshqaruvchi` | Filial boshqaruvchisi | ha | faqat o'ziniki | ish yozish (bichuv…upakovka), o'z ishchilari, model, rasm, zakaz, brak |
| `sotuvchi` | Sotuvchi | ha | o'ziniki | tayyor moldan sotuv, mijozlar, zakaz, o'z oyligi |
| `omborchi` | Omborchi | ha | o'ziniki; filialsiz bo'lsa yozishda tanlaydi | mato kirim/chiqim, bichuvga berish, brak, qoldiqni tuzatish, bozorlik xarajatlari |
| `tikuvchi` | Ishchi | **serverda yo'q** (telefon/parol shart emas) | o'ziniki | unga ish yoziladi, oylik hisoblanadi |

Eslatma: ilovada tikuvchi uchun sahifalar bor ("Mening ishim", "Mening oyligim"), lekin qaror bo'yicha ishchi ilovaga kirmaydi. `tsex-logic` skill'ida esa 5 rol deyilgan (Boshliq, Admin, Boshqaruvchi 1, Boshqaruvchi 2, Sotuvchi) — bu eski tavsif, kodda 6 rol.

### 4.1. Ilovadagi ruxsat qoidalari
- `writesWork` (ish yozadi): bos, admin, boshqaruvchi.
- `seesMoney` (narx va summa ko'rinadi): bos, admin. Server narx maydonlarini boshqa rollarga **umuman yubormaydi** (null emas, yo'q).
- `managesOrders` (zakaz yaratish, holat, o'chirish): bos, admin.
- Boshqa filial modelini o'chirish va umumiy rang/qism nomini o'zgartirish: faqat bos va admin.
- Xodimni o'chirib bo'lmaydi, faqat bloklanadi.

### 4.2. Marshrutlarga kirish (`app_router.dart`, `_access`)

| Marshrut | Rollar |
|---|---|
| `/ish-yozish`, `/bugun-yozganlarim`, `/bichuv`, `/tikuv`, `/upakovka`, `/modellar`, `/tahlil` | bos, admin, boshqaruvchi |
| `/men/ish` | tikuvchi |
| `/sotuv`, `/mijozlar` | sotuvchi |
| `/sotuvlar` | bos, sotuvchi |
| `/ombor` (mato), `/xarajatlar` | bos, admin, boshqaruvchi, omborchi |
| `/oylik`, `/hisobotlar`, `/moliya`, `/ruxsatlar`, `/parollar`, `/ozgarishlar-tarixi` | bos |
| `/tarix` | bos, admin, boshqaruvchi |
| `/men/oylik` | sotuvchi, tikuvchi |
| `/buyurtmalar` | bos, admin, sotuvchi, boshqaruvchi |
| `/rasmlar`, `/xodimlar`, `/braklar` | bos, admin, boshqaruvchi |
| `/yuborilmaganlar` | bos, admin, boshqaruvchi, sotuvchi, omborchi |
| `/profil` | hamma |

Server 403 baribir asosiy himoya; ilova cheklovi faqat qulaylik uchun.

### 4.3. Pastki menyu (`adaptive_scaffold.dart`)
- Bos: pastki menyu yo'q, chapda **≡ menyu** (BossDrawer): Asosiy, Ishlab chiqarish (ish yozish, bugungi ish hajmi, braklar, modellar), Sotuv (sotuvlar, zakazlar), Moliya (oylik, moliya hisobot, tahlil, ombor, xarajatlar, dollar kursi), Sozlamalar (xodimlar, audit), Chiqish.
- Admin: Bosh, Ombor, Bozorlik.
- Boshqaruvchi: Bosh, Rasmlar, Zakazlar (yangi zakaz soni belgisi bilan).
- Sotuvchi: Bosh, Sotuv, Mening sotuvlarim, Mening oyligim.
- Omborchi: Bosh, Ombor, Bozorlik.
- Tikuvchi: Bosh, Mening ishim, Mening oyligim.
- Kenglik ≥ 720 px — chapda NavigationRail, aks holda pastda NavigationBar.

---

## 5. Texnologiya va arxitektura

### 5.1. Stack (`pubspec.yaml`, versiya `1.0.9+11`, Dart `^3.13.0`)
- Holat va DI: `flutter_riverpod ^3.5.0` (faqat `Notifier/AsyncNotifier/FutureProvider/StreamProvider/Provider`; `StateProvider`, `StateNotifier` taqiqlangan).
- Navigatsiya: `go_router ^18.1.5`.
- Tarmoq: `dio ^5.11.1`, `web_socket_channel ^3.0.3`, `connectivity_plus ^7.3.2`.
- Lokal baza: `drift ^2.35.4` + `drift_flutter` (web'da `sqlite3.wasm` + `drift_worker.js`).
- Xavfsiz saqlash: `flutter_secure_storage ^11.2.0`; sozlamalar: `shared_preferences`.
- Pul: `decimal ^3.2.7` (double taqiqlangan).
- Boshqa: `uuid`, `intl`, `cached_network_image`, `image_picker`, `path_provider`, `open_filex`, `crypto` (PIN hash), `web`.
- Dev: `flutter_lints`, `drift_dev`, `build_runner`.

### 5.2. Qatlamlar
- **Feature-first:** `lib/features/<feature>/{data, domain, presentation}`.
- Har feature'da `abstract class XRepository` + `DemoXRepository` (xotirada, `data/demo/demo_store.dart`) + `ApiXRepository` + `xRepositoryProvider`. Tanlov `apiModeProvider` orqali: haqiqiy login bo'lsa API, demo kirishda Demo.
- Ekranlar faqat provider orqali o'qiydi/yozadi.
- Namuna repozitoriy: `features/ish_yozish/data/work_repository.dart` (`ApiWorkRepository`, ~44 KB — eng katta mantiq).
- Tannarx, foyda, ombor qiymati, jarayon hisobi — **serverda** (`app/services/tannarx.py`); ilovada faqat javob shakllari (`moliya/domain/cost_engine.dart`).
- Zanjir qoldig'i va "qancha yozish mumkin" hisobi — ilovada (`ish_yozish/domain/stock_chain.dart`), serverda ham `GET /hisobotlar/zanjir` bor.
- Xatolar: `ApiException` → `context.toastError(e)`; server `detail` matni `context.tr()` bilan lotinlashadi.

### 5.3. Ishga tushish (`main.dart`)
`WidgetsFlutterBinding` → `FlutterError.onError` (faqat debug'da ko'rsatadi) → `PlatformDispatcher.onError` → `SharedPreferences` → `ProviderScope(overrides: sharedPrefsProvider)` → `MiniBossApp`.

### 5.4. Tarmoq
- `dio_provider.dart`: `baseUrl` sozlamadan, `connectTimeout` 10 s, `receiveTimeout` 30 s.
- `auth_interceptor.dart`: Bearer token, 401 da bitta `POST /auth/yangilash` (refresh token har safar almashadi).
- `offline_cache_interceptor.dart`: har muvaffaqiyatli GET javobi drift `meta` ga saqlanadi; internet yo'q bo'lsa keshdan beriladi.
- Server manzili: telefonda sukut `https://189-74-101-44.sslip.io`; eski `https://189.74.101.44` saqlangan bo'lsa avtomatik yangisiga almashtiriladi. Web'da sayt qaysi serverdan ochilgan bo'lsa o'sha (CORS kerak emas).

---

## 6. Papka tuzilishi

```
lib/
  main.dart, app.dart
  core/
    data/        branch_repository, catalog_repository, reference
    finance/     currency_rate (USD kursi)
    models/      catalog
    network/     dio_provider, auth_interceptor, offline_cache_interceptor, api_exception, api_mode
    router/      app_router (_access jadvali), routes
    storage/     settings (til, server, tema), token_storage
    sync/        sync_service, sync_controller, ws_client, offline_writer, sync_tables
    theme/       app_colors (light | dark | blackGold), app_theme
    utils/       format (dec, fmtNum), date_text, translit, save_file (io/web)
    widgets/     kit (ChoiceGroup, QtyStepper, GoldTile...), ui (AppTextScale, productLabel), adaptive_scaffold, excel_button, logout
  data/
    demo/        demo_store, demo_deps (namoyish rejimi)
    local/       database (drift: SyncRows, Outbox, Meta), database.g.dart
  features/
    audit, auth, brak, buyurtma, catalog, hisobot, home (+ boss/boss_drawer),
    ish_yozish, moliya, ombor, oylik, profil, sotuv, sync, xarajat, xodimlar
  l10n/          app_uz_Cyrl.arb (manba), app_uz.arb (lotin, avtomatik), app_localizations*.dart (generatsiya)
test/            20+ test fayli, shots/ (ekran suratlari), failures/ (golden farqlari)
release/         APK va web zip'lar
docs/            mini_boss_dizayn.pdf (24 ekran), openapi.json (eskirgan)
tool/            gen_latin_arb.dart (kirill → lotin)
assets/          logo.png (ilova ikonkasi)
```

---

## 7. Ekranlar va marshrutlar

| Ekran (fayl) | Marshrut | Nima qiladi |
|---|---|---|
| Kirish (`login_screen.dart`) | `/login` | telefon + parol; "Server" tugmasi; demo "Tez kirish" faqat debug yoki DEMO yig'mada |
| PIN (`pin_screen.dart`) | `/pin`, `/pin-setup` | 4 xonali PIN o'rnatish va ochish; 5 xato → chiqarib yuboradi |
| Bosh sahifa (`home_screen.dart`, `boss_overview.dart`) | `/` | rolga qarab (pastda) |
| Ish yozish (`work_screen.dart`, `model_work_card.dart`) | `/ish-yozish`, `/bosqich/:id`, `/bichuv`, `/tikuv`, `/upakovka` | bo'lim → ishchi → model → qism → rang → son; tez qo'shish (oxirgi 30 kundagi 6 ta ish); `+10/+14/+15`; bichuvda mato, kg, qavat, marker rasmi |
| Bugun kiritilgan ish (`today_entries_screen.dart`) | `/bugun-yozganlarim` | tahrir, o'chirish, holat, "Brak deb belgilash"; zanjir tekshiruvi |
| Bo'lim (`department_screen.dart`) | `/bolim/:id` | bo'lim kunlik ishi |
| Ishchi tarixi (`worker_history_screen.dart`) | `/ishchi/:id/tarix` | ishchining kunlar bo'yicha ishi |
| Mening ishim (`my_work_screen.dart`) | `/men/ish` | tikuvchi |
| Sotuv (`sale_screen.dart`) | `/sotuv` | qoldiqdan model → rang/razmer → son → xaridor (majburiy, "Boshqa xaridor" bor); komplekt |
| Sotuvlar (`sales_screen.dart`) | `/sotuvlar` | ro'yxat (sahifalab), bosda filial va foyda |
| Mijozlar (`customers_screen.dart`) | `/mijozlar` | |
| Mato ombori (`fabric_screen.dart`) | `/ombor` | qoldiq; Келди (kirim, narx, valyuta), Бичувга, Брак, Қайтди, qoldiqni tuzatish; "Келди · Бичувга · Брак" qatori |
| Bozorlik/xarajatlar (`expenses_screen.dart`) | `/xarajatlar` | turlar: ijara, kommunal, bozorlik, boshqa; UZS/USD; bos bekor qiladi |
| Oylik (`salary_screen.dart`) | `/oylik` | 15 kunlik davr, ishbay + belgilangan, bonus, jarima, to'lov, yopish/ochish, Excel |
| Oylik tarixi (`history_screen.dart`) | `/tarix` | |
| Mening oyligim (`my_salary_screen.dart`) | `/men/oylik` | |
| Zakazlar (`orders_screen.dart`, `order_detail_screen.dart`) | `/buyurtmalar`, `/buyurtmalar/:id` | ro'yxat, yaratish (mijoz nomi bo'yicha topadi yoki ochadi), holat; kechiksa qizil |
| Xodimlar (`staff_screen.dart`) | `/xodimlar` | qo'shish, filial, bo'lim, bloklash, "Hamma qurilmadan chiqarish"; boshqaruvchi faqat o'z ishchilarini ko'radi |
| Ruxsatlar (`permissions_screen.dart`) | `/ruxsatlar` | bos: xodimga ruxsatni alohida yoqish/o'chirish |
| Parollar (`passwords_screen.dart`) | `/parollar` | bos: hamma xodimga yangi parol (kamida 8 belgi) |
| Modellar (`models_screen.dart`, `edit_sheets.dart`, `model_info_sheet.dart`) | `/modellar` | model, kod, qismlar (tarkib), rang, qo'shimcha xizmat, nastel; "Ishbay narxlar" (bos); "i" — narxlar va tannarx |
| Rasmlar (`photos_screen.dart`, `model_photo.dart`) | `/rasmlar` | model rasmlari (token bilan yuklanadi) |
| Moliya / Hisobotlar (`finance_screen.dart`, `model_cost_card.dart`) | `/moliya`, `/hisobotlar` | foyda, pul oqimi, Excel |
| Tahlil (`analytics_screen.dart`, `money_analytics.dart`) | `/tahlil` | mato va tayyor mahsulot qiymati |
| Braklar (`defects_screen.dart`) | `/braklar` | Tuzatilmagan / To'g'irlangan |
| O'zgarishlar tarixi (`audit_screen.dart`) | `/ozgarishlar-tarixi` | audit jurnali |
| Profil (`profile_screen.dart`) | `/profil` | ism, til (kirill/lotin), tema, parolni tiklash, yuborilmaganlar soni |
| Yuborilmaganlar (`outbox_screen.dart`) | `/yuborilmaganlar` | navbat: kutmoqda / rad etildi (sababi bilan) |

### 7.1. Bosh sahifalar (rolga qarab)
- **Bos** (`BossOverview`): ≡ menyu; "Umumiy | filial" tablari; "Jarayon" (katta raqam — jarayonda, pastda — bugun qabul); zanjir kartochkalari; filiallar bo'yicha; oylik; model kartasida tannarx; dollar kursi (cbu.uz, qo'lda o'zgartirish mumkin).
- **Admin:** zanjir (`_ChainGrid`), boshqaruvchilar ro'yxati, filial filtri, "Boshqa bo'limlar".
- **Boshqaruvchi:** filial belgisi, zanjir, o'z ishchilari (`branchStaffProvider`), joriy davr oyligi (`_BranchSalary`, 403 bo'lsa yashirinadi), braklar.
- **Sotuvchi:** tayyor qoldiq, "Sotuv yozish", bugungi sotuv.
- **Omborchi:** bugungi kirim, oxirgi kirimlar, "Харажат ёзиш", bugungi sarf.
- **Tikuvchi:** bugungi dona, mening ishlarim, mening oyligim.
- Hamma rolda: rad etilgan navbat bo'lsa qizil banner (`_RejectedBanner`).

---

## 8. Biznes qoidalar (formulalar bilan)

### 8.1. Zanjir qoldig'i
- **Bosqichga kelgani** = oldingi bosqichda `qabul_qilindi` bo'lgan `soni` yig'indisi. Kalit: filial, model, qism (`tur_id`), rang.
- **Bo'sh qolgani** = kelgani − shu bosqichda yozilgani (jarayonda + qabul).
- Bichuvga cheklov yo'q (oldingi bosqich yo'q).
- Ortiqcha yozish: ilova bloklaydi ("Олдинги бўлимдан фақат N та келган"). **Serverda hali yo'q** — ikki kishi bir vaqtda yoki internetsiz yozsa o'tib ketadi.
- Kamaytirish / o'chirish / "Jarayonda"ga qaytarish keyingi bosqich olganidan pastga tushirsa — ilova bloklaydi ("Кейинги бўлим бундан N тасини олган").
- Misol: Bichuv 100 Kofta Qizil qabul qildi, Tikuv 70 yozdi. Yana 40 → blok ("фақат 30 та").

### 8.2. Mato balansi
```
Qoldiq   = Kirim + Qaytdi − Bichuvga − Brak ± Tuzatish   (filial bo'yicha)
Berilgan = Bichilgan + Qaytgan + Chiqindi
```
- Bichuvda mato tanlanadi, kg ombordan avtomatik ayiriladi; bichuv yozuvi o'chirilsa mato qaytadi; tahrirda kg o'zgarmaydi.
- "1 кг нархи"ni **doim boshqaruvchi (admin) kiritadi** (qaror 2026-12-02). Keyinroq omborchi ham kirim narxini yozadi.
- Mato kirimi va xarajatda `valyuta` (UZS/USD), `kurs`, `narx_asl`/`summa_asl`.
- Hozir `Қайтди` server tomonida `kirim` sifatida, izohda "Қайтди" bilan yoziladi (narxsiz kirim — kirim hisobotini buzadi). Server `qaytdi` turini qo'shishi kerak.

### 8.3. Ishbay narx va oylik
- Narx `ishbay_narxlar(model_id, tur_id, bolim_id, narx, amal_boshi, amal_oxiri)`. Yangi narx qo'shilsa eskisi avtomatik yopiladi. Yozuvda narx muzlatiladi.
- Ish haqi (1 dona, bosqich B) = `bosqich_narxi[B] + qoshimcha_xizmat_narxi` (A variant, tasdiqlangan). Misol: tikuv 3 000 + qo'shimcha 200 = 3 200 so'm.
- `summa = (soni − tuzatilgan_soni) × narx`.
- Davr: har oyda **1–15** va **16–oy oxiri**. Joriy davr bos uchun avtomatik ochiladi.
- Faqat `qabul_qilindi` hisoblanadi. Yopilgan davrda hech kim o'zgartira olmaydi.
- Turlari: `ishbay | belgilangan`, bonus, jarima. To'lov: `avans | oylik`, `naqd | karta`.
- Narxsiz ishbay qatorda "Narx qo'yilmagan" deyiladi.
- Ochiq savol: komplektga haq faqat hamma qism qabul qilinganda to'lansinmi (hozir har qism alohida).

### 8.4. Tannarx va foyda (serverda, faqat bos ko'radi)
```
1 kg mato narxi = shu mato kirimlarining o'rtacha og'irlikli narxi
material (1 qism) = kesishlarda olingan mato qiymati ÷ bichilgan qismlar (kesish yo'q bo'lsa — nastel normasi)
ish haqi (1 qism) = bosqichda haqiqatda to'langan o'rtacha narx (bo'lmasa — belgilangan narx)
foyda = tushum − sotilganlar tannarxi − xarajatlar − mato braki − dona braki
```
- Misol: 1 nastel 1.2 kg × 6$ ÷ 12 = 0.60$.
- Mato xaridi va oylik to'lovi — "Pul oqimi" kartasida (foydaga kirmaydi).
- Tannarxdan arzon sotish to'xtatiladi (400).
- Dollar kursi: server kuniga bir marta cbu.uz dan oladi; bos qo'lda o'zgartirsa shu kun hammada o'sha kurs.

### 8.5. Sotuv
- Tayyor ombor = yakuniy bosqichda `qabul_qilindi` − sotilgan, filial bo'yicha.
- Ombordan ko'p sotish taqiqlangan (`OMBORDAN_KOP_SOTISH = False`, 2026-12-09 da qo'yildi; `BACKEND_TOLIQ.md` 0-bo'limida hali ❌ deb turibdi — tekshirilsin).
- Komplekt sotuvi: `POST /sotuvlar/komplekt`, bitta `komplekt_uuid`; narx qismlarga tannarx ulushi bo'yicha bo'linadi.
- Komplekt narxini o'zgartirish: ilova `PUT /sotuvlar/komplekt/{uuid}` chaqiradi — **serverda yo'q (404)**.
- Navbatdagi (yuborilmagan) sotuvlar qoldiqdan ayriladi.

### 8.6. Brak
- `POST /ish-yozuvlari/{id}/brak` — faqat qabul qilingan yozuvdan.
- `POST /ish-yozuvlari/{id}/tuzatildi` — `tuzatilgan_soni ≤ brak_soni`.
- Yozuvning hammasini brak qilib bo'lmaydi (`soni > 0`): kamida 1 dona yaroqli qoladi, aks holda yozuvni o'chirish kerak.

### 8.7. Nom takrori
Model, rang, qism, mato, mijoz, filial nomi unique → 409 "Бу ном бор". Xodim nomi tekshirilmaydi (bir xil ismli odam bo'lishi mumkin). Model nomi hozir butun bazada unique; kerak: filial ichida.

### 8.8. Pul, sana, vaqt
- Pul faqat `Decimal`. Serverdan matn keladi (`"90000.00"`) → `dec()`. Ko'rsatish: `fmtNum()` + " сўм" ("1 140 000 сўм").
- Vaqt (`yaratilgan`) — UTC → `parseUtc` (Toshkent devor soatiga). Sana (`sana`, `muddat`) — kalendar kun, o'girilmaydi (`parseDay`). Bugun: `tashkentToday()`.
- Internetsiz yozilgan ish va sotuv serverga **`sana` bilan** ketadi (aks holda 15-da yozilib 16-da yuborilgan ish keyingi oylik davriga o'tib ketardi).

---

## 9. Ma'lumotlar modeli (server jadvallari, asosiylari)

| Jadval | Muhim maydonlar |
|---|---|
| `filiallar` | id, nomi (unique), manzil, faol |
| `bolimlar` | id, filial_id, nomi, bosqich (`bichuv/averlok/dtf/tikuv/chistka/dazmol/upakovka/boshqa`; kerak: `kichik_ombor`), tartib, yakuniy_bosqich, faol, rasmli, bichuv. UNIQUE(filial_id, nomi) |
| `foydalanuvchilar` | id, fio, ism, familiya, telefon (unique, +998…), parol_hash, rol, filial_id, bolim_id, belgilangan_oylik, faol, ruxsatlar (JSON); tikuvchida telefon/parol yo'q |
| `boshqaruvchi_bolimlari` | boshqaruvchi qaysi bo'limlarga yoza oladi |
| `mahsulot_turlari`, `ranglar` (hex_kod), `razmerlar` (tartib) | umumiy, nomi unique |
| `modellar` | id, nomi, model_code, tarkib (JSON: tur_id ro'yxati), tavsif, rasm, filial_id, dtf_yoqilgan, qoshimcha_xizmat_nomi/narxi, nastel_kg, nastel_dona, nastel_mato_id, faol |
| `ishbay_narxlar` | model_id, tur_id, bolim_id, narx, amal_boshi, amal_oxiri |
| `ish_yozuvlari` (asosiy) | uuid, sana, ishchi_id, bolim_id, buyurtma_id, model_id, tur_id, rang_id, razmer_id, soni, holat, brak_soni, tuzatilgan_soni, tuzatilgan_sana, narx, qoshimcha_xizmat_narxi_snapshot, summa (hisoblanadi), bichuv: mato_id, mato_kg, mato_metr, mato_eni, qavat_soni, qavatdagi_dona, marker_rasm, kesish_uuid; izoh, yozgan_id, ochirilgan |
| `ish_topshiriqlari` | serverda bor, ilova ishlatmaydi (oqim `ish_yozuvlari.holat` orqali) |
| `matolar` | id, nomi (unique), olchov (kg/metr), rang_id, min_qoldiq, rasm, faol |
| `mato_harakatlari` | mato_id, filial_id, harakat_turi (`kirim/bichuvga/brak/tuzatish`; kerak: `qaytdi`), miqdor, narx, valyuta, kurs, narx_asl, jami_summa, yetkazuvchi_id, rang_id, buyurtma_id, sana, yaratgan_id, izoh |
| `yetkazib_beruvchilar` | |
| `sotuvlar` | uuid, sana, filial_id, model_id, tur_id, rang_id, razmer_id, soni, mijoz_id, buyurtma_id, narx, sold_price, cost_price_snapshot, jami_summa, bergan_id, izoh, komplekt_uuid |
| `mijozlar`, `mijoz_qarzlari` | qarz (+), tolov (−) |
| `oylik_davrlari`, `oylik_hisoblari`, `oylik_tolovlari` | ochiq/yopiq; ishbay/belgilangan; avans/oylik |
| `ombor_yozuvlari`, `kassa_yozuvlari`, `kurslar` | omborchi, bos kassasi, USD |
| `buyurtmalar` (+ tarkibi, korishlar), `ish_rasmlari`, `audit_jurnali`, `kirish_sessiyalari`, `asosiy_ombor_*` | |

Eski ilova versiyalari izohga `[J]` (jarayonda) va `[M:id:kg]` (mato) yozardi; server ularni o'qiydi, moslik saqlanadi.

### 9.1. Ilovaning lokal bazasi (drift, `schemaVersion = 1`, migratsiya strategiyasi bor)
- `SyncRows(entity, rowId, json)` — serverdan kelgan qatorlar JSON ko'rinishida.
- `Outbox(seq, opId unique, method, path, body, status = kutmoqda/rad_etildi, error, createdAt)` — internetsiz navbat. **Hech qachon o'chirilmaydi** (migratsiyada ham).
- `Meta(key, value)` — kursor, GET kesh.

---

## 10. API (endpointlar)

To'liq ro'yxat: `BACKEND_TOLIQ.md` 5-bo'lim. Qisqa:

| Guruh | Endpointlar |
|---|---|
| Auth | `POST /auth/kirish`, `/auth/yangilash`, `/auth/chiqish`; `GET/PUT /auth/men`, `PUT /auth/men/parol`, `GET /auth/men/sessiyalar` |
| Filial | `GET/POST /filiallar`, `PUT/DELETE /filiallar/{id}` |
| Bo'lim | `GET/POST/PUT /bolimlar`, `DELETE /bolimlar/{id}`, `/bolimlar/{id}/ishchilar` |
| Xodim | `/foydalanuvchilar` (+ `/parol`, `/bloklash`, `/chiqarish`, `/bolimlar`, `/rasm`, `/ruxsatlar`), `GET /ruxsat-turlari` |
| Katalog | `/modellar`, `/ranglar`, `/mahsulot-turlari`, `/razmerlar`, `GET /malumotnomalar`, `PUT/DELETE /modellar/{id}/rasm` |
| Ish | `POST/GET /ish-yozuvlari`, `GET/PUT/DELETE /ish-yozuvlari/{id}`, `/brak`, `/tuzatildi`, `/marker`, `/bugun-yozganlarim`, `/yozuvchilar`, `/bolimlar/{id}/bugun`, `/men/ish-yozuvlari` |
| Narx | `GET/POST /ishbay-narxlar`, `PUT /ishbay-narxlar/{id}` |
| Mato | `/matolar`, `GET /ombor/mato-qoldigi`, `POST /ombor/mato-kirim`, `/ombor/bichuvga`, `/ombor/brak`, `/ombor/tuzatish`, `GET/PUT/DELETE /ombor/mato-harakatlari` |
| Sotuv | `GET /ombor/tayyor-mahsulot`, `/sotuvlar`, `POST /sotuvlar/komplekt`, `/mijozlar`, `/qarzlar` |
| Zakaz | `/buyurtmalar`, `/yangi`, `/korildi` |
| Oylik | `/oylik/davrlar`, `/oylik/tolovlar`, `GET /men/oylik`, `/oylik/davrlar/{id}/xodimlar` |
| Xarajat | `GET/POST /xarajatlar`, `POST /xarajatlar/{id}/bekor` |
| Hisobot | `/hisobotlar/foyda`, `/tannarxlar`, `/ombor-qiymati`, `/jarayon`, `/zanjir`, `/modellar/{id}/tannarx`, `/ishlab-chiqarish`, `/sotuv`, `/mato` (+ `/excel`), `/kurs/usd` |
| Boshqa | `/ish-rasmlari`, `/audit-jurnali`, `/rasmlar/*`, `/sync/pull`, `/sync/push`, `/health`, WebSocket `/ws` |
| Ilova ishlatmaydi | `/ish-topshiriqlari/*`, `/omborchi/*`, `/kassa/*`, `/asosiy-ombor/*`, `/panel/*` |

### 10.1. Xato kodlari
400/403/409/423 → `detail` matni (kirill) toast'da. 404 → "Топилмади". 422 → "Маълумот нотўғри киритилди". 429 → "Жуда кўп уриниш". 500 → detail + xato_id. Tarmoq/503 → "Интернет йўқ ёки сервер жавоб бермаяпти". 409 "Бу ёзувни бошқа одам ўзгартирди" — PUT ziddiyati.

### 10.2. Serverda yetishmaydigan narsalar (`BACKEND_TOLIQ.md`, ~19 soat ish)
1. ❌ `PUT /sotuvlar/komplekt/{uuid}` (ilova chaqiradi, 404) — 1 soat.
2. ❌/🟡 `OMBORDAN_KOP_SOTISH = False` + restart — 10 daqiqa (KAMCHILIKLAR'da qilindi deyilgan, tekshirish kerak).
3. ❌ Zanjir tekshiruvi serverda (`SELECT … FOR UPDATE`, 409) — 5 soat.
4. ❌ Bichuv yozuvi + mato chiqimi bitta tranzaksiyada (`mato_harakati_id` javobda) — 3 soat.
5. ❌ `qaytdi` harakat turi — 1.5 soat.
6. ❌ Omborchiga `GET /ombor/mato-harakatlari` (403) — 20 daqiqa.
7. ❌ Sotuvchidan model/rang/tur yaratish ruxsatini olish — 15 daqiqa.
8. ❌ Boshqaruvchi o'z ishchilariga avans va oylik to'lovi yozishi (mijoz talabi 2026-12-08) — 2 soat.
9. ❌ Model nomi `UNIQUE(filial_id, nomi)` — 1 soat.
10. 🟡 `PUT/GET /modellar/{id}/narxlar` (bosqich narxlari bitta joyda) — 3 soat.
11. ❌ Kichik ombor uchun `bosqich = kichik_ombor` — 30 daqiqa.
12. 🟡 Komplekt ish haqi qoidasi — savol.
13. ❌ `PUT /auth/men` `telefon` qabul qilsin — 1 soat.
14. 🟡 Mato katalogi filial bo'yicha — savol.
15. Mato harakatlari 1000 tadan oshsa `offset` kerak.
16. Har o'zgarishdan keyin yangi `openapi.json` repoga.

---

## 11. Internetsiz ishlash, sinxronizatsiya, WebSocket

- **OfflineWriter** (`core/sync/offline_writer.dart`): yozish avval serverga; tarmoq xatosida `Outbox`ga tushadi ("Navbatga qo'shildi"). Natija: `Sent` yoki `Queued`.
- Navbatga tushadigan amallar: mijoz yaratish, sotuv (yaratish/tahrir/o'chirish), ish yozuvi (yaratish, soni/izoh tahriri, o'chirish), mato kirim/bichuvga/brak, mato harakatini tahrir/o'chirish, xarajat. Xodim, narx, oylik, zakaz, rasm — faqat onlayn.
- Qism yoki rang tahriri baribir onlayn (server `IshYozuviUpdate` da `tur_id`/`rang_id` yo'q → ilova POST yangi + DELETE eski qiladi).
- **uuid qoidasi:** forma ochilganda bitta uuid; xatodan keyin yangisi yaratilmaydi; faqat muvaffaqiyatdan keyin. Server bir xil uuid'ni ikki marta yozmaydi.
- **Push:** `POST /sync/push {amallar: [{id, usul, yol, malumot}]}` → har amalga `{holat: ok | rad_etildi | xato}`. Rad etilgani `rad_etildi` bo'lib qoladi (qizil banner, sababi bilan), jimgina yo'qolmaydi.
- **Pull:** `GET /sync/pull?kursor=` → `jadvallar`, `ochirilganlar`, `keyingi_kursor`, `yana_bor`; bitta tranzaksiyada yoziladi.
- Navbat har **60 s** qayta yuboriladi (Wi-Fi bor, internet yo'q holati uchun); internet paydo bo'lsa darhol.
- **WebSocket** `wss://<server>/ws?token=…`: har 30 s `ping`; `{"tur":"ozgarish"}` → 1.5 s debounce bilan `syncAll` → 13 ta provider invalidate qilinadi (ekranlar yangilanadi). `closeCode 4001` — token yangilanib qayta ulanadi; boshqa uzilishda 1, 2, 4, 8 … 30 s kutadi.
- Chiqishda yuborilmagan yozuvlar bo'lsa tasdiq so'raladi ("N ta yozuv yuborilmagan").
- GET javoblari keshlanadi: internet yo'q bo'lsa oxirgi ma'lumot ko'rinadi.

---

## 12. Xavfsizlik: kirish, token, PIN

- Kirish: `POST /auth/kirish {telefon, parol, qurilma}` → access (30 daqiqa) + refresh token. 401 da bitta yangilash; refresh har safar almashadi.
- Tokenlar `flutter_secure_storage`da.
- PIN: SHA-256(`salt:pin`), salt 16 bayt `Random.secure()`. Ilova fonga o'tsa qulflanadi. **5 marta** xato PIN → chiqarib yuboradi (navbat saqlanadi).
- Boshqa foydalanuvchi kirsa avvalgisining ma'lumoti ko'rinmasligi kerak.
- "Parolni tiklash" (kamida 8 belgi) va "Hamma qurilmadan chiqarish" serverga ulangan; tikuvchida bu tugmalar yo'q.
- Demo "Tez kirish" faqat `kDebugMode` yoki `--dart-define=DEMO=true` yig'mada. Demo ma'lumot xotirada, ilova yopilsa o'chadi ("Namoyish rejimi — ma'lumot saqlanmaydi").
- Imzo kaliti: `android/app/miniboss-release.jks` + `android/key.properties` (gitda yo'q). Yo'qolsa ilovani yangilab bo'lmaydi — **xavfsiz joyga zaxiralang**. `key.properties` bo'lmagan kompyuterda release debug kalit bilan imzolanadi.

---

## 13. Dizayn va til

- Dizayn manbasi: `docs/mini_boss_dizayn.pdf` (24 ekran; telefon, planshet, Windows), 2026-11-30.
- Uslub: **qora + oltin folga** (fon #0E0E10, karta #1C1C1F, oltin #D9B66F, och oltin #F1D9A0, qizil #E0695C; oltin gradient tugmalar #F3DCA2 → #D2AE66 → #A98543).
- Kodda 3 tema bor: `light` (sukut), `dark`, `blackGold` (profildan tanlanadi).
- Shrift bitta joydan kattalashtiriladi (`AppTextScale`): telefon ×1.15, planshet ×1.3. Planshetda kontent o'rtada, max 860 px.
- Mahsulot nomi hamma joyda bir xil: `productLabel()` → "Model 1 · Kofta · Qora · razmer 16".
- Uzun sarlavha kichrayadi, kesilmaydi.
- **Til:** UI matni o'zbek **kirill**da (asosiy, `app_uz_Cyrl.arb`); lotin avtomatik (`dart run tool/gen_latin_arb.dart` → `flutter gen-l10n`). Kodga qattiq matn yozish taqiqlangan (istisno: "mini BOSS"). Serverdan kelgan matn `context.tr()` orqali.
- Ikonka: `assets/logo.png` (1.0.4 dan).

---

## 14. Versiyalar, yig'ish, tarqatish

### 14.1. Identifikatorlar
- `applicationId = uz.miniboss.app` (sozlangan). `namespace` hali `com.example.miniboss` (Kotlin paket nomi; ishga ta'sir qilmaydi, lekin tozalash mumkin).
- `minSdk = flutter.minSdkVersion` (flutter_secure_storage uchun kamida 23 kerak — tekshirilsin).

### 14.2. Release fayllari (`release/`)
| Fayl | Sana |
|---|---|
| `miniboss-1.0.0.apk`, `-1.0.0-DEMO.apk` | 2026-12-04 |
| `miniboss-1.0.1 … 1.0.4.apk` | 2026-12-04…05 |
| `miniboss-1.0.5 … 1.0.8.apk` | 2026-12-06…07 |
| `miniboss-1.0.9.apk` | 2026-12-08 |
| `miniboss-web-1.0.5.zip`, `-1.0.7.zip`, `-1.0.9.zip` | 2026-12-06…08 |

Kod 2026-12-09/10 da yana o'zgargan (brak, tannarx, l10n) — **bu o'zgarishlar hali APK'ga yig'ilmagan** bo'lishi mumkin (1.0.9 APK 8-dekabrniki).

### 14.3. Buyruqlar
```
flutter pub get
flutter run
flutter build apk --release                          # ish uchun (demo yo'q)
flutter build apk --release --dart-define=DEMO=true  # namoyish uchun
flutter build web --base-href /app/                  # PowerShell'da (Git Bash yo'lni buzadi)
dart run tool/gen_latin_arb.dart; flutter gen-l10n   # tarjima
dart run build_runner build --delete-conflicting-outputs   # drift
```

### 14.4. Web
- Manzil: `https://189-74-101-44.sslip.io/app/` (nginx `location /app/`, `try_files … /app/index.html`; `index.html`, `flutter_bootstrap.js`, `version.json`, `manifest.json` keshsiz; `sqlite3.wasm` → `application/wasm`). Batafsil: `SAYT_JOYLASH.md`.
- Serverdagi web hozir **1.0.2** (kod 1.0.9+). Yangilash kerak.
- Safari 7 kun kirilmasa saqlangan ma'lumotni o'chiradi (iPhone uchun xatar).
- Sertifikat brauzer ishonadigan bo'lishi kerak; domen + Let's Encrypt tavsiya etilgan.

### 14.5. Windows
Visual Studio "Desktop development with C++" va Windows "Developer Mode" kerak (plagin symlinklari uchun).

---

## 15. Testlar

- Oxirgi natija (2026-12-09): `flutter analyze` toza, **278/278** test o'tadi (7-dekabrda 277 tadan 41 tasi yiqilgan edi, tuzatildi).
- Fayllar: `logic_test`, `stock_chain_test`, `piece_rate_distribution_test`, `salary_periods_test`, `cut_details_test`, `expense_test`, `offline_cache_test`, `pending_work_test`, `audit_test`, `route_walk_test`, `u1_auth_test` … `u6_staff_home_test` (rollar bo'yicha ssenariylar), `widget_test`, `zz_shots_test` (har ekran 4 o'lchamda: telefon, kichik telefon, planshet tik/yotiq; matn sig'masa yiqiladi).
- `test/failures/` da eski golden farqlari turibdi (2026-12-08) — keraksiz bo'lsa tozalash mumkin.
- `CLAUDE.md` qoidasi: `flutter test` faqat so'ralganda; har o'zgarishda APK yig'ilmaydi (telefon ulangan, foydalanuvchi o'zi hot-restart qiladi).

---

## 16. Holat: nima tayyor, nima yo'q

### 16.1. Tayyor (kodda bor, serverga ulangan)
Kirish/PIN, profil, ish yozish (+ tez qo'shish, qism tanlash, bichuv qo'shimchalari, marker rasmi), bugungi yozuvlar (tahrir, o'chirish, holat, brak), zanjir qoldig'i va bloklar, xodimlar (bloklash, filial, parollar, ruxsatlar), oylik (15 kunlik, bonus/jarima, to'lov, yopish, Excel), sotuv (komplekt, xaridor majburiy, sahifalash), mijozlar, tayyor qoldiq, zakazlar, mato ombori (kirim narx+valyuta, bichuvga, brak, qaytdi, tuzatish), bozorlik xarajatlari, ishbay narxlar, modellar (kod, qo'shimcha xizmat, nastel, rasm), tannarx va foyda (serverdan), USD kursi, braklar bo'limi, audit, tahlil, filiallar, internetsiz navbat, WebSocket yangilanish, Excel (telefon va web), kirill/lotin, 3 tema, katta shrift, planshet/Windows/web, ikonka, doimiy imzo kaliti.

### 16.2. Yo'q yoki chala (ilova tomoni)
- **Haqiqiy serverda to'liq sinalmagan.** Ayrim qismlar serverda tekshirilgan (1.3-band, 9-dekabr), lekin telefon orqali to'liq 5 qadamli sinov (mato kirimi → bichuv → qabul (brak) → qadoqlash → komplekt sotuvi) va SQL bilan solishtirish qilinmagan.
- **Avans to'lovi** (`tolov_turi: avans`) — UI yo'q; boshqaruvchi avans yozishi uchun server ruxsati ham yo'q.
- **O'tgan sanaga ish yozish** (`sana` maydoni) — UI yo'q (faqat internetsiz yozuv o'z sanasi bilan ketadi).
- **Mijoz qarzlari** (`/qarzlar`) — UI yo'q.
- **O'z parolini o'zgartirish** (`PUT /auth/men/parol`) — 5-dekabr auditida yo'q edi; 1.0.4 da bos uchun "Пароллар" (o'ziga — eski parol bilan) qo'shilgan. Boshqa rollar uchun telefonda tekshirilsin.
- **O'z telefon raqamini o'zgartirish** — server 422 beradi.
- **Yangi bo'lim (va yangi filial uchun bo'limlar) ochish oynasi** (`POST /bolimlar`) — ilovada ekran yo'q; hozir backend tomonda ochiladi.
- **Belgilangan oylikli xodimni davrga qo'shish** (`/oylik/davrlar/{id}/xodimlar`) — UI yo'q.
- Ikonka va nom: coordinator eslatmasida `com.example.miniboss` deyilgan, aslida `applicationId` allaqachon `uz.miniboss.app` va ikonka `logo.png` dan. Faqat `namespace` qolgan.
- Internetsiz navbatga tushgan **mato chiqimi** qoldiqdan darhol ayrilishi tuzatilgan; lekin navbatdagi ish yozuvi ekranda darhol ko'rinishi (A5) — tekshirilsin.
- "Kostyu / m" kabi bo'linib ketgan matn — qaysi ekranda ekanini telefonda aniqlash kerak.
- `ReportsScreen` marshrutlanmagan (faqat testlarda) — keyin tozalash.
- Zanjir (`allEntriesProvider`) har safar butun tarixni yuklaydi — bir yildan keyin sekinlashadi; sana bo'yicha sahifalash kerak.
- Bo'lim bosqichi **nomidan** aniqlanadi — nom o'zgarsa zanjir uziladi (server `bosqich` maydoniga o'tish kerak).

### 16.3. Server va ma'lumotlar holati (2026-12-09)
- Sinov yozuvlari tozalangan (0 ish yozuvi, 0 sotuv). Zaxira `/var/backups/tizimon/release-20261209-103959/`, `/root/tizimon-backups/*-pre-cost.*`.
- 1-filialda boshqaruvchi **yo'q**; 2-filialda 2, 3-filialda 1. Tikuvchilar: 13 / 8 / 1.
- Sotuvchi va omborchiga filial biriktirilmagan.
- Hamma hisobda **bir xil sinov paroli** — topshirishdan oldin almashtirish shart.
- Alembic head `a4d7e2b9c130`; oxirgi migratsiyalar `e7a1c3b5d802` (valyuta/kurs), `a4d7e2b9c130` (brak tuzatish).

---

## 17. Xatarlar

| # | Xatar | Ta'siri | Yumshatish |
|---|---|---|---|
| 1 | Haqiqiy telefon + server oqimi to'liq sinalmagan | mijoz oldida xato | 5 qadamli sinov va rollar bo'yicha ro'yxat (18-bo'lim) |
| 2 | Zanjir tekshiruvi faqat telefonda | ikki kishi bir vaqtda yoki internetsiz yozsa ortiqcha yozuv o'tadi, oylik va qoldiq buziladi | server 409 + `FOR UPDATE` |
| 3 | Bichuv va mato chiqimi ikki alohida so'rov | biri o'tib, biri o'tmasa mato balansi buziladi | bitta tranzaksiya (server) + ilovada `mato_harakati_id` |
| 4 | Bo'lim bosqichi nomdan aniqlanadi | nom o'zgarsa zanjir uziladi | `bolimlar.bosqich` ga o'tish |
| 5 | Imzo kaliti faqat bitta kompyuterda | yo'qolsa yangilanish o'rnatilmaydi | `.jks` va `key.properties` ni zaxiralash |
| 6 | Bir xil parol hamma hisobda | xavfsizlik | topshirishdan oldin almashtirish |
| 7 | Git: uzoq vaqt commit qilinmagan, bir nechta AI sessiya parallel ishlagan | ishlar ustma-ust yozilgan | commit qilish, bir vaqtda bitta sessiya |
| 8 | `openapi.json` eskirgan (75/132 yo'l), filial maydonlari taxminiy | noto'g'ri maydon nomi | serverdan yangi `app.openapi()` |
| 9 | Butun tarixni yuklash | vaqt o'tib sekinlashish | sahifalash |
| 10 | Web 1.0.2, Safari 7 kun qoidasi, o'z-o'zidan imzolangan sertifikat | web foydalanuvchida eski ilova yoki ma'lumot yo'qolishi | web'ni yangilash, domen + Let's Encrypt |
| 11 | Komplekt ish haqi qoidasi aniq emas | oylik mijoz kutganidan farq qiladi | bos bilan kelishish |
| 12 | Komplekt narxini tahrirlash 404 | sotuvchi narxni o'zgartira olmaydi | `PUT /sotuvlar/komplekt/{uuid}` |
| 13 | Ko'p hujjat bir-biriga zid (README, AI_TOPSHIRIQ, TOPSHIRISH, KEYINGI_QADAMLAR, CLAUDE_PROGRESS) | yangi dasturchi adashadi | shu fayl + `BACKEND_TOLIQ.md` asosiy deb olinsin |

---

## 18. Keyingi qadamlar (tavsiya etilgan tartib)

### 18.1. Server (2 soatda eng katta foyda)
1. `PUT /sotuvlar/komplekt/{uuid}`.
2. `OMBORDAN_KOP_SOTISH = False` ekanini tekshirish.
3. Omborchiga mato tarixi ruxsati.
4. Sotuvchidan model/rang/tur ruxsatini olish.
5. 1-filialga boshqaruvchi, sotuvchi/omborchiga filial, "Кичик омбор" → `kichik_ombor`.
6. Hamma parollarni almashtirish.

Keyin: zanjir tekshiruvi serverda, bichuv+mato tranzaksiyasi, `qaytdi`, boshqaruvchi avansi, model nomi filial ichida unique, `/modellar/{id}/narxlar`, yangi `openapi.json`.

### 18.2. Ilova
1. Yangi APK (`flutter build apk --release`) — 9–10-dekabr o'zgarishlari bilan, versiyani 1.0.10 ga oshirib.
2. Haqiqiy telefonda tekshiruv ro'yxati:
   - Bos: bosh sahifa, zanjir, hisobotlar, oylik, Excel.
   - Admin: hamma bo'lim, filial filtri, xodim qo'shish.
   - Boshqaruvchi: o'z filiali, ish yozadi → bosda 1–3 soniyada ko'rinadi.
   - Zanjir: Bichuv 100 → Tikuv 30 → yana 120 → blok.
   - Upakovka → tayyor ombor oshadi → sotuv → qoldiq kamayadi; ko'p sotib bo'lmaydi.
   - Internetni o'chirib yozish → navbat → o'zi yuboriladi.
   - Yopib ochish → PIN; 5 xato → chiqish.
   - Narx faqat bos/adminda.
   - Brak → Braklar → To'g'irlandi → oylik o'zgarmaydi.
3. Mijoz hal qilsin, keyin qilinadi: avans, o'tgan sanaga yozish, mijoz qarzlari, o'z parolini o'zgartirish (barcha rollar), yangi bo'lim oynasi, belgilangan oylikli xodimni davrga qo'shish.
4. Bo'lim bosqichini `bosqich` maydonidan o'qish (server `kichik_ombor` qo'ygach).
5. Web'ni serverda yangilash (1.0.2 → oxirgi).
6. `namespace` ni `uz.miniboss.app` ga moslash (ixtiyoriy).
7. Git commit, kalit zaxirasi.
8. Soddalashtirish rejasi (`SODDALASHTIRISH_REJASI.md`): har rolda 1 asosiy amal + 2 ko'rsatkich, qolgani "Boshqa/Boshqaruv" ichida; avval rol matritsasini backend bilan tasdiqlash. Muhim funksiya o'chirilmaydi.

### 18.3. Keyingi bosqich (mijoz bilan kelishib)
- "Qabul qildim" (bo'limdan bo'limga) — server endpointi tayyor bo'lgach 1–2 kun.
- Mato sarfi (m/sm/kg model bo'yicha), analitikani kengaytirish — 1–2 hafta.

---

## 19. Qarorlar tarixi (xronologiya)

| Sana | Voqea |
|---|---|
| 2026-11-30 | Dizayn PDF (24 ekran, qora+oltin) |
| 2026-12-02 | Reja hujjati: https://claude.ai/artifact/HMA4MnE9dUQhDCnjYGWia6. Qaror: Мато келди'da "1 кг нархи"ni doim boshqaruvchi kiritadi; demo server va test login yo'q; server manzili ilovada kiritiladi. Foydalanuvchi Flutter qurishni to'xtatdi |
| 2026-12-04 | Lovable (React) varianti sinaldi, 4 qismli prompt. 1.0.0–1.0.1 APK |
| 2026-12-05 | Flutter ilova boshqa AI tomonidan qurildi. `KEYINGI_QADAMLAR.md`. ~85% tayyor; 177 test. Filial qaroriga kelindi; ishchi ilovaga kirmaydi; xodim o'chirilmaydi, bloklanadi. Tanqidiy audit A1–A7 |
| 2026-12-06 | Mijozga ko'rsatish rejasi. Domen `189-74-101-44.sslip.io`. Zanjir qoldig'i, omborchi roli, imzo kaliti, ikonka, web (1.0.5), offline `sana`, rad etilgan navbat banneri. 199 test |
| 2026-12-07 | Backend ruxsatlari jadvali; 1.0.7–1.0.8; 41 test yiqilgan |
| 2026-12-08 | `KAMCHILIKLAR.md`: ortiqcha yozish bloki, komplekt (eng kam qism), mato balansi, "Қайтди". Mijoz talabi: boshqaruvchi avans/oylik yozsin. 1.0.9 APK |
| 2026-12-09 | Tannarx/foyda serverga; valyuta va kurs; brak bo'limi; komplekt sotuvi; `OMBORDAN_KOP_SOTISH = False`; sinov ma'lumotlari tozalandi; `BACKEND_TOLIQ.md`; 278/278 test |
| 2026-12-10 | Tarjima fayllari yangilangan (oxirgi o'zgarish) |

---

## 20. Lovable (React) varianti

- Fayl: `/mnt/project-files/lovable/miniboss_lovable_prompt.md` (+ `tikuv_lovable_prompts.md`).
- 4 prompt: (1) asos + Kirish + bosh sahifalar; (2) Boshqaruvchi ekranlari; (3) Sotuvchi; (4) Boshliq + offline.
- Faqat frontend, Supabase rad etiladi; ma'lumot o'sha FastAPI'dan.
- Talab: backend https tunnel (cloudflared/ngrok) va CORS (`*.lovable.app`, `*.lovableproject.com`).
- Dizayn va API qoidalari Flutter bilan bir xil (qora+oltin, kirill, pul matn, token yangilash navbati).
- Holat: sinab ko'rilgan, lekin asosiy yo'l Flutter bo'lib qoldi. Play Market / Windows uchun Flutter kerak.

---

## 21. Loyiha fayllari xaritasi (papka ildizida)

| Fayl | Nima | Holat |
|---|---|---|
| `MINIBOSS_TOLIQ.md` | shu hujjat | yangi |
| `BACKEND_TOLIQ.md` | backend uchun yagona amaldagi hujjat (2026-12-09) | **amalda** |
| `KAMCHILIKLAR.md` | kod auditi kamchiliklari (2026-12-08/09) | amalda |
| `KEYINGI_QADAMLAR.md` | 5-dekabr holati, qarorlar, audit A1–A7 | qisman eskirgan |
| `TOPSHIRISH.md` | topshirish ro'yxati (6-dekabr) | qisman eskirgan |
| `CLAUDE_PROGRESS.md` | 6-dekabr AI ish jurnali | tarix |
| `SODDALASHTIRISH_REJASI.md` | UI soddalashtirish rejasi | reja, bajarilmagan |
| `SAYT_JOYLASH.md` | web'ni serverga joylash | amalda |
| `BAZA_TOZALASH.md` | sinov ma'lumotini tozalash | bajarilgan (9-dekabr) |
| `AI_TOPSHIRIQ.md` | birinchi AI topshirig'i (bosqichlar A, B … O) | tarix |
| `BACKEND_TALABLAR.md`, `BACKEND_TALABLARI.md`, `BACKEND_TOPSHIRIQ.md`, `BACKEND_RUXSAT.md` | eski backend talablari | **eskirgan** |
| `README.md` | ishga tushirish, release, tarjima | amalda |
| `CLAUDE.md` | AI uchun test qoidasi | amalda |
| `docs/mini_boss_dizayn.pdf`, `docs/openapi.json` | dizayn; API (eskirgan) | |

---

## 22. Ishlash qoidalari (AI va dasturchi uchun)

1. Avval shu faylni, keyin `BACKEND_TOLIQ.md` va `KAMCHILIKLAR.md` ni o'qing.
2. Bir vaqtda **faqat bitta** AI sessiya ishlasin.
3. `flutter analyze` toza bo'lsin; `flutter test` faqat so'ralganda yoki modul tugaganda (`CLAUDE.md`). APK faqat so'ralganda.
4. Generatsiya fayllariga qo'l tegizilmaydi: `database.g.dart`, `app_localizations*.dart`, `app_uz.arb`.
5. Pul faqat `Decimal`; sana va vaqt qoidalari (8.8).
6. Matn faqat `app_uz_Cyrl.arb` da; serverdan kelgan matn `context.tr()` orqali.
7. Maydon nomlari faqat serverdan (`openapi.json`), o'ylab topilmaydi.
8. Riverpod 3.x (StateProvider/StateNotifier yo'q), go_router 18, `withValues(alpha:)`.
9. Drift sxemasi o'zgarsa — `build_runner` va `schemaVersion` oshiriladi; `Outbox` hech qachon o'chirilmaydi.
10. Qoldiq manfiy bo'lmasin, ortiqcha chiqim/sotuv bloklansin, zanjir, ombor, sotuv va oylik raqamlari bir-biriga zid bo'lmasin (tsex-logic).
11. Rol ruxsatlari yangi funksiya qo'shilganda ham buzilmasin; server ruxsatini UI uchun kengaytirmang.
12. Production serverga test yozuv kiritishdan oldin egasidan alohida rozilik oling; o'chirishdan oldin zaxira.
13. Yangi paket qo'shishdan oldin foydalanuvchidan so'rang.
