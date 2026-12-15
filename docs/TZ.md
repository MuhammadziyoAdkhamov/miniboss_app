
# Tikuv sexi — Flutter TZ (tartiblangan, v2)

Asos: "Tikuv sexi — Flutter TZ" (14.12.2026, Tizimon). Tartiblangan: 15.12.2026.

**Bu hujjat haqida.** Bu loyihadagi yagona amaldagi Flutter TZ. Asl TZ mazmuni saqlangan, faqat:

- bir-biriga zid joylar tuzatildi;
- yozilmay qolgan qoidalar qo'shildi (har biri **[aniqlashtirildi]** deb belgilangan, tasdiq kerak bo'lsa 13-bo'limda);
- hozirgi kod (mini BOSS 1.0.12) bilan farqlar 12-bo'limda, API bilan moslashtirish 11-bo'limda jadval qilib yozildi.

Ziddiyat bo'lsa shu hujjat to'g'ri. Loyiha ildizidagi eski `.md` hujjatlar (AI_TOPSHIRIQ, KEYINGI_QADAMLAR, LOYIHA_TAVSIFI, MINIBOSS_TOLIQ va boshqalar) hozirgi kodni tasvirlaydi, TZ emas.

---

## 1. Umumiy

Android telefon, planshet va web uchun bitta Flutter ilova quriladi. Ilova 3 ta filiali bor tikuv sexining xomashyosi, ishlab chiqarishi, ombori, sotuvi va hodimlar oyligini yuritadi. Barcha ma'lumot backend'da saqlanadi, ilovada lokal baza yo'q.

**Biznes qisqacha**

- 3 ta filial bor, 1-filial asosiy. Har filialning o'z hodimlari, xomashyo ombori, tayyor mahsulot ombori va xarajatlari bor.
- Mahsulot yo'li: xomashyo → 8 bosqichli ishlab chiqarish → filial ombori → sotuvchi → mijoz.
- Hodimlar (bichuvchi, tikuvchi va boshqalar) ilovaga kirmaydi. Ularning ishini manager kiritadi, oylik shu yozuvlardan hisoblanadi.

**Texnik talablar**

| Talab | Qiymat |
|---|---|
| Platformalar | Android telefon va planshet (Android 8.0, API 26+), web (Chrome, Edge — oxirgi versiyalar) |
| Flutter | Stable kanal, Dart 3 |
| Holat boshqaruvi | Riverpod |
| Navigatsiya | go_router; web'da har ekranning o'z URL manzili bo'ladi |
| HTTP | dio; JSON uchun freezed va json_serializable |
| Grafiklar | fl_chart |
| Rasm | image_picker (kamera yoki galereya), web'da fayl tanlash |
| Token saqlash | flutter_secure_storage |
| Til | O'zbek (lotin). Matnlar ARB faylda, keyin boshqa til qo'shish oson |
| Internet | Faqat online. Lokal baza va offline navbat yo'q |
| Tekshiruv | `flutter analyze` xato va ogohlantirishsiz o'tadi |

**API.** Barcha endpointlar, rollar, xato kodlari va biznes qoidalari Backend TZ'da yozilgan. Backend staging'da Swagger hujjatini beradi. Backend tayyor bo'lmagan qismlar uchun Swagger asosida mock repository ishlatiladi.

---

## 2. Atamalar

| Atama | Ma'nosi |
|---|---|
| Lot | Bitta xomashyo kirimi (masalan "Paxta, qizil, 120 kg"). Qoldig'i kg da yuritiladi |
| Partiya | Bir yoki bir nechta lotdan ochilgan ish to'plami. 8 bosqichdan o'tadi. Kodi server beradi |
| Bosqich | Bichuv, Overlok, Tikuv, Raspa, Chistka, Piston, Dazmol, Upakovka (shu tartibda) |
| Lavozim | Hodimning ishi. 8 ta lavozim 8 bosqichga mos: bichuvchi, overlokchi, tikuvchi, raspachi, chistkachi, pistonchi, dazmolchi, upakovkachi **[aniqlashtirildi]** |
| Bajarildi | Bosqichda hodim qilgan ish yozuvi: hodim, dona, sana. Oylik shundan hisoblanadi |
| Kutayotgan son | Bosqichga kelgan, lekin hali bajarilmagan dona. Serverdan keladi |
| Brak | Bosqichda yaroqsiz deb topilgan dona |
| Stavka | Bir dona uchun hodimga to'lanadigan summa: bosqich narxi + qo'shimcha xizmat (+ bichuvda DTF) |

---

## 3. Qabul qilingan qarorlar

Asl TZ'dagi ochiq savollar (qavs ichidagi variant qabul qilingan):

1. Xomashyo narxi 1 kg uchun — **ha**.
2. DTF bichuvchiga to'lanadi — **ha**.
3. Razmer hisobi kerak — **yo'q**.
4. Sotuvchi 3 ta filial omboridan ham mahsulot oladi — **ha**.

Asl TZ'da yozilmagan, shu hujjatda qabul qilingan qoidalar **[aniqlashtirildi]**:

5. Brak keyingi bosqichga o'tmaydi va brak donaga ish haqi to'lanmaydi.
6. Qo'shimcha xizmat faqat modelda **yoqilgan** bosqichlarga qo'shiladi.
7. Bichuvda dona bo'yicha cheklov yo'q (cheklov kg bo'yicha, partiya ochishda). Overlokdan boshlab har bosqich oldingi bosqich bajargan sondan oshmaydi.
8. Partiya holatlari: **Bichuvda** → **Jarayonda** → **Yakunlangan**. Holatni server belgilaydi; ilova faqat ko'rsatadi. Ro'yxat filtridagi "Ochiq" = Bichuvda + Jarayonda.
9. O'tkazib yuboriladigan bosqichda kutayotgan son keyingi yoqilgan bosqichga to'g'ridan-to'g'ri o'tadi.

---

## 4. Rollar va menyu

Kirgandan keyin ilova `GET /me` dan rol va filialni oladi va menyuni shunga qarab quradi. Har bir rol faqat o'z bo'limlarini ko'radi. Ruxsatlar serverda ham tekshiriladi; 403 kelsa "Bu amalga ruxsatingiz yo'q" degan xabar chiqadi.

| Rol | Filial | Bosh ekran | Menyu bo'limlari |
|---|---|---|---|
| Boshliq | Hammasi (tepada filial tanlash) | Statistika | Statistika, Ishlab chiqarish, Ombor (Xomashyo, Xarajatlar, Tayyor mahsulot), Hodimlar, Modellar, Oylik, Sotuv, Foydalanuvchilar, Faoliyat lentasi |
| Bosh manager | 1-filial; 2- va 3-filial faqat ko'rish uchun | Bosh ekran (manager) | Ishlab chiqarish, Hodimlar, Modellar, Oylik, Ombor (ko'rish), Faoliyat lentasi (yordamchilar) |
| Yordamchi manager | O'z filiali (2 yoki 3) | Bosh ekran (manager) | Ishlab chiqarish, Hodimlar, Modellar, Oylik, Xomashyo, Xarajatlar, Tayyor mahsulot |
| Omborchi | 1-filial | Bosh ekran (omborchi) | Xomashyo, Xarajatlar, Tayyor mahsulot, Modellar (ko'rish) |
| Sotuvchi | Filialga bog'lanmagan; 3 filialdan mahsulot oladi | Bosh ekran (sotuvchi) | Sotuv, Zaxiram va narxlar, Mijozlar |

**[aniqlashtirildi]** Asl TZ'da jadvaldagi "Bosh ekran" ustuni bilan 2-ekran ("Bosh ekran rolga qarab") bir-biriga zid edi. Endi: manager, omborchi va sotuvchi kirganda 2-ekrandagi qisqa ko'rsatkichlar ochiladi, Boshliq uchun bosh ekran — Statistika.

**[aniqlashtirildi]** Bosh managerning "Yordamchilar faoliyati" — bu 12-ekran (Faoliyat lentasi), faqat 2- va 3-filial yozuvlari bilan.

**Telefonda pastki menyu** (ko'pi bilan 5 ta, qolgani "Yana" ichida) **[aniqlashtirildi]**:

| Rol | Pastki menyu | "Yana" ichida |
|---|---|---|
| Boshliq | Statistika, Ishlab chiqarish, Ombor, Sotuv, Yana | Hodimlar, Modellar, Oylik, Foydalanuvchilar, Faoliyat lentasi |
| Bosh manager | Bosh ekran, Ishlab chiqarish, Hodimlar, Oylik, Yana | Modellar, Ombor, Faoliyat lentasi |
| Yordamchi manager | Bosh ekran, Ishlab chiqarish, Xomashyo, Oylik, Yana | Hodimlar, Modellar, Xarajatlar, Tayyor mahsulot |
| Omborchi | Bosh ekran, Xomashyo, Xarajatlar, Tayyor mahsulot, Modellar | — |
| Sotuvchi | Bosh ekran, Sotuv, Zaxiram, Mijozlar | — |

**Ko'rish rejimi.** Bosh manager 2- yoki 3-filialni tanlasa, ilova faqat ko'rish rejimiga o'tadi:

- Tepada "Faqat ko'rish" yozuvi chiqadi.
- Qo'shish tugmalari va bosib turish menyusi ko'rinmaydi.
- Formalar ochilmaydi.

Omborchi uchun Modellar bo'limi va Bosh manager uchun Ombor bo'limi ham shu tartibda faqat ko'rish uchun ochiladi.

---

## 5. Ishlab chiqarish zanjiri

Mahsulot partiya bo'lib 8 ta bosqichdan ketma-ket o'tadi: Bichuv → Overlok → Tikuv → Raspa → Chistka → Piston → Dazmol → Upakovka. Shundan keyin u filial omboriga tushadi. Ilova har bosqichda nechta dona kutayotganini ko'rsatadi va undan ortiq son kiritishga yo'l qo'ymaydi.

![Ishlab chiqarish zanjiri · 8 bosqich](zanjir.png)

Sxemadagi har bir o'q ilovadagi bitta amal: manager partiya ochadi va har bosqichda "Bajarildi" kiritadi. Upakovkadan keyin mahsulot filial omboriga tushadi va sotuvchi uni to'g'ridan-to'g'ri sotadi (sxemadagi "Sotuvchi zaxirasi" — bu 3 filial omborining umumiy ko'rinishi) **[API bo'yicha]**.

**Ilovada amal qiladigan qoidalar**

- **Partiya ochish.** Manager xomashyo lotini va kg ni tanlaydi. Kg qoldiqdan oshsa, maydon qizil bo'ladi, ostida "Qoldiq: 12,5 kg" yoziladi va "Saqlash" tugmasi o'chadi. Model bu yerda tanlanmaydi.
- **Bichuv natijasi.** Bichuvdagi birinchi yozuvda Model\* tanlanadi, keyin hodimlar va har birining donasi kiritiladi. Bichuvdagi jami dona — partiyaning bichilgan soni. Model tanlanmaguncha ro'yxatda "Model tanlanmagan" yoziladi **[aniqlashtirildi]**.
- **Keyingi bosqichlar.** Hodim, dona va sana kiritiladi. Dona avtomatik ravishda kutayotgan songa teng qilib taklif qilinadi va undan oshmaydi.
- **Kutayotgan son** = oldingi (yoqilgan) bosqichda bajarilgan − shu bosqichda bajarilgan − shu bosqichdagi brak. Bu son serverdan keladi, ilova uni o'zi hisoblamaydi.
- **O'chirilgan bosqich.** Modelda o'chirilgan bosqich kulrang ko'rinadi, yonida "o'tkazib yuboriladi" yoziladi, unga yozuv kiritilmaydi.
- **Stavka.** Bosqich narxi + qo'shimcha xizmat; bichuvda yana + DTF. Formada summa ko'rinib turadi: "50 × 2 300 = 115 000 so'm".
- **Brak.** Brak keyingi bosqichga o'tmaydi, unga ish haqi yo'q.
- **Upakovka.** Saqlangandan keyin "Omborga tushdi: 50 dona" degan xabar chiqadi.
- **Bir nechta bosqich.** Partiya bir vaqtda bir necha bosqichda bo'lishi mumkin (masalan, 100 donasi dazmolda, 200 donasi tikuvda). Partiya sahifasi buni bosqichma-bosqich ko'rsatadi.
- **Sotuv.** Sotuvda son filial omborlaridagi qoldiqdan oshmaydi. Narxi qo'yilmagan modelni sotib bo'lmaydi.

Ilovadagi tekshiruv foydalanuvchiga qulaylik uchun. Yakuniy tekshiruvni server qiladi, uning xatosi ham forma ostida ko'rsatiladi.

---

## 6. Ekranlar

Ilovada 13 ta ekran guruhi bor. \* — majburiy maydon. Har bir ro'yxatda yozuvni bosib tursa (long press), "Tahrirlash" va "O'chirish" menyusi chiqadi. O'chirishdan oldin tasdiqlash oynasi chiqadi, unda nima o'chirilishi yoziladi. Istisnolar: hodim (faqat "Ishdan bo'shatish"), ishlatilgan model (faqat "Nofaol"), sotuv (faqat "Bekor qilish").

### 6.1. Kirish

- Maydonlar: Telefon raqami\* (istalgan ko'rinishda: 90 000 00 00, +998...), Parol\* (ko'rsatish tugmasi bilan), "Kirish" tugmasi. API: `POST /auth/login {phone, password}`.
- Xato bo'lsa: "Login yoki parol noto'g'ri". 429 kelsa: "15 daqiqadan keyin urinib ko'ring".
- Ilova qayta ochilganda saqlangan token bilan avtomatik kiradi. Profil menyusida "Chiqish" tugmasi bor.

### 6.2. Bosh ekran (rolga qarab)

- Manager: ochiq partiyalar soni, bosqichlarda kutayotgan dona, bugun bajarilgan ish.
- Omborchi: xomashyo qoldig'i (kg), tayyor mahsulot qoldig'i (dona).
- Sotuvchi: zaxira (dona), bugungi sotuv (dona va so'm).
- Boshliq: bosh ekran o'rniga Statistika ochiladi.

### 6.3. Xomashyo

- Ro'yxat: nomi, rangi, qoldiq / jami kg, narx, sana. Filtrlar: "Qoldig'i bor" yoki "Hammasi", sana oralig'i, qidiruv.
- Forma: Nomi\*, Rangi, Hajmi (kg)\*, 1 kg narxi\*, Valyuta\* ($ / so'm almashtirgich), Sana\* (standart — bugun), Izoh.
- Dollar tanlansa, pastda jonli ko'rinadi: "≈ 14 606 544 so'm (kurs 12 172,12)". Kurs `GET /currency-rates?date=` orqali, tanlangan sana bo'yicha olinadi.
- Partiyaga berilgan lotni o'chirishga urinilsa, server xatosi ko'rsatiladi.

### 6.4. Xarajatlar

- Ro'yxat oylar bo'yicha guruhlanadi, har oy uchun jami so'mda ko'rinadi (dollar xarajatlar sana kursi bilan o'giriladi).
- Forma: Nomi\*, Summa\*, Valyuta\*, Sana\*, Izoh.

### 6.5. Hodimlar

- Ro'yxat 8 ta lavozim bo'yicha filtr chiplari bilan ko'rsatiladi. "Faol" va "Bo'shagan" filtri bor.
- Forma: F.I.Sh.\*, Telefon, Lavozim\* (8 tadan biri), Ishga kirgan sana.
- Hodim o'chirilmaydi, uning o'rniga "Ishdan bo'shatish" tugmasi bor.
- Hodim kartasida shu oy uchun: dona, ish haqi, avans, qoldiq.

### 6.6. Modellar

- Ro'yxatda har model rasmi bilan: telefonda ro'yxat, planshet va web'da katak (grid).
- Forma bitta ekranda:
  - Rasm (kamera, galereya yoki web'da fayl), Nomi\*, Rangi.
  - Qismlar shu ekranning o'zida qo'shiladi: "+ Qism" bosiladi, nom yoziladi, Enter bosilganda chip paydo bo'ladi. Chipni × bilan o'chirish mumkin. Qismlar faqat ma'lumot uchun, son va narx hisobiga ta'sir qilmaydi **[aniqlashtirildi, 13-bo'lim]**.
  - 8 qatorli bosqichlar jadvali. Har qatorda: yoqish almashtirgichi, bosqich nomi, narx (so'm). Bichuv va Upakovka doim yoqilgan.
  - Bichuv qatori ostida "DTF narxi (ixtiyoriy)".
  - Har qatorda "Qo'shimcha xizmat" maydoni (ixtiyoriy, `extra_uzs`) — faqat shu bosqichga qo'shiladi. Tepada "Hammasiga bir xil" tugmasi bitta qiymatni barcha yoqilgan bosqichlarga yozadi **[API bo'yicha]**.
  - Har qatorda yakuniy stavka: "2 000 + 300 = 2 300" (server `rate_uzs` beradi). Eng pastda bir dona uchun jami ish haqi.
  - Bosqichni yoqish/o'chirish model bo'yicha ish yozilgandan keyin taqiqlanadi (409 `MODEL_LOCKED`), narxni esa istalgan vaqtda o'zgartirish mumkin (eski yozuvlar o'zgarmaydi).
- Partiyada ishlatilgan modelni o'chirib bo'lmaydi, faqat "Nofaol" qilish mumkin.

### 6.7. Ishlab chiqarish (partiyalar)

- Ro'yxat: kod, model (rasmi bilan), bichilgan dona va 8 katakli kichik progress (har katakda shu bosqichda kutayotgan dona). Filtr: Ochiq yoki Yakunlangan.
- "Yangi partiya": xomashyo lotini tanlash (yonida qoldig'i), kg\*. "+ Yana lot" bilan bir nechta lot qo'shiladi. Izoh. Saqlangandan keyin partiya "Bichuvda" holatiga o'tadi.
- Partiya sahifasida 8 bosqich ustma-ust turadi. Har birida: bajarilgan, kutayotgan va brak soni hamda ikkita tugma:
  - "Bajarildi": pastdan oyna ochiladi. Hodim\* (faqat shu lavozimdagi faol hodimlar), Dona\* (kutayotgandan oshmaydi), Sana\* va summa ko'rinadi. "+ Yana hodim" bilan bir nechta hodim qo'shiladi. Bichuvdagi birinchi yozuvda bu oynada Model\* ham bo'ladi.
  - "Brak": Dona\* (kutayotgandan oshmaydi), Izoh\* (majburiy), Sana\*. Bichuvda brak tugmasi yo'q **[API bo'yicha]**.
- Bosqich yozuvlari tarixi partiya sahifasining pastida. Bosib turib tahrirlash yoki o'chirish mumkin (keyingi bosqich olib bo'lgan sondan kam qilib bo'lmaydi — server xatosi ko'rsatiladi).

### 6.8. Tayyor mahsulot ombori

- Model bo'yicha qoldiq: rasm, nomi, dona (`GET /stock`). Modelga bosilsa, harakatlar tarixi ochiladi (`GET /stock/moves`: upakovkadan kirim, sotuv, sotuv bekor qilindi).
- **Alohida "Sotuvchiga chiqarish" amali yo'q [API bo'yicha].** Sotuvchi filial omboridan to'g'ridan-to'g'ri sotadi; mahsulot eng eski partiyadan olinadi (FIFO).

### 6.9. Sotuvchi

- Zaxiram (`GET /seller/stock`): 3 filial omboridagi mahsulot — model, jami dona, filiallar bo'yicha dona, narx. Narx qo'yilmagan bo'lsa, "Narx qo'yilmagan" belgisi. Modelga bosilsa, Narx\* va Valyuta\* qo'yiladi.
- Sotuv uch qadamda:
  1. Mijoz tanlanadi (qidiruv bilan) yoki "+ Yangi mijoz": Ism\*, Telefon.
  2. Model\* va Soni\* qatorlari, ixtiyoriy Filial (berilmasa server 1-filialdan boshlab oladi). Soni zaxiradan oshmaydi, narx sotuvchi narxidan olinadi va uni o'zgartirish mumkin.
  3. Jami so'mda ko'rinadi (dollar narxlar sotuv kunidagi kurs bo'yicha o'giriladi), keyin "Saqlash".
- Sotuvlar tarixi bor. Sotuvni bosib turib "Bekor qilish" mumkin, shunda mahsulot zaxiraga qaytadi.
- Mijozlar ro'yxati: ism, telefon. Mijozga bosilsa, uning sotuvlar tarixi ochiladi.

### 6.10. Oylik va avans

- Oy tanlanadi. Hodimlar ro'yxatida har bir qator: o'tgan oydan qoldiq, ishladi, avans, berildi, qoldiq. Manfiy qoldiq qizil rangda. Lavozim bo'yicha filtr bor.
- Hodimga bosilsa tafsilot: sana, partiya, model, bosqich, dona, stavka, summa.
- "Avans berish": Hodim\*, Summa\* (so'm), Sana\*, Izoh.
- "Oylik berish": Hodim\*, Oy\* (standart — tanlangan oy), Summa\* (standart — qoldiq), Sana\* **[aniqlashtirildi: "Davr" = oy]**.

### 6.11. Foydalanuvchilar (faqat Boshliq)

- Ro'yxat: ism, rol, filial, holati.
- Forma: F.I.Sh.\*, Telefon\* (u bilan kiriladi), Parol\* (kamida 4 belgi), Rol\*, Filial (Bosh manager va Omborchi uchun avtomatik 1-filial; Yordamchi manager uchun majburiy 2 yoki 3; Boshliq va Sotuvchi uchun yo'q).
- Tugmalar: "Bloklash" va "Parolni tiklash".

### 6.12. Faoliyat lentasi (Boshliq va Bosh manager)

- Vaqt bo'yicha ro'yxat: kim, rol, filial, amal (masalan, "Xomashyo qo'shdi: Paxta, 120 kg"), vaqt.
- Filtrlar: foydalanuvchi, filial, sana. Bosh manager faqat 2- va 3-filial yozuvlarini ko'radi.
- Tahrirlangan yozuvga bosilsa, oldingi va yangi qiymatlar ko'rinadi.

### 6.13. Statistika (faqat Boshliq)

7-bo'limda.

### 6.14. Tannarx (faqat Boshliq) [API bo'yicha qo'shildi]

- Partiya sahifasida Boshliq uchun "Tannarx" kartasi: 1 dona mato ulushi, bo'limlar haqi, qo'shimcha xarajat, yakuniy tannarx (`BatchDetail.cost`).
- "Qo'shimcha xarajat" tugmasi: 1 dona uchun so'm (svet, suv, ijara) — `PUT /batches/{id}/overhead`.
- Sotuvlar tarixida Boshliq uchun tannarx va sof foyda ustunlari.

### 6.15. Profil

- Ism, rol, filial. "Parolni o'zgartirish" (eski va yangi parol, `POST /me/password`). "Chiqish".

---

## 7. Statistika

Tepada ikkita tanlov: davr (Bugun, Hafta, Oy yoki Oraliq) va filial (Hammasi, 1, 2 yoki 3). Har bir raqamga bosilsa, uning ortidagi batafsil ro'yxat ochiladi.

| Tab | Nima ko'rsatadi | Ko'rinishi | Endpoint |
|---|---|---|---|
| Umumiy | Ishlab chiqarildi (dona), sotildi (dona va so'm), xomashyo xaridi, xarajat, ish haqi, sodda foyda, sof foyda (tushum − tannarx) | 7 ta katta kartochka | `/stats/overview` |
| Foyda | Sotilgan mahsulot: narx, tannarx, sof foyda; model, filial, kun kesimida; partiyalar tannarxi | Jadval | `/stats/profit`, `/stats/batch-costs` |
| Ishlab chiqarish | Kunlik ishlab chiqarish; bosqichlarda kutayotgan dona; model bo'yicha dona; brak | Chiziqli grafik, ustunli grafik, jadval | `/stats/production` |
| Faol hodimlar | Filial va lavozim bo'yicha faol hodimlar soni; reyting (hodim, lavozim, dona, ish haqi, avans) ish haqi bo'yicha kamayish tartibida; davr ichida ishi bo'lmagan faol hodimlar | Kartochkalar, jadval, ro'yxat | `/stats/workers` |
| Ombor | Xomashyo qoldig'i (kg va so'm); tayyor mahsulot qoldig'i (filial × model); sotuvchi zaxirasi | Jadvallar | `/stats/stock` |
| Sotuv | Kunlik sotuv; model va mijoz bo'yicha dona va summa | Chiziqli grafik, jadval | `/stats/sales` |
| Moliya | Oylar kesimida: xomashyo xaridi, xarajatlar (nomi bo'yicha), ish haqi, avans, tushum | Guruhli ustunli grafik, jadval | `/stats/finance` |

- **Sodda foyda** = tushum − xomashyo xaridi − xarajatlar − ish haqi. Kartochka ostida "taxminiy, kassa usulida" izohi.
- "Ishlab chiqarildi" = davr ichida Upakovkada bajarilgan dona **[aniqlashtirildi]**.
- Telefonda tablar gorizontal aylantiriladi. Planshet va web'da kartochkalar 3 ustunli.
- Grafiklarda o'q nomlari va birliklar (dona, so'm) yoziladi. Qiymat ustiga bosilsa, aniq raqam chiqadi.

---

## 8. Backend bilan ishlash

Ilova har bir ma'lumotni backend'dan oladi va o'zgarishni shu zahoti serverga yuboradi. Internet uzilsa ham bitta "Saqlash" ikki marta yozuv yaratmasligi kerak.

**Ulanish va avtorizatsiya**

- Server manzili build vaqtida: `--dart-define=API_URL=...` (staging va production alohida).
- Har so'rovda `Authorization: Bearer <access_token>`. Tokenlar flutter_secure_storage'da.
- 401 kelsa, ilova bir marta `/auth/refresh` ni chaqiradi va so'rovni qaytaradi. Muvaffaqiyatsiz bo'lsa, tokenlar o'chiriladi va login ekrani ochiladi.
- Bir vaqtda bir nechta 401 kelsa, refresh faqat bir marta chaqiriladi, qolgan so'rovlar uni kutadi.

**Ikki marta yozilmaslik**

- Har "Saqlash" bosilganda yangi UUID yaratiladi va `Idempotency-Key` sarlavhasida yuboriladi.
- Tarmoq xatosidan keyin qayta urinishda xuddi shu UUID yuboriladi.
- So'rov ketayotganda "Saqlash" o'chiq turadi va unda yuklanish belgisi aylanadi.

**Internet yo'q**

- Ekran tepasida qizil chiziq: "Internet yo'q".
- To'ldirilgan forma ekrandan chiqilmaguncha saqlanib turadi. "Qayta urinish" tugmasi bor.
- Lokal baza ham, offline navbat ham yo'q.

**Xatolar**

- Server xatosi `{ "error": { "code", "message", "details" } }` formatida. Foydalanuvchiga `message` ko'rsatiladi.
- 422 va 409 xatolar tegishli maydon ostida qizil matn bilan (masalan, `INSUFFICIENT_STOCK` kg maydoni ostida). Qolganlari snackbar orqali.
- 403: "Bu amalga ruxsatingiz yo'q". 5xx: "Serverda xato, keyinroq urinib ko'ring".

**Ma'lumotni yangilash**

- Ekran ochilganda va saqlashdan keyin qayta yuklanadi. Ro'yxatni pastga tortib yangilash mumkin. Real vaqtda yangilanish shart emas.
- Ro'yxatlar sahifalab yuklanadi (`page`, `limit`), pastga aylantirilganda keyingi sahifa keladi.
- Rasm yuborishdan oldin 1600 px gacha kichraytiriladi, hajmi 5 MB dan oshmaydi.

---

## 9. UI/UX talablari

Ilova daftar kabi sodda: shrift va tugmalar katta, bir ekranda bitta asosiy vazifa, bosishlar soni kam.

**O'lchamlar va formatlar**

- Asosiy matn kamida 16, raqamlar kamida 18. Tugma va bosiladigan joylar kamida 48 px.
- Asosiy tugma ("Saqlash", "Sotish") ekranning pastida, butun kenglikda.
- Raqamlar: 1 250 000 so'm, $1 250,00, 12,5 kg. Raqam maydonlarida raqamli klaviatura.
- Sana tanlagichda standart qiymat — bugun.

**Formalar**

- Majburiy maydonlar \* bilan. Rang va izoh doim ixtiyoriy.
- Qoldiqdan yoki kutayotgan sondan oshsa, maydon qizil bo'ladi, ostida chegara yoziladi va "Saqlash" o'chadi.

**Moslashuvchan joylashuv**

- Telefon (600 px dan tor): pastda menyu (4-bo'limdagi jadval).
- Planshet va web (600 px va undan keng): chapda menyu (NavigationRail yoki Drawer). Ro'yxatlar keng jadval, formalar o'ng panelda ochiladi.
- Qurilma turiga emas, ekran kengligiga qarab moslashadi.

**Holatlar**

- Har ekranda to'rt holat: yuklanmoqda, bo'sh (masalan, "Hali xomashyo yo'q" va "Qo'shish" tugmasi), xato ("Qayta urinish" bilan) va ma'lumot.
- Saqlangandan keyin qisqa tasdiq: "Saqlandi".
- Ko'rish rejimida tepada "Faqat ko'rish" belgisi.
- Matn va fon kontrasti yetarli, tugmalarda ekran o'quvchi uchun nom bo'ladi.

---

## 10. Bosqichlar va qabul qilish mezonlari

Ish 7 bosqichda topshiriladi, tartibi backend bilan bir xil. Har bosqich oxirida Android APK va web build staging backend bilan ishlaydigan holda topshiriladi.

1. Kirish, rollar bo'yicha menyu, foydalanuvchilar
2. Ombor: xomashyo, xarajat, valyuta kursi
3. Modellar, hodimlar
4. Partiya, bosqichlar, brak
5. Tayyor mahsulot ombori, narx, mijozlar, sotuv
6. Oylik va avans
7. Statistika, faoliyat lentasi

**Tekshiruv ro'yxati**

- [ ] Android telefonda, planshetda va web'da (Chrome) ishlaydi; joylashuv ekran kengligiga qarab o'zgaradi
- [ ] Har rol faqat o'z menyusini ko'radi; Bosh manager 2- va 3-filialda hech narsani o'zgartira olmaydi
- [ ] Qoldiqdan yoki kutayotgan sondan ortiq kiritilganda "Saqlash" bosilmaydi; server xatosi to'g'ri maydon ostida chiqadi
- [ ] "Saqlash" ikki marta bosilsa yoki internet uzilib qayta urinilsa, faqat bitta yozuv yaratiladi
- [ ] Dollarda kiritilganda so'mdagi qiymat kurs bilan birga ko'rinadi
- [ ] Model formasida stavka to'g'ri: narx + qo'shimcha xizmat, bichuvda + DTF
- [ ] Har ro'yxatda bosib turish orqali tahrirlash va o'chirish ishlaydi (6-bo'limdagi istisnolar bilan)
- [ ] `flutter analyze` xato va ogohlantirishsiz o'tadi
- [ ] Widget testlar: forma tekshiruvlari, rolga qarab menyu, ko'rish rejimi
- [ ] Release APK va web build yig'ilgan, staging backend bilan sinab ko'rilgan

---

## 11. API bilan moslashtirish (Swagger, 15.12.2026)

Backend tayyor: `https://189-74-101-44.sslip.io/api/v1` (52 yo'l). TZ dan farqlar shu hujjatda tuzatildi va **[API bo'yicha]** deb belgilandi:

- Kirish login emas, telefon raqami bilan. Parol kamida 4 belgi.
- Qo'shimcha xizmat har bosqich uchun alohida (`extra_uzs`).
- Sotuvchiga chiqarish amali yo'q: sotuvchi 3 filial omboridan to'g'ridan-to'g'ri sotadi (FIFO).
- Brak izohi majburiy, bichuvda brak yo'q.
- Boshliq uchun tannarx, qo'shimcha xarajat va sof foyda bor (6.14).
- Partiya holati serverda `open` / `done`.
- Bosh manager faoliyat lentasida yordamchi managerlar va 1-filial yozuvlari ko'rinadi.
- Pul: so'm butun son; dollar va kurs 2 xonali; kg 3 xonali satr (`"12.500"`).
- Barcha POST so'rovlarda (`/auth/*` dan tashqari) `Idempotency-Key` majburiy.

## 12. Hozirgi kod (mini BOSS 1.0.12) bilan farqlar

Loyihadagi kod boshqa (eski) talablar asosida yozilgan. Yangi TZ bo'yicha ishlashdan oldin quyidagilar o'zgaradi:

| Mavzu | Hozirgi kod | Yangi TZ | Nima qilinadi |
|---|---|---|---|
| Internet | drift (SQLite) lokal baza, offline navbat, WebSocket | Faqat online, lokal baza yo'q | drift, drift_flutter, web_socket_channel, connectivity_plus olib tashlanadi; "Yuborilmaganlar" ekrani o'chadi |
| Rollar | bos, admin, boshqaruvchi, sotuvchi, omborchi, tikuvchi | Boshliq, Bosh manager, Yordamchi manager, Omborchi, Sotuvchi | Role enum qayta yoziladi; tikuvchi sahifalari ("Mening ishim", "Oyligim") o'chadi |
| Ish yozish | Model/filial bo'yicha zanjir, partiyasiz | Partiya va 8 bosqich | Ishlab chiqarish moduli yangidan |
| Holatlar | "Jarayonda" → "Qabul qilindi" | Bitta "Bajarildi" | Ikki bosqichli qabul olib tashlanadi |
| Bosqichlar | Bichuv, Averlok, DTF, Tikuv, Raspa, Chistka, [Piston], Dazmol, Upakovka; bo'lim nomidan regex bilan aniqlanadi | Qat'iy 8 bosqich, DTF bosqich emas, bichuvga qo'shimcha narx | Bosqich enum bilan, nom bo'yicha aniqlash olib tashlanadi |
| Komplekt | Komplekt = qismlar bo'yicha eng kami | Komplekt hisobi yo'q, dona bo'yicha | 12-bo'limda tasdiqlanadi |
| Oylik | 15 kunlik davr (1–15, 16–oy oxiri), belgilangan oylik | Oy bo'yicha, avans va qoldiq | Oylik moduli qayta yoziladi |
| Til | Kirill asosiy, lotin avtomatik | Faqat lotin | `app_uz.arb` (lotin) yagona manba |
| Server API | Hozirgi FastAPI, o'zbekcha yo'llar (`/ish-yozuvlari`, `/matolar` ...) | Backend TZ'dagi yangi yo'llar (`/me`, `/currency-rates`, `/stats/*`) | Repository'lar Swagger bo'yicha qayta yoziladi, yo'q joyida mock |
| Paketlar | freezed, json_serializable, fl_chart yo'q | Talab qilinadi | pubspec'ga qo'shiladi |
| TZ'da yo'q funksiyalar | Zakazlar, tannarx/foyda, Excel hisobotlar, PIN, Windows build, razmer | — | Olib tashlanadi yoki keyinga qoldiriladi (12-bo'lim) |

---

## 13. Tasdiq kerak bo'lgan savollar (Tizimon / mijoz uchun)

1. ~~Hozirgi kod taqdiri~~ — hal qilindi (15.12): ilova TZ bo'yicha qayta loyihalanadi.
2. **Qismlar va komplekt.** Model qismlari (Kofta + Ishton) faqat ma'lumotmi, yoki ishlab chiqarish va sotuv komplekt bo'yicha sanaladimi?
3. ~~Oylik davri~~ — API bo'yicha oy (`YYYY-MM`).
4. ~~Brak~~ — API: brakka haq yo'q, tuzatish amali yo'q.
5. **Bosh managerning Ombor ko'rish huquqi** faqat 1-filialmi, yoki 3 filialning omborimi?
6. **TZ'da yo'q funksiyalar** (zakazlar, tannarx, Excel, PIN): olib tashlanadimi yoki keyingi versiyaga qoladimi?
7. ~~Backend~~ — hal qilindi: yangi backend `/api/v1` da ishlayapti (11-bo'lim).
8. **Statistika javoblari.** `/stats/*` endpointlari Swagger'da javob sxemasisiz; aniq JSON shakli kerak (yoki staging'dan namunasi olinadi).
