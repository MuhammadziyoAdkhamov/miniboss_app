# CLAUDE_PROGRESS.md — mustaqil ish jurnali

Sessiya uzilsa: shu faylni va `git log` ni o'qib, "Holat" dagi birinchi bajarilmagan bandidan davom eting.
Qoidalar: har bo'lakdan keyin `dart format` + `flutter analyze`; `flutter test` faqat modul tugaganda va oxirida (CLAUDE.md). Haqiqiy serverga yozilmaydi.

## Audit (2026-12-06) — eng muhim 5 ta yaxshilash

| # | Muammo (dalil) | Ta'siri | Ustuvorlik |
|---|---|---|---|
| 1 | Offline yozilgan ish va sotuv serverga `sana`siz ketadi: `work_repository.dart:693-704`, `sale_repository.dart:251-262`. Server `sana` ni qabul qiladi (`IshYozuviCreate`, `SotuvCreate`). | 15-da yozilib 16-da sinxronlangan ish keyingi oylik davriga o'tadi; kun oxiri yozuvlari boshqa kunga tushadi | Yuqori |
| 2 | Ish/sotuv o'zgargach oylik, zakaz, "bugun yozganlarim" yangilanmaydi: `refreshWorkLists` (`work_repository.dart:823-831`), `SaleRepository._refresh`, `setPieceRate`. | Tikuvchi o'z oyligini eskirgan ko'radi, zakazdagi tayyor/sotilgan soni yangilanmaydi | Yuqori |
| 3 | Rad etilgan navbat elementlari jimgina yo'qoladi: `sync_service.dart:60-71`, badge faqat `kutmoqda` ni sanaydi (`sync_controller.dart:67`). | Ishchining yozuvi yo'qolib qoladi, hech kim bilmaydi | Yuqori |
| 4 | Chiqishda (logout/foydalanuvchi almashishi) yuborilmagan navbat o'chadi: `auth_controller.dart:123,148-152`. | Internetsiz yozilgan ishlar butunlay yo'qoladi | O'rta |
| 5 | Bichuv/mato oqimi: mato chiqimi zakaz va izohsiz yoziladi, qoldiq tuzatish (`/ombor/tuzatish`) UI da yo'q, kam qoldiq ogohlantirishi yo'q (`fabric_repository.dart:110-123`). Server `buyurtma_id` va `izoh` ni qabul qiladi. | Mato sarfi zakazga bog'lanmaydi, qoldiq nolga tushib ketishi mumkin | O'rta |

Topilgan, lekin backend kerak (ilovadan bajarib bo'lmaydi):
- Bichuv yozuvida qavat soni, bir qavatdagi dona, kg, metr, buklangan eni, marker rasmi: `IshYozuviCreate` da bunday maydon yo'q. Kerak: `qavat`, `qavatdagi_soni`, `kg`, `metr`, `eni`, `marker_rasm` va rasm yuklash. Ilovada qavat hisobi avval foydalanuvchi talabi bilan olib tashlangan ("omborga tegishli").
- Zakaz bo'yicha bosqichlar sonini serverda hisoblash (`/ish-yozuvlari` ga `buyurtma_id` filtri).
- `omborchi` roli (ilova uni tikuvchi deb oladi), `/xarajatlar`.
- Mato harakatlariga model/bichuv yozuvi bilan bog'lanish (ikki marta kamaytirmaslik uchun).
- Yopilgan oylik davrda narxlar muzlatilishi (spetsifikatsiyada aytilmagan).

Past ustuvorlik (keyin): `ReportsScreen` marshrutlanmagan (o'lik ekran); bo'lim ID lari 2/4/5 qotirilgan (`app_router.dart`); `parseUtc` telefon vaqt zonasida; drift `schemaVersion=1`, migratsiya yo'q; offline tahrir/o'chirish navbatda emas; navbatdagi sotuv ro'yxatda va qoldiqda ko'rinmaydi.

## Holat
- [x] 1. `sana` yuborish (ish va sotuv)
- [x] 2. Yangilanmaydigan providerlar (oylik, zakaz, writtenOn)
- [x] 3. Rad etilgan navbat: bosh sahifada qizil banner
- [x] 4. Chiqishda yuborilmagan yozuvlar haqida tasdiq
- [x] 5. Mato chiqimi: zakaz+izoh, qoldiqni tuzatish (/ombor/tuzatish), "qoladi" ko‘rsatkichi

## Qarorlar
- `flutter test` faqat modul tugaganda va oxirida.
- Qavat/kg/metr/rasm: backend maydonlarisiz `izoh` ga yashirmaymiz (buziluvchan). Backend talabi yuqorida.
- Mato sarfi tikuvchi ishbay hisobiga aralashtirilmaydi.

## Commitlar
- 1-5 bandlar alohida commitlar (git log). Yakun: flutter analyze toza, flutter test 198/198 o‘tdi (suratlar yangilandi).
- Keyingi qadam: backend talablari (yuqorida), keyin past ustuvorlik ro‘yxati.

## Past ustuvorlik bosqichi (2026-12-06, ikkinchi tur)
- [x] Offline tahrir (soni/izoh) va o'chirish navbatga tushadi (`work_repository.dart`: updateEntry, deleteEntry). Qism/rang o'zgarsa baribir onlayn (POST+DELETE, server cheklovi).
- [x] Navbatdagi sotuvlar qoldiqdan ayriladi (`sale_repository.dart` stock) va navbat o'zgarganda qoldiq yangilanadi (`sync_controller.dart`).
- [x] Qotirilgan bo'lim ID (2/4/5) marshrutlari olib tashlandi (hech joydan chaqirilmasdi).
- [x] Drift `MigrationStrategy` qo'shildi (Outbox hech qachon o'chirilmaydi qoidasi bilan).
- [ ] `ReportsScreen` testlarda ishlatiladi (marshrutlanmagan): olib tashlash uchun testlar va suratlar o'zgaradi, keyinga.
- [ ] `parseUtc` telefon vaqt zonasida (Toshkent vaqtiga o'tkazish) — keyinga.
- Backend talablari: `BACKEND_TALABLARI.md`.
- flutter analyze toza, flutter test 198/198.

## Uchinchi tur (2026-12-06)
- [x] `omborchi` roli: enum, bosh sahifa (mato qatori), Ombor sahifasi, tab; demo foydalanuvchi + test.
- [x] `parseUtc` Toshkent devor soatiga o'tkazadi.
- [x] Imzo kaliti/`applicationId` (boshqa sessiya sozlagan, tekshirilib commit qilindi). APK so'ralmagani uchun yig'ilmagan.
- [x] TOPSHIRISH.md yangilandi (I1, I3, I5, S5).
- flutter analyze toza, flutter test 199/199.
- Tekshirilmagan: real telefon/server (parol bizda yo'q), imzolangan APK, omborchining server huquqlari.

## To'rtinchi tur (2026-12-06): butun sex jarayoni, rollar bo'yicha
Backend javobi (BACKEND_JAVOB.md, foydalanuvchi yuborgan) asosida. Serverga SSH/o'zgartirish qilinmadi (production, egasi Tizimon).
`docs/openapi.json` (5-dek) yangi endpointlarni o'z ichiga olmaydi: javob maydonlari ehtiyotkor o'qiladi, yangilangan spetsifikatsiya kerak.

| Rol | Sexdagi ishi | Ilovada | Holat |
|---|---|---|---|
| Bos | hamma narsani ko'radi, narx, oylik, bekor qilish | zanjir, filial, oylik, moliya, zakaz, bozorlik (bekor qilish) | bor |
| Admin | filial bo'limlari, ishchilar | zanjir, bo'limlar, xodim | bor |
| Boshqaruvchi | bichuv/tikuv/chistka/dazmol/upakovka yozuvi | ish yozish, zakaz tanlash, ortiqcha ogohlantirish | bor; bichuv qavat/kg/metr/marker — keyingi qadam |
| Omborchi | bozordan xarid (narx bilan), mato kirim/chiqim | **Bozorlik** sahifasi (yangi), mato kirimida narx, bichuvga berish, brak, tuzatish | bor |
| Sotuvchi | tayyor moldan sotuv | sotuv, mijoz, zakazga bog'lash | bor |
| Tikuvchi | o'z ishi va oyligi | mening ishim, oylik | bor |

- [x] Bozorlik (`lib/features/xarajat/`): GET/POST /xarajatlar, bos uchun POST /xarajatlar/{id}/bekor; offline navbat (uuid); omborchi 3-tab, bosh sahifada "bugun sarf" + katta "Харажат ёзиш"; bosda ham qator.
- [x] Mato kirimida narxni omborchi ham yozadi (oldin faqat bos).
- [x] Bichuv "Qo'shimcha" (yangi yozuvda, yig'iq): qavat_soni, qavatdagi_dona, mato_kg, mato_metr, mato_eni; taxmin va farq (manfiy — qizil). Faqat > 0 maydonlar yuboriladi.
- [x] Marker rasmi: yangi bichuv yozuvi saqlangach yuklanadi (POST javobidagi id), tahrirda darhol almashtirish/o'chirish; ro'yxatda rasm belgisi, bosilsa katta. Navbatdagi yozuvga — internet kelgach ochib qo'shiladi.
- [x] Internet tekshiruvi: navbat har 60 s qayta yuboriladi (Wi-Fi bor, internet yo'q holati); mato kirim/chiqimi navbat orqali (sekin internetda takror yozilmaydi); navbatga tushgan mato formasi tozalanadi; rasm yuklanmasa "yozuv saqlandi" deb aytiladi; omborchiga "Yuborilmaganlar" sahifasi ochildi.
- [ ] Bos/admin uchun yozuvdagi narx/summa.
- [ ] 2-qism deploy bo'lgach: qabul, oqim, bo'lim bichuv/tartib, 409.
- Taxmin qilingan javob shakli (`/xarajatlar`): ro'yxat yoki `{xarajatlar: [...]}`; maydonlar id, nomi, summa, izoh, sana/yaratilgan_vaqt, bekor. Serverdan namuna bilan tekshirilsin.

## Web (sayt) tayyorlash (2026-12-06)
- [x] Web'da server manzili = sayt ochilgan server (`settings.dart`), CORS kerak emas.
- [x] Excel web'da brauzer yuklab beradi (`core/utils/save_file*.dart`), rasm yuklash baytlar orqali.
- [x] `index.html`: tavsif, yuklanish matni. `flutter build web --base-href /app/` (PowerShell'da; Git Bash yo'lni buzadi).
- [x] `release/miniboss-web-1.0.5.zip` (gitignore), ko'rsatma: `SAYT_JOYLASH.md`.
- Tekshirildi: lokal serverda /app/ ostida kirish ekrani (Chrome headless, tor va keng). Haqiqiy serverga kirib ko'rilmagan.
