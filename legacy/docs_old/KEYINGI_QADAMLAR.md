# mini BOSS — keyingi qadamlar (2026-12-05)

Bu fayl ishni boshqa AI yoki akkauntda davom ettirish uchun. Avval shu faylni o'qing, keyin `docs/openapi.json` ni (server shartnomasi — maydon nomlari faqat shu yerdan olinadi).

## Qoidalar (qisqa)
- Har qadamdan keyin `flutter analyze` (toza bo'lishi shart) va `flutter test` ni ishga tushiring.
- Foydalanuvchiga ko'rinadigan matn faqat `lib/l10n/app_uz_Cyrl.arb` da yoziladi. Keyin `dart run tool/gen_latin_arb.dart` va `flutter gen-l10n`.
- Server bilan ishlaydigan repozitoriy namunasi: `lib/features/ish_yozish/data/work_repository.dart` (`ApiWorkRepository`). Tanlov `apiModeProvider` orqali bo'ladi: haqiqiy login bo'lsa API, demo kirishda Demo.
- Bir vaqtda faqat bitta AI sessiya ishlasin (ikkitasi bir-birining fayllarini buzadi).

## Qabul qilingan qarorlar
- **Filial:** serverda filial yo'q. Boshqaruvchiga bo'limlar biriktiriladi (`PUT /foydalanuvchilar/{id}/bolimlar`), u faqat shularni ko'radi. Ikki filial bo'lsa, serverda bo'limlar alohida ochiladi ("Tikuv-1", "Tikuv-2"). Ilovadagi filial belgisi faqat demo uchun.
- Ishchi (tikuvchi) ilovaga kirmaydi: telefon va parol shart emas. Xodimni o'chirib bo'lmaydi, faqat bloklanadi.
- "Berildi/topshirdi" degan alohida hisob va boshliq uchun pastki menyu qo'shilmaydi (mijoz minimal ilova so'ragan).

## Holat (2026-12-05 oxiri: `flutter analyze` toza, 177 test o'tadi, `flutter build apk --debug` muvaffaqiyatli)
| Qism | Server (API) | Fayl |
|---|---|---|
| Kirish | ✅ | `auth_controller.dart` |
| Profil | ✅ `PUT /auth/men` | `profile_screen.dart` |
| Ish yozish | ✅ | `ish_yozish/data/work_repository.dart` (`ApiWorkRepository`) |
| Xodimlar | ✅ (o'chirish = bloklash) | `xodimlar/data/staff_repository.dart` |
| Oylik | ✅ (joriy davr bos uchun avtomatik ochiladi) | `oylik/data/salary_repository.dart` |
| Sotuv, mijozlar, tayyor qoldiq | ✅ | `sotuv/data/sale_repository.dart` |
| Modellar, ranglar | ✅ (narxsiz, 7-bandga qarang) | `core/data/catalog_repository.dart` |
| Zakazlar (ro'yxat + yaratish) | ✅ | `buyurtma/data/order_repository.dart` |
| Mato ombori (+ yangi mato qo'shish) | ✅ | `ombor/data/fabric_repository.dart` |
| Excel | ✅ fayl yuklab ochiladi | `core/widgets/excel_button.dart` |
| Ishbay narxlar | ✅ bos: model formasi → "Ishbay narxlar" | `catalog/data/piece_rate_repository.dart` |
| Filial | ✅ (maydon nomlari taxminiy, 12-band) | `core/data/branch_repository.dart` |
| Internetsiz navbat (ish yozish, sotuv) | ✅ | `core/sync/offline_writer.dart` |

**Muhim:** API kodlari `docs/openapi.json` bo'yicha yozilgan, lekin haqiqiy serverda hali BIRORTASI sinalmagan (bos, admin va boshqaruvchilar paroli yo'q edi).

## Bajarilganlar
- [x] 1. O'lik parallel oqim o'chirildi (`features/ishlab_chiqarish`, `core/store`, `workshop_ui.dart`)
- [x] 2. Zakaz yaratish API (mijoz nomi bo'yicha topiladi yoki yangisi ochiladi)
- [x] 3. Mato ombori API va "Mato qo'shish" tugmasi
- [x] 4. Ish yozishda qism tanlash (`askWorkItem`, `model_work_card.dart`)
- [x] 5. Sotuvda xaridor majburiy, "Boshqa xaridor" varianti bor
- [x] 6. Admin va boshqaruvchi bosh sahifasida "Boshqa bo'limlar" qatori
- [x] 8. Profil serverga saqlanadi
- [x] 9. Excel haqiqatan yuklanadi (demo rejimda "server ulanmagan" deydi)
- [x] Server rejimida filial belgisi, filial filtri va xodim formasidagi filial yashirildi (serverda filial yo'q)
- [x] Server rejimida model formasidagi narx maydoni yashirildi (serverga yetib bormas edi)
- [x] **Katta shrift va planshet:** butun ilova shrifti bitta joydan kattalashtiriladi (`AppTextScale` in `core/widgets/ui.dart`: telefon ×1.15, planshet ×1.3). Ro'yxat qatorlari, ikonkalar va pastki menyu kattalashtirildi. Planshetda kontent o'rtada (max 860px). Bosh sahifadagi bo'lim kartochkalari balandligi chegaralangan.
- [x] Skrinshot testlari (`test/zz_shots_test.dart`) har ekranni 4 o'lchamda tekshiradi: telefon, kichik telefon, planshet tik va yotiq. Matn sig'masa test yiqiladi. Planshet skrinshotlari `test/shots/tablet/` da.
- [x] **Filial akkaunti:** boshqaruvchi bosh sahifasida "Xodimlar" bor, faqat o'z ishchilari ko'rinadi (faqat ko'rish uchun; `branchStaffProvider`). Raqamlar ham faqat o'z filiali bo'yicha.

## Qolgan ishlar
- [x] **7. Ishbay narxlar (bos).** Model formasida (faqat server rejimida) "Ishbay narxlar" tugmasi: bo'lim → qism → narx, bosib o'zgartiriladi (`POST /ishbay-narxlar`).
- [x] **10. Internetsiz navbat.** Ish yozish va sotuv tarmoq xatosida telefonda navbatga tushadi (`QueuedWrite` → "Navbatga qo'shildi" xabari), keyin `/sync/push` bilan o'zi yuboriladi. Profilda "Yuborilmaganlar" soni ko'rinadi (endi boshqaruvchi va sotuvchiga ham ochiq).
- [ ] **11. Haqiqiy serverda sinash.** Server: https://189-74-101-44.sslip.io (`GET /health` = 200, domen 2026-12-06 tekshirildi). API oqimini Android telefon yoki Windows ilovasida sinang. Tekshirish tartibi: (a) bos bilan kirish → bosh sahifa ochiladi; (b) boshqaruvchi bilan ish yozish → bos sahifasida son ko'rinadi; (c) Upakovkaga yozish → sotuvchida tayyor qoldiq oshadi; (d) sotuv → qoldiq kamayadi; (e) oylik ekrani; (f) Excel. Xato chiqsa, javobdagi maydon nomlarini `docs/openapi.json` bilan solishtiring.
- [x] **12. Filial (2026-12-05, backend spec'i Telegramdan bo'lak-bo'lak keldi).** Backendda: `GET/POST /filiallar`, `PUT/DELETE /filiallar/{fid}`; `/foydalanuvchilar?filial_id=` va `/bolimlar?filial_id=`. Filialga biriktirilgan xodim faqat o'z filialini ko'radi (server o'zi ajratadi), `filial_id` null bo'lsa hamma filialni. Ilovada qilingan: `branchesProvider` (`/filiallar`), `Department.branchId`, xodim va ishchida `filial_id` o'qiladi, xodim formasida filial tanlash ("Hamma filial" = null, bos uchun "Filial qo'shish"), bos sahifasida "Filiallar bo'yicha" (bo'lim filialiga qarab), admin/boshqaruvchida filial belgisi (serverdagi nomi bilan), admin "Bugun kiritilgan ish" filtrida filiallar. Bir nechta filial bo'lsa, bosga bo'lim nomi "Tikuv · Chilonzor" bo'lib chiqadi.
  - [ ] **Tekshirish kerak:** spec'ning `components/schemas` qismi kelmagan. Taxmin qilingan maydonlar: `FoydalanuvchiOut.filial_id`, `FoydalanuvchiCreate/Update.filial_id`, `BolimOut.filial_id`, `FilialOut {id, nomi, faol}`, `FilialCreate {nomi}`. To'liq `openapi.json` faylini `docs/` ga qo'yib, shu nomlarni solishtiring.
  - [ ] Yangi filial uchun bo'limlarni (Bichuv, Tikuv, Upakovka...) kim ochadi? Ilovada bo'lim qo'shish ekrani yo'q (`POST /bolimlar`); hozircha backend tomonda ochilishi kerak.
- [x] 13. Android APK yig'iladi (`build/app/outputs/flutter-apk/app-debug.apk`). Eslatma: `android/app/build.gradle.kts` da `minSdk = flutter.minSdkVersion`. `flutter_secure_storage` uchun kamida 23 kerak; `flutter build apk --debug` bilan tekshiring.
- [x] **Tez qo'shish:** ishchi sahifasida oxirgi 30 kundagi turli ishlari (model · qism · rang, ko'pi bilan 6 ta) tayyor qator bo'lib turadi — bosilsa faqat "Nechta?" so'raladi (`work_screen.dart`, `_recentJobs`). Model kartochkasi ixchamlashtirildi.
- [x] **Boshqaruvchi bosh sahifasida oylik:** o'z ishchilarining joriy 15 kunlik davrdagi soni va summasi (`_BranchSalary`). Server ruxsat bermasa (403) bo'lim yashirinadi — haqiqiy serverda tekshiring.
- [x] 14. "Parolni tiklash" (kamida 8 belgi) va "Hamma qurilmadan chiqarish" (tasdiq bilan) serverga ulandi; ishchida (tikuvchi) bu tugmalar chiqmaydi.

## Tanqidiy audit (2026-12-05) — topshirishdan oldin tuzatilishi shart
- [x] **A1. (tuzatildi: faqat `kDebugMode`)** Kirish sahifasida demo "Tez kirish" tugmalari doim ko'rinadi** (`login_screen.dart`, `kQuickLogins`). Demo ma'lumot xotirada turadi va ilova yopilsa o'chadi: foydalanuvchi bilmasdan demo'da ishlasa, hammasi yo'qoladi. Yechim: faqat `kDebugMode` da ko'rsatish.
- [x] **A2. (tuzatildi: `SyncController.syncAll` 13 ta provider'ni invalidate qiladi)** Bos ekrani o'zi yangilanmasdi. WebSocket `ozgarish` → `syncAll` faqat lokal drift bazaga yozadi; ekranlar API'dan o'qiydi va hech qaysi provider invalidate qilinmaydi (`core/sync/`). Yechim: `ozgarish` kelganda `writtenTodayProvider`, `allDepartmentDaysProvider`, `departmentDayProvider`, `stockProvider`, `salesProvider`, `periodsProvider`, `salaryReportProvider`, `ordersProvider`, `fabricsProvider` ni invalidate qilish.
- [ ] **A3. "Ish nomi" erkin matn → noto'g'ri `tur_id` → noto'g'ri oylik.** `work_screen.dart` `_add`: nom server turi bilan aynan mos kelmasa jimgina `c.types.first.id` olinadi; ishbay narx tur bo'yicha bo'lgani uchun oylik xato hisoblanadi. Yechim: qismni `mahsulot-turlari` ro'yxatidan tanlash (chip), yangi qism kerak bo'lsa `POST /mahsulot-turlari`.
- [x] **A4. (tuzatildi: `staffProvider` dan)** "Kim yozdi" ismlari demo ro'yxatdan edi (`today_entries_screen.dart`, `kQuickLogins`) — serverda bo'sh chiqadi. Yechim: `staffProvider` dan olish.
- [ ] A5. Internetsiz navbatga tushgan yozuv ekranda ko'rinmaydi (faqat xabar) — qayta yozib, ikki marta kiritib qo'yish xavfi.
- [ ] A6. Ilova ikonkasi — standart Flutter logosi; `applicationId = com.example.miniboss`; release debug kalit bilan imzolanadi (yangilanishlar uchun doimiy keystore kerak).
- [ ] A7. Serverda bor, ilovada yo'q (kerakligini mijoz hal qilsin): avans to'lovi (`tolov_turi: avans`), o'tgan sanaga ish yozish (`sana`), mijoz qarzlari (`/qarzlar`), o'z parolini o'zgartirish (`PUT /auth/men/parol`), yangi filial uchun bo'lim ochish (`POST /bolimlar`), belgilangan oylikli xodimni davrga qo'shish (`/oylik/davrlar/{id}/xodimlar`).

## Dizayn va UX (2026-12-05, 2-bosqich) — bajarildi
- Rang ixtiyoriy (tanlangan rangni qayta bosish — bekor), son ostida `+10 / +14 / +15` (songa QO'SHADI). Eslatma: eski widget testi bu tugmalarni taqiqlagan edi; yangi topshiriq so'ragani uchun qo'shildi va test yangilandi.
- Sarlavha uzun bo'lsa kichrayadi (kesilmaydi); tanlov tugmalari ixchamroq; ombor yorliqlari to'liq.
- Mahsulot nomi hamma joyda bir xil: `productLabel()` (`core/widgets/ui.dart`) — "Model 1 · Kofta · Qora · razmer 16".
- Oylik: narxsiz ishbay qatorda "To'langan" emas, "Narx qo'yilmagan".
- Zakaz: qolgan son qizil faqat kechikkanda; sarlavha "Model 1".
- Sotuvlar sarlavhasi: sotuvchida "Mening sotuvlarim", bosda "Sotuvlar".

## 3-bosqich (2026-12-05 kechqurun) — bajarildi
- **Bloklovchi tuzatildi:** bosh sahifadagi 3 katta tugma va `/bichuv`, `/tikuv`, `/upakovka` demo ID'lariga (1, 3, 6) qattiq bog'langan edi — serverda (ayniqsa 2-filialda) tugmalar ko'rinmasdi. Endi `mainStages()` (`work_models.dart`) bo'limni ma'nosi bo'yicha topadi: bichuv — nomi/tartibda birinchi, upakovka — `yakuniy_bosqich`, tikuv — nomi. `StageWorkScreen` marshrutlarda. Testi: `logic_test.dart`.
- Release APK ikki xil: ish uchun (demo yo'q) va DEMO (`--dart-define=DEMO=true`), `release/` papkasida. Demo yozuvi: "Namoyish rejimi — ma'lumot saqlanmaydi".
- Katalogga tayyorlandi (UI hali ulanmagan): `CatalogRepository.addType(name)` (`POST /mahsulot-turlari`) va `setModelPhoto(modelId, path)` (`PUT /modellar/{mid}/rasm`, maydon `fayl`), `CatalogItem.photo` (`rasm_kichik_url`).

## Keyingi navbat (aniq reja)
1. **Ish yozish dialogi** (`model_work_card.dart`, `_ColorQtySheet`): "Ish nomi" erkin matni o'rniga qismlar (`catalog.types`) chiplari + "+ Yangi qism" (`addType`); natijada `typeId` aniq (A3). Tahrirda tur o'zgarsa API'da qayta yaratish (rang kabi). Eski yozuvlar uchun `note` qism nomi sifatida ko'rsatilaveradi.
2. **Bichuv qavat hisobi** (faqat `StageKind.cutting`): "1 qavatda X" × "Y qavat" = taxmin; haqiqiy son va farq. Server maydoni yo'q → `izoh`ga "20×25=500" yoziladi, ko'rsatishda hisoblanadi. Backend taklifi: `IshYozuviCreate` ga `qavatdagi_dona`, `qavat_soni` (int, ixtiyoriy).
3. **Marker rasmi**: bichuv dialogida model rasmi (kamera/galereya, `image_picker`, `maxWidth: 1600`, `imageQuality: 80`) → `setModelPhoto`; ko'rish — `GET /rasmlar/...` (dio orqali, token bilan) → `Image.memory`.
4. Offline navbatdagi yozuvni ekranda darhol ko'rsatish (A5).
5. Ilova ikonkasi, doimiy keystore, `applicationId`.

## Backend'ga taklif (ilova hozir ularsiz ham ishlaydi)
1. **Bichuv qavatlari alohida maydon bo'lsin.** Hozir `izoh`ga yoziladi: `"20×25=500"` (1 qavatda 20 dona × 25 qavat = taxminan 500), haqiqiy son — `soni`. Ilovada o'qish/yozish `LayerCalc` (`work_models.dart`) orqali, maydon qo'shilsa faqat shu joy o'zgaradi.
   - `IshYozuviCreate` va `IshYozuviOut` ga: `qavatdagi_dona` (int, ixtiyoriy, > 0), `qavat_soni` (int, ixtiyoriy, > 0).
   - Misol: `POST /ish-yozuvlari` `{"uuid": "…", "ishchi_id": 12, "bolim_id": 1, "model_id": 3, "tur_id": 1, "soni": 492, "qavatdagi_dona": 20, "qavat_soni": 25}`
2. **`IshYozuviUpdate` ga `tur_id` va `rang_id`.** Hozir faqat `soni`, `izoh`, `ishchi_id` o'zgaradi, shuning uchun qism yoki rang tahrirlansa ilova yangi yozuv qo'shib, eskisini o'chiradi (audit tarixida "o'chirdi + qo'shdi" bo'lib ko'rinadi, `yaratilgan` vaqti yangilanadi).
