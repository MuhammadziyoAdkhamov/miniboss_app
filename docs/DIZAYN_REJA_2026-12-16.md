# Dizayn rejasi, 2026-12-16

Tikuv sexi ilovasi, `tz-v2` branchi, boshlang'ich commit `6e69e17`.

**Maqsad:** oyiga ~2 mlrd so'm aylanadigan sexda hech kim sonni noto'g'ri tushunmasin. Kam yozuv, katta son, bir qarashda tushunarli.

**Davom ettirish:** sessiyada shunday yozing: "docs/DIZAYN_REJA_2026-12-16.md bo'yicha 1-qadamdan davom et".

**Vaqt kam bo'lsa:** 1–5-qadamlar yetarli. Shunda bosh ekran va eng muhim pul ekranlari (oylik, kassa, sotuv) tayyor bo'ladi.

Rejadagi sonlar namuna: ekranlar haqiqiy serverda emas, soxta server bilan ko'rilgan.

---

## Avval hal qilinadigan savollar

| № | Savol | Javob bo'lmasa |
|---|---|---|
| 1 | 15 kunlik davr 1–15 va 16–oy oxirimi? | Shunday qilinadi. Ilovaning eski versiyasida ham shunday bo'lgan (`docs/TZ.md`) |
| 2 | 16-sanadan keyin berilgan pul avval 1–15 qarzini yopadimi? | Ha deb olinadi |
| 3 | Statistikadagi "Jarayonda" soni bichuvlar sonini donaga qo'shib yuboradi. Tuzatilsinmi? | Tegilmaydi: bu ko'rinish emas, hisob |

---

## Hozirgi holat

**Oxirgi holat, 2026-12-16 (zaryad 3% bo'lganda yozildi):**

| Qadam | Holat |
|---|---|
| 1, 2: bosh ekran, bo'limlar, bichuvlar ro'yxati | Kod yozilgan, `flutter analyze` xatosiz. Ekranda ko'rilmagan |
| 3: oylik | Fork sessiya yozyapti, `lib/features/payroll/` |
| 4, 5, 7, 8: kassa, sotuv, xarajatlar, xomashyo | Kod yozilgan, hali `analyze` qilinmagan |
| 6: tayyor mahsulot | `stock_screen.dart` yozilgan. `stock_colors.dart`, `handover.dart`, `seller_stock_screen.dart` qolgan |
| 9–13 | Boshlanmagan |

Davr tasdiqlangan: 1–15 va 16–oy oxiri. O'tgan davrlar ham ko'rinishi kerak. Yangi umumiy vidjet: `RecordTile` (`ios_kit.dart`).

Quyidagi jadval faqat birinchi qism haqida.

Kodning birinchi qismi yozilgan va diskda turibdi. **Lekin u xatoga tekshirilmagan, ekranda ko'rilmagan va commit qilinmagan.** 1-qadam tugamaguncha ilovani telefonda qayta ishga tushirmang va APK yig'mang.

Eski ko'rinish vaqtincha kerak bo'lsa: `git stash`. Yangisini qaytarish: `git stash pop`.

| Fayl (`lib/` ichida) | Nima o'zgardi |
|---|---|
| `theme/app_colors.dart` | Izoh yozuvi to'qroq. `inkOf()`: yashil va sariq yozuv oq fonda ham o'qiladi |
| `theme/app_theme.dart` | To'lov chizig'ining bo'sh qismi kulrang. Oldin 114 mln dan 43 mln berilgan bo'lsa ham chiziq to'la ko'rinardi |
| `core/widgets/ios_kit.dart` | `ValueLine`: yorliq chapda, son o'ngda. `unbroken()`: son o'rtasidan bo'linmaydi. `GroupRow`: uzun summa nom ostiga tushadi |
| `theme/stage_style.dart`, `features/production/presentation/stage_tiles.dart` | Bo'lim plitkasi: katta son, ostida "Kutmoqda" va "Bugun tayyor" |
| `routing/app_shell.dart` | Ichki sahifalarda profil doirasi olindi, sarlavha kichrayib ketmaydi |
| `features/home/presentation/boss_dashboard.dart`, `home_screen.dart` | Bosh ekran qayta qurildi (2-qadam) |
| `features/production/presentation/stage_board_screen.dart` | 4 ta son 2×2 joylashgan, bir xil kattalikda |
| `features/batches/presentation/batches_screen.dart`, `batch_where_chips.dart`, `batch_detail_screen.dart` | Bichuvlar oq kartalarda, nom va sana alohida qatorda |

---

## O'zgarmas qoidalar

1. Faqat ko'rinish o'zgaradi. API, hisob va ma'lumot modellariga tegilmaydi. Yagona istisno: 15 kunlik oylik (egasi so'ragan).
2. Bitta kartada bitta asosiy son. Tushuntiruvchi uzun gap yozilmaydi.
3. Yuklanayotgan son `…` ko'rinadi, `0` emas: 0 haqiqiy son deb o'ylanadi.
4. Har sonning birligi yonida turadi: dona, so'm, kg, $.
5. Summa hech qachon ikki qatorga bo'linmaydi va `…` bilan kesilmaydi.
6. Bo'limlar soni bir-biriga qo'shilmaydi, aks holda bitta mahsulot 8 marta sanaladi.
7. "Partiya" so'zi ishlatilmaydi: "ish" yoki "bichuv".
8. O'chirish va bekor qilish har doim tasdiq so'raydi. Bosib turib tahrirlash saqlanadi.
9. Haqiqiy serverga sinov ma'lumoti yozilmaydi. Parollar hech qayerga yozilmaydi.

| Nima | Token | O'lcham |
|---|---|---|
| Ekrandagi eng muhim son | `AppFont.hero` | 40 |
| Kartadagi asosiy son | `AppFont.headlineLarge` | 28 |
| Qatordagi son | `AppFont.titleLarge` | 22 |
| Nom | `AppFont.title` | 20 |
| Oddiy yozuv | `AppFont.body` | 17 |
| Eng kichik yozuv | `AppFont.caption` | 15 |

Telefonda ilova bularni yana 15% kattalashtiradi. Bosiladigan joy kamida 48. Karta burchagi 12. Oraliqlar 8, 12, 16.

Ranglar: yashil = kirim va tayyor, qizil = chiqim, qarz va xato, sariq = berilgan ish.

---

## Qadamlar

### 1. Yozilgan kodni tekshirish

- Loyiha papkasida: `C:\Users\TheMillionaire\src\flutter\bin\flutter.bat analyze --no-pub`
- Ilovani soxta server bilan brauzerda 390×844 o'lchamda ochish.
- Ko'riladigan ekranlar: bosh ekran, Ishlar, bitta bo'lim, Bichuvlar, bitta bichuv, "Yana" ichidagi hamma bo'lim.

**Tayyor:** 0 xato, kesilgan yozuv yo'q, sariq-qora "OVERFLOWED" chizig'i yo'q.

### 2. Bosh ekran (boshliq)

Kod yozilgan, ekranda ko'rib sozlanadi. Yuqoridan pastga:

1. **Bugungi tushum**: 40 o'lchamli son, yonida sotilgan dona.
2. **Bugun tayyor bo'ldi**: 8 bo'lim, 4×2 katak. Har birida belgi, son va nom. Bosilsa bo'lim ochiladi.
3. **Ish haqi qoldig'i**: katta son, "38% berildi" va chiziq. Foiz = berilgan ÷ (berilgan + qolgan).
4. **Omborda tayyor**: dona.
5. **Filiallar**: har filial bitta qatorda, faqat Upakovkadan chiqqan dona.

Oldingi xatolar: "Upakov…" va "Boshqa…" kesilgan, "1 280 / ta" bo'lingan, filial soni ustma-ust tushgan, 5 ta bo'lim "Boshqa bo'limlar" deb qo'shib yuborilgan, ombor soni oylik kartasining ichida turgan.

**Tayyor:** 390×844 da 1–4-bloklar aylantirmasdan ko'rinadi. 360 kenglikda hech narsa kesilmaydi.

### 3. Oylik: har 15 kunda (eng muhim qadam)

**Kim qiladi:** "Loyiha dizayni yaxshilash (fork)" sessiyasi. Boshqa sessiya `lib/features/payroll/` ga tegmaydi. Boshqa ekranlar ishlatadigan nomlar o'zgarmaydi: `payrollMonthProvider`, `workerPayrollProvider`, `PayrollDetailScreen`, `PayrollRow`.

**Fayllar:** `lib/features/payroll/` ichida `presentation/payroll_screen.dart`, `payroll_detail_screen.dart`, `payroll_forms.dart`, `widgets/payroll_widgets.dart`, `data/payroll_providers.dart`, `payroll_strings.dart` va yangi `domain/pay_half.dart`.

**Hozir:** hisob faqat oylik. 5 ta summa tarqoq turadi, eng muhimi ("Qoldiq") ajralmaydi. "Amallar" tugmasi nima qilishini aytmaydi.

**3.1. Hisob.** Serverni o'zgartirish shart emas, kerakli ma'lumot bor:

```
1–15:
  ishladi = shu kunlardagi ishlar summasi      GET /stage-works?from&to
  avans   = shu kunlardagi avanslar            GET /advances?from&to
  berildi = shu oy uchun 15-sanagacha berilgan GET /salary-payments
  15-sana qoldig'i = o'tgan oydan + ishladi − avans − berildi

16–oy oxiri:
  o'tgan davrdan = 15-sana qoldig'i
  ishladi, avans, berildi = oy jami (server) − 1–15 qismi
  qoldiq = serverdagi oy qoldig'i
```

16-sanadan keyin berilgan pul avval 1–15 qarzini yopadi va u yerda "Keyin to'landi" qatori bo'lib chiqadi. Misol:

| | 1–15 | 16–31 |
|---|---|---|
| O'tgan davrdan | 250 000 | 4 110 000 |
| Ishladi | + 4 860 000 | + 5 200 000 |
| Avans | − 1 000 000 | − 500 000 |
| Berildi | 0 | − 4 110 000 |
| Keyin to'landi | − 4 110 000 | |
| **Qoldiq** | **0** | **4 700 000** |

**3.2. Ma'lumotni olish.** Ishlar 500 tadan sahifalab olinadi. Filial ko'rsatilmaydi, hodim raqami bo'yicha biriktiriladi: hodim boshqa filialda ham ishlagan bo'lishi mumkin. Avans yoki oylik saqlangach qayta yuklanadi.

**3.3. Ro'yxat ekrani.**
- Tepada oy almashtirgich, ostida 3 ta katta tugma: `1–15`, `16–31`, `Butun oy`. Oxirgi kun oyga qarab 28, 29, 30 yoki 31.
- Ochilganda bugungi kun turgan davr tanlangan bo'ladi.
- Jami kartasi: "Qoldiq" 28 o'lchamda, ostida qolgan summalar `ValueLine`da.
- Har hodim alohida oq kartada: ism, lavozim va dona, "Ishladi", "Avans", "Berildi", oxirida qalin "Qoldiq". Nol bo'lgan qatorlar chiqmaydi.
- "Ishladi" bosilsa ishlar ro'yxati ochiladi (hozirgidek).
- Manfiy qoldiq qizil.
- Lavozim tugmalarining balandligi 44 emas, 48.
- "Amallar" o'rniga **"Pul berish"**, ichida "Avans berish" va "Oylik berish".

**3.4. Hodim tafsiloti.** O'sha 3 ta tugma. Ishlar, avanslar va berilgan oylik tanlangan davr bo'yicha ajratiladi, uchalasi oq kartalarda.

**3.5. Oylik berish formasi.** Summa tepasida "1–15 dekabr qoldig'i: 4 110 000 so'm". Summa maydoni shu son bilan to'ladi. "Qoldiqdan ko'p" ogohlantirishi qoladi. Server to'lovda faqat oyni saqlaydi, davr sanadan aniqlanadi.

**3.6. Sinov holatlari.**
- Avans ishlaganidan ko'p: qoldiq manfiy va qizil.
- Dekabr oyligi 2-yanvarda berilgan: 16–31 ga kiradi.
- Fevral va 30 kunlik oy.
- Bo'shagan hodimning qoldig'i ham ko'rinadi.
- Hech kim ishlamagan davr.

**Tayyor:** har hodimda va jamida 1–15 + 16–oxiri = oy jami, serverdagi son bilan so'migacha bir xil.

### 4. Kassa

**Fayl:** `lib/features/production/presentation/cash_screen.dart`

**Hozir:** dollar va so'm kartalari har xil balandlikda, so'm summasi kichrayib ketgan. "Sotuvda / n tushum" so'z o'rtasidan bo'lingan. "Dollar −$11 200" tepadagi "$7 350" qoldiqqa zid ko'rinadi.

**Qilinadi:**
1. Ikki qoldiq kartasi ustma-ust, butun enga, son 28. Fon to'qroq, oq yozuv o'qiladi.
2. Har qator `ValueLine`: kirim yashil `+`, chiqim qizil `−`.
3. Serverdagi `net` nimaligi `docs/openapi.json` dan aniqlanadi. Kirimdan chiqim ayirmasi bo'lsa, karta oxirida "Kirim − chiqim" deb yoziladi. Aniqlanmasa joyi o'zgarmaydi.
4. Ro'yxat ostida 112 bo'sh joy: "Ayirboshlash" tugmasi oxirgi qatorni yopmaydi.

**Tayyor:** 1 819 500 000 so'm bitta qatorda to'liq ko'rinadi.

### 5. Sotuv

**Fayllar:** `lib/features/sales/presentation/sale_widgets.dart`, `sales_screen.dart`

**Hozir:** mijoz nomi "Samar / qand", sana "16.12.20 / 26" deb bo'lingan. Tannarx va foyda bitta qatorda aralash.

**Qilinadi:**
1. Mijoz nomi butun enga, ostida sana va dona.
2. Jami summa katta, alohida qatorda.
3. Faqat boshliqqa: "Tannarx" va "Foyda" alohida qatorlarda. Foyda yashil, zarar qizil.
4. Bekor qilingan sotuv kulrang va bekor qilingani yozilgan.
5. Sotuv tafsiloti: mahsulotlar va jami oq kartalarda.

**Tayyor:** 30 harfli mijoz nomi va 999 000 000 so'mlik sotuv bitta kartada o'qiladi.

### 6. Tayyor mahsulot ombori

**Fayllar:** `lib/features/sales/presentation/stock_screen.dart`, `handover.dart`, `stock_colors.dart`, `seller_stock_screen.dart`

**Hozir:** ro'yxat boshqa ekranlarga o'xshamaydi. "1540" ajratilmagan va birligi yo'q.

**Qilinadi:**
1. Tepada jami: "3 010 dona" katta, yonida "4 model".
2. Har model oq kartada: nom, "1 540 dona", ostida filiallar `ValueLine`da.
3. Bosilganda ranglar va harakatlar ochilishi saqlanadi.
4. Harakatlar: kirim yashil `+`, chiqim qizil `−`.
5. "Sotuvchilarda" bo'limi ham shu ko'rinishda.

### 7. Xarajatlar

**Fayl:** `lib/features/expenses/presentation/expenses_screen.dart`

**Hozir:** summalar bir chiziqda turmaydi. Oy sarlavhasida "32 850 / 000 so'm" bo'lingan. 683 va 702-qatorlarda yozuv 13 o'lchamda.

**Qilinadi:**
1. Nom chapda, summa o'ngda. Sig'masa summa nom ostiga tushadi.
2. Ostida tur belgisi va sana.
3. Oy sarlavhasi: oy nomi, katta jami, "Bozor xaridlari" va "Boshqa" alohida qatorda.
4. 13 o'lchamli yozuvlar kamida 15.

### 8. Xomashyo

**Fayl:** `lib/features/raw_materials/presentation/raw_materials_screen.dart`

**Hozir:** "jami 1 / 200 kg" bo'lingan. Narx, sana va jami bitta gapda aralash.

**Qilinadi:** qoldiq o'ngda katta turadi. Ostida birinchi qatorda 1 kg narxi, ikkinchisida "Olingan: 1 200 kg · 14.12.2026".

### 9. Hodim sahifasi va ish oynalari

**Fayllar:** `lib/features/production/presentation/worker_work_screen.dart`, `production_sheets.dart`

**Hozir:** "Tugatsa: 160 × 4 500 = 720 000 / so'm" bo'lingan. "60 ta boshlagan, 100 ta hali boshlamagan" uzun gap.

**Qilinadi:**
1. Ish kartasi: model nomi, katta dona, keyin uch qator: Boshlagan 60, Boshlamagan 100, Tugatsa 720 000 so'm.
2. Pastda ikkita katta tugma: "Boshladi" va "Bajarildi" (hozirgidek).
3. Berish, boshlash va bajarildi oynalari: son maydoni katta, keyingi bo'lim tugmalari kamida 48, summa alohida qatorda.

### 10. Bichuv sahifasi

**Fayllar:** `lib/features/batches/presentation/batch_detail_screen.dart`, `cut_parts_card.dart`, `stage_sheets.dart`

**Hozir:** "Jarayonda" yozuvi tugmaga o'xshaydi. Izoh yorliqsiz turadi. Model nomi ikkinchi marta katta harflarda takrorlanadi.

**Qilinadi:**
1. Holat oddiy belgi (`Pill`) bo'ladi, bosiladiganga o'xshamaydi.
2. Izoh oldida "Izoh" yorlig'i.
3. Takroriy sarlavha o'rniga "Qism va rang bo'yicha".
4. Har bo'limda Bajarildi, Kutmoqda va Brak sonlari bir xil kattalikda.
5. "Bajarildi" va "Brak" oynalari katta tugmali.

### 11. Statistika

**Fayllar:** `lib/features/stats/presentation/overview_tab.dart` (703, 722, 759, 845, 861, 877, 1064, 1366-qatorlar), `stats_view.dart`

**Hozir:** birlik, foiz va izohlar 12–14 o'lchamda. Jadvallar yonga suriladi.

**Qilinadi:**
1. Hamma kichik yozuv kamida 15.
2. Foiz rangi `inkOf()` orqali to'qroq.
3. Jadval telefonda yonga surilmaydi: har qator kartaga aylanadi, ustun nomlari to'liq o'zbekcha.

### 12. Hodimlar, modellar, foydalanuvchilar, faoliyat lentasi

**Fayllar:** `workers_screen.dart`, `models_screen.dart`, `users_screen.dart`, `activity_screen.dart`

1. Telefon raqami, summa va "1-filial" bo'linmaydi: matn `unbroken()` dan o'tadi.
2. Hodim formasidagi oy hisobi `ValueLine`da, "Qoldiq" qalin.
3. Lavozim tugmalarining balandligi 48.
4. Faoliyat lentasida kim va qachon alohida qatorda.

### 13. Hali ko'rilmagan ekranlar

Bular ekranda ochib ko'rilmagan, kamchiliklari noma'lum:

- Yangi bichuv, sotish (3 qadam), mijozlar, sotuvchi qoldig'i.
- Formalar: xomashyo, xarajat, model, hodim, foydalanuvchi, avans, oylik.
- Profil va rang tanlash oynasi.
- Boshqa rollar: bosh manager, yordamchi manager, omborchi, sotuvchi.

Har birida tekshiriladi:

1. Asosiy tugma bitta, katta, pastda. Klaviatura ochilganda yopilib qolmaydi.
2. Majburiy maydon belgilangan. Xato yozuvi maydon ostida va nima qilish kerakligini aytadi.
3. Yoqish-o'chirish iOS kaliti bilan (`CupertinoSwitch`).
4. Saqlangach hamma joyda bir xil xabar chiqadi.
5. Bo'sh ro'yxat, internet yo'q va xato holatlari tushunarli.

Ma'lum kamchilik: manager bosh ekranida "Ochiq bichuvlar" kartasi 8 ta plitka ostida qolib ketadi. U tepaga chiqariladi.

### 14. Yakuniy tekshiruv

| Nima | Variantlar |
|---|---|
| Ekran | 360, 390, planshet 768 |
| Mavzu | oq, qora, qora va tillarang |
| Yozuv o'lchami | eng kichik va eng katta |
| Rol | 5 ta rolning hammasi |
| Sonlar | 1 999 999 999 so'm, manfiy, 0, bo'sh ro'yxat |
| Ism va nom | 30 harfdan uzun |

So'ng `flutter analyze` 0 xato va `git status` da ortiqcha fayl yo'q. `lib/l10n/app_localizations*.dart` da faqat qator oxiri o'zgargan bo'lsa, commitga kirmaydi. `flutter test` faqat egasi so'rasa ishga tushiriladi.

### 15. Topshirish

Har biri egasining alohida ruxsati bilan:

1. Commit (`tz-v2`, `main` ga tegilmaydi).
2. Push. Oldin `git fetch origin tz-v2` va `git rebase origin/tz-v2`. Force-push qilinmaydi.
3. APK yig'ish.

---

## Vaqt

Claude bajarganda, laptop zaryadga ulangan holda:

| Ish | Vaqt |
|---|---|
| Qolgan kodni yozish | ~8 daqiqa |
| Ko'rish uchun yig'ish, 3 marta | ~10 daqiqa |
| Ekranlarni ko'rish va tuzatish | ~10 daqiqa |
| **Jami** | **~25–30 daqiqa** |

Ikki sessiya ishlasa, fayllar bo'lingan: `lib/features/payroll/` fork sessiyada, qolgan hammasi asosiy sessiyada. Bir faylni ikkalasi o'zgartirsa, biri ikkinchisining ishini o'chirib yuboradi.
