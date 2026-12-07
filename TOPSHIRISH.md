# mini BOSS — topshirishga tayyorlash ro'yxati (2026-12-06)

Holat: `flutter analyze` toza, 197 test o‘tadi, `release/miniboss-1.0.4.apk` yig‘ilgan.
Server: https://189-74-101-44.sslip.io (`GET /health` = 200; ilova login/ish oqimi yangi domenda hali tekshirilmagan).

## Bugun qilindi (1.0.3)
- [x] Bo'limlar zanjiri qoldig'i: Bichilgan → Tikuv → (Kichik ombor) → Chistka → Dazmol → Asosiy ombor.
      Kartochkada katta son — shu bosqichda turgan mol (keyingi bosqich hali olmagan), kichik qator — "bugun +N".
      Model va filial bo'yicha alohida hisoblanadi. Averlok, raspad, chok zanjirga kirmaydi (faqat oylik uchun).
      Fayllar: `lib/features/ish_yozish/domain/stock_chain.dart`, `home_screen.dart` (`_ChainGrid`)
- [x] Oldingi bosqichdan kelganidan ko'p yozilsa ogohlantiradi ("Бичувдан бу моделдан фақат 70 та келган. Барибир 120 та ёзилсинми?").
      Ish yozishda va tahrirda (`work_screen.dart`, `_fitsChain`).
- [x] "Кичик омбор" bo'limi serverda ochilsa, zanjirga nomidan o'zi qo'shiladi.

## 1. SERVER (backend) — ilovadan tuzatib bo'lmaydi, birinchi navbatda
- [ ] **S1. `GET /ombor/tayyor-mahsulot` 500 qaytaradi** (bos, admin, sotuvchi). Sotuvchi qoldiqni ko'rmaydi → sotuv qila olmaydi. ENG MUHIM.
- [ ] **S2. Ikkala boshqaruvchi 2-filialga biriktirilgan, 2- va 3-filialda bitta ham bo'lim yo'q** → ularning bosh sahifasi bo'sh. 2- va 3-filialga bo'limlar ochilsin (Бичув, Тикув, Чистка, Дазмол, Упаковка; Упаковка `yakuniy_bosqich=true`), yoki boshqaruvchi to'g'ri filialga o'tkazilsin (bos ilovada xodim formasidan qila oladi).
- [ ] S3. Bo'lim tartibi: Бичув va Тикув ikkalasi `tartib=1`. To'g'risi: Бичув 1, Тикув 2, Аверлок 3, Чистка 4, Дазмол 5, Упаковка 6.
- [ ] S4. "Qabul qildim" (bo'limdan bo'limga o'tkazish va qabul tasdig'i) uchun endpoint yo'q. Kerak bo'lsa — backend yangi jadval/endpoint qiladi, keyin ilova 1–2 kunda ulanadi.
- [ ] S5. `omborchi` roli serverda bor ("Sinov omborchi"), `/xarajatlar` yo'q. Ilovada omborchi endi mato ombori bilan ishlaydi (kirim, bichuvga, brak, qoldiqni tuzatish); xarajatlar uchun server endpointi kerak. Omborchining server huquqlari tasdiqlansin.
- [ ] S6. Hamma test hisoblarining paroli bir xil — topshirishdan oldin har biriga yangi parol.
      Ilovada tayyor (1.0.4): Bos → Profil → "Пароллар" — hamma xodimga yangi parol, o'ziga — eski parol bilan.

## 2. ILOVA — qolgan ishlar (taxminan 3–4 soat, S1 va S2 tuzatilgach)
- [x] I1. Doimiy imzo kaliti va `applicationId = uz.miniboss.app` sozlangan (`android/app/build.gradle.kts`). Kalit `android/app/miniboss-release.jks` + `android/key.properties` gitda YO'Q: ularni xavfsiz joyga zaxiralang (yo'qolsa ilovani yangilab bo'lmaydi). Imzolangan APK hali yig'ilmagan (so'ralganda `flutter build apk --release`).
- [x] I2. Ilova ikonkasi — `assets/logo.png` dan (1.0.4).
- [x] I3. Omborchi roli ilovada bor (bosh sahifa + Ombor). Boshqa noma'lum rol bilan kirilsa "bu rol uchun bo'lim yo'q" deyiladi.
- [ ] I4. Asosiy ombor soni server qoldig'i ishlamasa `qadoqlangan − sotilgan` dan hisoblanadi; sotuvlar ro'yxati serverdan ko'pi bilan 200 ta keladi. S1 tuzatilsa muammo yo'q; aks holda sotuvlarni sahifalab olish. ~15 daqiqa.
- [x] I5. "Bugun kiritilgan ish" sahifasida ham zanjir ogohlantirishi bor.
- [ ] I6. Git: oxirgi commit "version 1"; shundan beri hech narsa commit qilinmagan. Bir vaqtda faqat BITTA AI sessiya ishlasin (2026-12-06 da boshqa sessiya `lib/core/sync/` ni o'zgartirdi).

## 3. HAQIQIY TELEFONDA TEKSHIRUV (S1, S2, I1 dan keyin, ~1.5 soat)
Har biri bilan kirib, natijani belgilang:
- [ ] Bos: bosh sahifa ochiladi, zanjir raqamlari bor, Hisobotlar, Oylik, Excel yuklanadi.
- [ ] Admin: hamma bo'lim, filial filtri, xodim qo'shish.
- [ ] Boshqaruvchi 1 va 2: o'z filiali bo'limlari ko'rinadi, ish yozadi → bos sahifasida 1–3 soniyada ko'rinadi.
- [ ] Zanjir: Bichuvga 100 yozing → "Bichilgan 100". Tikuvga 30 → Bichilgan 70, Tikuv 30. Tikuvga yana 120 → ogohlantirish chiqadi.
- [ ] Upakovkaga yozish → Asosiy ombor oshadi → sotuvchida tayyor qoldiq ko'rinadi → sotuv → qoldiq kamayadi; qoldiqdan ko'p sotib bo'lmaydi.
- [ ] Internetni o'chirib ish yozish → "navbatga qo'shildi" → internet kelganda o'zi yuboriladi.
- [ ] Ilovani yopib ochish → PIN so'raydi; ma'lumot yo'qolmaydi.
- [ ] Narx va summa faqat bos (va admin) da ko'rinadi.

## 4. KEYINGI BOSQICH (topshirishdan keyin, mijoz bilan kelishib)
- "Qabul qildim" (S4 tayyor bo'lgach) — 1–2 kun.
- Omborchi: mato kirim/chiqim, xarajatlar (S5 dan keyin) — 2–3 kun.
- Mato sarfi (m / sm / kg model bo'yicha), model rasmlarini kengaytirish, analitika — 1–2 hafta.
- `+10 / +14 / +15` tez tugmalari hozir yo'q (avval qo'shilgan, keyin olib tashlangan). Mijoz so'rasa — 15 daqiqa.
