# mini BOSS — ilovaning to'liq funksional tavsifi (rol-rol, ekran-ekran)

Sana: 2026-12-13. Kod holati: `main` (oxirgi commit `01f2961`, versiya 1.0.12).
Manba: `lib/` dagi hamma ekran kodi qayta o'qib chiqilgan. Ekrandagi yozuvlar lotin
tarjimadan (`lib/l10n/app_uz.arb`) aynan olingan; ilovaning asosiy tili — kirill.

Bu hujjat **nima bor va qanday ishlaydi** degan savolga javob beradi: qaysi rolda qaysi
oyna ochiladi, oynada nima ko'rinadi, nima kiritiladi, qaysi tugma nima qiladi.
Texnik tafsilotlar (API, baza jadvallari, sinxronizatsiya, yig'ish) — `MINIBOSS_TOLIQ.md`,
server — `BACKEND_TOLIQ.md`, davom etayotgan audit — `AUDIT_REJA.md`.

---

## Mundarija

1. Loyiha bir qarashda
2. Asosiy tushunchalar (bular bilmasa hech narsa tushunilmaydi)
3. Rollar va kim qayerga kira oladi
4. Hamma oynalarda umumiy qoidalar
5. Har bir rol: bosh sahifa, menyu, imkoniyatlar
6. Ekranlar katalogi (har oynaning to'liq tavsifi)
7. Uchidan-uchiga jarayonlar (misollar bilan)
8. Hisob-kitob qoidalari va formulalar
9. Ruxsatlar matritsasi (kim nimani ko'radi / qiladi)
10. Ochiq savollar va ma'lum cheklovlar
11. Ekran → fayl xaritasi (kod bilan ishlovchi uchun)

---

## 1. Loyiha bir qarashda

- **Nima:** bolalar kiyimi (dvoyka — 2 qismli, troyka — 3 qismli komplekt) tikadigan sex
  uchun boshqaruv ilovasi. Qog'oz daftarni almashtiradi.
- **Kim uchun:** sex egasi (bos) va uning xodimlari. Sexda **3 filial**
  ("MINI BOSS filial 1/2/3"), har birida bir xil ishlab chiqarish zanjiri.
- **Platforma:** Flutter — Android telefon (asosiy), web, Windows. Server: FastAPI + PostgreSQL.
- **Dizayn g'oyasi:** iPhone uslubida, minimal, "daftardek tez". Katta shrift, katta tugmalar,
  har oynada bitta asosiy vazifa, asosiy tugma pastda (bosh barmoq yetadigan joyda).
- **Ilova nimalarni yuritadi:**
  ishchilarga ish yozish (bosqichma-bosqich), mol qaysi bosqichda turgani, brak, mato ombori,
  tayyor mahsulot va sotuv, mijozlar, zakazlar, bozorlik/xarajatlar, 15 kunlik ishbay oylik,
  model narxlari va tannarx, foyda, filiallar tahlili, o'zgarishlar tarixi, Excel hisobotlar.
- **Internetsiz ishlaydi:** yozuv navbatga tushadi, internet kelganda o'zi yuboriladi.
  Boshqa odam o'zgartirsa ekranlar jonli yangilanadi (WebSocket).

---

## 2. Asosiy tushunchalar

### 2.1. Ishlab chiqarish zanjiri (bosqichlar)

```
Mato ombori → Bichuv → Averlok → Chok (Tikuv) → Raspa → Chistka → [Piston] → Dazmol → Upakovka → Tayyor mahsulot → Sotuv
```

- Har filialda har bosqich — bitta **bo'lim** (masalan "Tikuv · MINI BOSS filial 2").
- **Uchta asosiy bosqich**: Bichuv, Tikuv, Upakovka. Bos sahifalarida asosan shu uchtasi
  ko'rsatiladi; qolganlari (Averlok, Raspa, Chistka, Dazmol, Piston...) yordamchi.
- Bosqich bo'lim **nomidan** aniqlanadi (Бичув, Тикув/Чок, Упаковка...). Nom o'zgarsa zanjir uziladi.
- **Upakovka — yakuniy bosqich**: u yerda qabul qilingan mol avtomatik "Tayyor mahsulot" bo'ladi
  va sotuvga chiqadi.
- Har bosqich **faqat oldingi bosqich qabul qilgan sondan** olishi mumkin. Masalan, Bichuvda 100 ta
  Kofta Qizil qabul qilingan bo'lsa, Tikuv shu Kofta Qizildan 100 tadan ko'p yoza olmaydi
  (ilova "Faqat N ta qoldi" deb to'xtatadi). Bichuvga cheklov yo'q.
- Aksincha ham: keyingi bo'lim olib bo'lgan yozuvni kamaytirib / o'chirib / "Jarayonda"ga
  qaytarib bo'lmaydi ("Keyingi bo'lim bundan N tasini olgan: undan kam qilib bo'lmaydi").

### 2.2. Ish holatlari

Har yozuv ikki holatdan biri:

| Holat | Bichuvda nomi | Rangi | Ma'nosi |
|---|---|---|---|
| **Jarayonda** | **Bichilyapti** | to'q sariq | ish ishchiga berildi, hali tugamagan |
| **Qabul qilindi** | **Bichilgan** | yashil | sanab qabul qilindi |

- Yangi ish **doim "Jarayonda"** bo'lib saqlanadi.
- **Oylik, keyingi bosqich qoldig'i va tayyor mahsulot faqat "Qabul qilindi" bo'yicha** sanaladi.
- "Qabul qilindi" bosilganda ilova "Brak bormi?" deb so'raydi (sukut 0).

### 2.3. Model, qism, komplekt, rang

- **Model** — mahsulot (masalan "1101 — Tuyaqushcha"). Kodi, nomi, rasmi, filiali (yoki "Hamma filial"),
  **komplekt tarkibi** (qaysi qismlardan iborat), bosqich narxlari bor.
- **Qism** (mahsulot turi) — Kofta, Ishton (Shim), Kostyum... Hamma filialga umumiy.
- **Komplekt** — modelning hamma qismi to'liq to'plami. **Komplekt soni = qismlar bo'yicha eng kami**:
  70 Kofta + 50 Ishton = **50 komplekt**. Ilova deyarli hamma joyda sonni komplektda ko'rsatadi
  (bosqichlar hech qachon qo'shib yuborilmaydi — bitta kiyim har bosqichdan o'tadi).
- **Rang** — Qora, Oq, Pushti... hamma filialga umumiy; yozuvda ixtiyoriy.
- **Razmer** — katalogda bor, sotuvda tanlanadi.

### 2.4. Brak

- Brak **qabulda** belgilanadi ("Brak bormi?") yoki keyin "Bugun kiritilgan ish"da "Brak deb belgilash".
- Brak keyingi bosqichga o'tmaydi; ish haqi brakka yozilmaydi.
- Brak "Braklar" bo'limida turadi; tuzatilganda **"To'g'irlandi"** bosiladi — dona o'sha bosqichda
  yaroqli bo'lib qaytadi. Ekranda: "To'g'irlangan donaga ish haqi yozilmaydi"
  (server tomonda bu hali ochiq savol — 10-bo'lim).
- Yozuvning hammasini brak qilib bo'lmaydi: kamida 1 dona yaroqli qoladi.

### 2.5. Filial

- Xodim filialga biriktiriladi (yoki "Hamma filial"). Filialga biriktirilgan odam **faqat o'z filialini
  ko'radi** (buni server ajratadi).
- Bos va admin hamma filialni ko'radi, ko'p joyda filial bo'yicha filtr bor.

### 2.6. Ishbay narx va 15 kunlik oylik

- Ishchi ishbay oladi: **dona × shu bosqich narxi**. Narx modelning "Narxlar" sahifasida
  **1 komplekt uchun** yoziladi, server uni qismlarga bo'ladi.
- **Qo'shimcha xizmat** narxi har bosqich narxiga qo'shiladi (2 000 + 800 → ishchiga 2 800).
- Narx yozuv paytida **muzlatiladi** (keyin narx o'zgarsa eski yozuv o'zgarmaydi).
- Oylik davri: **har oy 1–15 va 16–oy oxiri**. Bos davrni yopadi — yopiq davrda hech kim hech narsani
  o'zgartira olmaydi.
- Xodim **belgilangan oylik** (oyma-oy qat'iy summa) bilan ham bo'lishi mumkin.

### 2.7. Tannarx va foyda (faqat bos ko'radi)

- **Tannarx (1 komplekt) = Ish haqi (komplekt) + DTF jami + Mato (komplekt)**.
- Mato narxi — haqiqiy bichuvdan (olingan kg × 1 kg narxi ÷ bichilgan dona); bichuv hali bo'lmasa —
  model "Nastel" ma'lumotidan taxminan.
- **Foyda = Tushum − sotilganlar tannarxi − xarajatlar − brak** (serverda hisoblanadi).
- Tannarxdan arzon sotib bo'lmaydi (server rad etadi).
- Dollar kursi: server har kuni CBU dan oladi; bos qo'lda o'zgartirsa — shu kun hamma uchun shu kurs.

---

## 3. Rollar va kim qayerga kira oladi

| Rol (kodda) | Ekrandagi nomi | Kim | Filial | Ilovaga kiradimi |
|---|---|---|---|---|
| `bos` | Boshliq | sex egasi | hammasi | ha |
| `admin` | Asosiy boshqaruvchi | bosning o'rinbosari | hammasi (yozishda tanlaydi) | ha |
| `boshqaruvchi` | Boshqaruvchi | filial boshlig'i | faqat o'ziniki | ha |
| `sotuvchi` | Sotuvchi | tayyor molni beradi | o'ziniki | ha |
| `omborchi` | Omborchi | mato va bozorlik | o'ziniki; filialsiz bo'lsa — har safar tanlaydi | ha |
| `tikuvchi` | Ishchi | tikuvchi, bichuvchi, dazmolchi... | o'ziniki | **amalda yo'q**: serverda telefon/parolsiz yaratiladi, unga ish boshqalar tomonidan yoziladi |

Ilovada tikuvchi uchun sahifalar bor ("Mening ishim", "Oyligim"), lekin qaror bo'yicha ishchi
ilovaga kirmaydi.

### 3.1. Kirish

1. **Kirish oynasi**: Telefon (+998 va 9 raqam) va Parol → "Kirish". Tepada uchta kichik tugma:
   ko'rinish (tema), til (kirill/lotin), server manzili. Xato forma ostida qizil fonda turib qoladi.
   "Namoyish rejimi" (demo kirish) faqat ishlab chiqish/demo yig'masida ko'rinadi.
2. **PIN**: birinchi kirishda "PIN o'rnating" (4 raqam, takrorlash) yoki "Hozircha kerak emas".
   Ilova fonga o'tsa qulflanadi → "PIN-ni kiriting". 5 marta xato → hisobdan chiqaradi
   (yuborilmagan yozuvlar saqlanadi). "PIN-ni unutdim" — qayta kirish.

### 3.2. Navigatsiya (pastki menyu)

| Rol | Pastki menyu / menyu |
|---|---|
| Bos | pastki menyu **yo'q**; chap tepada **≡ menyu** (pastda) |
| Admin | Bosh sahifa · Ombor · Bozorlik |
| Boshqaruvchi | Bosh sahifa · Rasmlar · Zakazlar (ko'rilmagan zakazlar soni qizil belgida) |
| Sotuvchi | Bosh sahifa · Sotuvga · Sotuvlarim · Oyligim |
| Omborchi | Bosh sahifa · Ombor · Bozorlik |
| Ishchi | Bosh sahifa · Mening ishim · Oyligim |

Hamma rolda o'ng tepada avatar → **Profil**. Keng ekranda (planshet, kompyuter) pastki menyu
chap tomonga o'tadi (yon panel), u yerda Profil va Chiqish ham bor.

**Bosning ≡ menyusi** (guruhlar bilan, daftar tartibida):
- Asosiy oyna · Sotuv tarixi
- **Moliya:** Hisobot: foyda, tushum, chiqim · Oylik · Xarajatlar · Tahlil
- **Ishlab chiqarish:** Filiallar · Bugun kiritilgan ish · Ish yozish · Braklar · Zakazlar · Ombor
- **Sozlamalar:** Modellar · Xodimlar · Dollar kursi (ostida "1 $ = … so'm") · O'zgarishlar tarixi
- Chiqish

---

## 4. Hamma oynalarda umumiy qoidalar

- **Bosish** — ochish/tanlash; **bosib turish** — tahrirlash (nomini o'zgartirish, o'chirish).
  Shu sabab ko'p ro'yxat ostida "O'zgartirish uchun bosib turing" izohi bor.
- **Har o'chirish tasdiq so'raydi** ("Yozuv o'chirilsinmi?", "«Nom» o'chirilsinmi?").
- Har ichki oynada chap tepada **orqaga** strelka.
- Natija pastda qisqa xabar bilan: "Saqlandi", "O'chirildi", server xatosi matni.
- Internet yo'q bo'lsa yozuv **navbatga** tushadi: "Navbatga qo'shildi, internet kelganda yuboriladi";
  bunday yozuvda kichik to'q sariq "Yuborilmagan" belgisi bo'ladi va u tahrirlanmaydi.
  Navbatga tushadiganlar: ish yozuvi, sotuv, mijoz, mato harakatlari, xarajat.
  Xodim, narx, oylik, zakaz, rasm — faqat internet bilan.
- Server navbatdagi yozuvni rad etsa, bosh sahifa tepasida **qizil banner**:
  "N ta yozuv serverga qabul qilinmadi — bosing" → "Yuborilmaganlar" oynasi.
- Ro'yxatni pastga tortsa — yangilanadi.
- Pul hamma joyda "1 140 000 so'm" ko'rinishida; dollar bo'lsa "50 $ (605 000 so'm)".
- Narx va summalar **faqat bos va adminga** ko'rinadi (server boshqa rollarga narx yubormaydi;
  ba'zi joylarda — faqat bosga).

---

## 5. Har bir rol

### 5.1. Bos (Boshliq)

**Bosh sahifa — "Asosiy oyna"** (bir qarashda hamma narsa):

1. Tepada sarlavha: "**Bugun** · 13-dekabr 2026, shanba" (davr nomi oltin rangda).
2. Davr tugmalari: **Bugun · Kecha · 7 kun · Shu oy**. Davr "Hisobotlar" bilan umumiy
   (u yerda aniq kun/yil tanlansa, bu yerda ham o'sha davr).
3. Filial tugmalari (filial 1 tadan ko'p bo'lsa): **Umumiy · MINI BOSS filial 1 · 2 · 3** (yonga suriladi).

**"Umumiy" tanlanganda** to'rt blok:

- **Pul**
  - Katta karta **Foyda** (yashil, zarar bo'lsa qizil), ostida izoh
    "Tushum − sotilganlar tannarxi − xarajatlar".
  - Yonma-yon: **Tushum** (ostida "+12% oldingi davrga nisbatan") va **Chiqim**.
  - **Pul oqimi** qatori (manfiy bo'lsa qizil).
  - Ogohlantirishlar: "N ta sotuvda narx yo'q — tushumga qo'shilmadi"; biror qism serverdan kelmasa
    "Yuklanmadi: …" va "Qayta urinish".
  - Har karta bosilsa → **Hisobotlar**.
- **Ishlab chiqarish ›** (sarlavha bosilsa → **Filiallar**): uch katak **Bichildi · Tikildi · Qadoqlandi** —
  tanlangan davrda shu bosqichda qabul qilingan komplekt soni (filiallar qo'shilgan, "Jarayonda" sanalmaydi).
- **Sotuv va ombor**:
  - **Sotildi** — N ta, ostida summa va % o'zgarish → Sotuv tarixi.
  - **Tayyor mahsulot** — N ta (komplekt) → Sotuv tarixi.
  - **Mato ombori** — X kg (metrli mato bo'lsa ostida metr) → Ombor.
- **Oylik, qarz, zakazlar**:
  - **Oylik berilishi kerak** — joriy 15 kunlik davr qoldig'i (ostida davr sanasi) → Oylik.
  - **Mijozlar qarzi** — qizil, agar > 0 → Sotuv tarixi.
  - **Kechikkan zakazlar** — soni (qizil, agar > 0) → Zakazlar.

**Filial tanlanganda**: shu filialning **Pul** (Foyda, Tushum, Chiqim + ro'yxat: Sotilganlar tannarxi,
Xarajatlar, Brak mato; "N ta sotuvda tannarx noma'lum" ogohlantirishi), **Ishlab chiqarish** (3 katak),
**Sotuv va ombor** (Sotildi, shu filial matosi).

**Bos qila oladigan hamma narsa:**
- Pulni ko'rish: foyda, tushum, chiqim, pul oqimi, tannarx, mijozlar qarzi, filial bo'yicha pul.
- Ish yozish (har qanday bo'limga), bugungi va istalgan kungi yozuvlarni ko'rish, tahrirlash, o'chirish, brak.
- Braklar, Zakazlar (yaratish, tugatish, bekor qilish, o'chirish), Ombor (mato: kirim/chiqim, qoldiqni
  tuzatish), Xarajatlar (ko'rish va **bekor qilish**).
- **Sotuvga narx qo'yish** (sotuvchi narxsiz beradi, bos keyin "Sotuv tarixi"da narx qo'yadi).
  Bos o'zi "Sotuvga berish" oynasini ochmaydi.
- **Oylik**: hisoblash ko'rinishi, bonus, jarima, to'lov, davrni yopish/ochish, Excel.
- **Modellar** va **Narxlar** sahifasi (bosqich narxlari, qo'shimcha xizmat, DTF, nastel, tannarx).
- **Xodimlar**: hamma rolni qo'shish, filial qo'shish, parolni tiklash, hamma qurilmadan chiqarish, o'chirish.
- Profil orqali: **Xodimlar ruxsatlari** (boshqaruvchiga qaysi bo'limlar ochiq), **Parollar**.
- **Dollar kursi**ni qo'lda o'zgartirish, **O'zgarishlar tarixi** (audit), **Tahlil**, **Filiallar**.

### 5.2. Admin (Asosiy boshqaruvchi)

**Bosh sahifa** (tepada bugungi sana):
1. **Bosqichlar zanjiri** (6.5-bo'lim) — hamma filial bo'limlari.
2. **Filiallar bo'yicha** kartalar: har filial kartasida bugungi Bichuv / Tikuv / Upakovka alohida;
   karta bosilsa — shu filial bo'limlari hisoboti. (Adminda "Oylik" tugmasi yo'q — server yopiq.)
3. Ro'yxat: **Bugun kiritilgan ish** (ostida "N yozuv · M ta") · **Braklar** · **Xodimlar** · **Tahlil** ·
   **Tarix** ("15 kunlik oylik va hisob") · **Modellar** · **Zakazlar** (faollar soni, kechikkan qizil) ·
   **Mato ombori** (kg) · **Bozorlik** (bugungi jami).

Pastki menyu: Bosh sahifa · Ombor · Bozorlik.

**Admin qila oladi:** ish yozish (hamma filial, bo'lim qo'shishda filial tanlaydi), bugungi/boshqa kungi
yozuvlarni filial filtri bilan ko'rish va tahrirlash, summalarni ko'rish, braklar, xodimlar (faqat
**Ishchi** qo'shadi/tahrirlaydi), modellar (model qo'shish/o'chirish, filial tanlash), zakazlar
(**yaratish, holat, o'chirish**), mato ombori (kirim narxi bilan, **qoldiqni tuzatish**), bozorlik yozish,
tahlil, 15 kunlik tarix.
**Qila olmaydi:** sotuv, oylik to'lash/yopish, narxlar sahifasi (faqat bos), hisobotlar (pul), ruxsatlar,
parollar, audit.

### 5.3. Boshqaruvchi (filial boshlig'i)

**Bosh sahifa:**
1. Filial belgisi (masalan "MINI BOSS filial 2").
2. **Bosqichlar zanjiri** — faqat o'z filiali.
3. Ro'yxat: **Bugun yozganlarim** · **Braklar** · **Xodimlar** · **Tahlil** · **Tarix** · **Modellar** ·
   **Mato ombori** · **Bozorlik**.

Pastki menyu: Bosh sahifa · **Rasmlar** (hamma model rasmlari) · **Zakazlar** (faqat ko'rish;
yangi zakazlar soni qizil belgida, ochilgach "ko'rildi" bo'ladi).

**Boshqaruvchi qila oladi:** o'z filiali bo'limlariga ish yozish (yoki bos ruxsat bergan bo'limlarga),
holat almashtirish, brak, **faqat o'zi yozgan** yozuvni tahrirlash, o'z filiali xodimlarini ko'rish
va **faqat Ishchi** qo'shish/tahrirlash, model qo'shish/tahrirlash (o'chira olmaydi), mato ombori
(kirim narxi bilan), bozorlik, tahlil, 15 kunlik tarix (dona soni).
**Ko'rmaydi:** narx, summa, oylik (mijoz qarori: "narx va oylik kerakmas").

### 5.4. Sotuvchi

**Bosh sahifa:**
1. Katta tugma **"Sotuv yozish"**.
2. **Tayyor mahsulot** — model bo'yicha qoldiq (ostida rang va juftlashmagan qism nomi, o'ngda "N ta").
   Bo'sh bo'lsa "Ombor bo'sh".
3. **Bugun berdim** (N ta → Sotuvlarim) · **Zakazlar** (faollar soni, kechikkan qizil) · **Mijozlar**.
4. **Oyligim**.

Pastki menyu: Bosh sahifa · Sotuvga · Sotuvlarim · Oyligim.

**Sotuvchi qila oladi:** tayyor molni mijozga berish (**narxsiz** — narxni bos qo'yadi), o'z sotuvlarini
ko'rish va tahrirlash (sonini o'zgartirish, mijozni almashtirish, o'chirish), mijoz qo'shish/tahrirlash,
zakazlarni ko'rish, o'z oyligini ko'rish.
Sotuvchining akkauntiga filial biriktirilmagan bo'lsa, sota olmaydi ("Akkauntga filial biriktirilmagan").

### 5.5. Omborchi

**Bosh sahifa:**
1. **Bugungi bozorlik** — katta summa, ostida "N ta xarid · sana vaqt" → Bozorlik.
2. **Kirish va chiqish** — daftardagidek jadval: Sana/Vaqt · Nomi · Soni · Narxi (oxirgi 10 ta;
   bekor qilingani ustidan chizilgan).
3. **Mato ombori** (kg) → Ombor.
4. Pastda katta tugma **"Xarajat yozish"**.

Pastki menyu: Bosh sahifa · Ombor · Bozorlik.

**Omborchi qila oladi:** mato kirimi (narx so'm yoki dollarda), bichuvga berish, brak, qaytdi, yangi mato
ochish, bozorlik/xarajat yozish. Filialga biriktirilmagan omborchi har amalda filialni tanlaydi.
**Qila olmaydi:** mato qoldig'ini tuzatish (faqat bos/admin), xarajatni bekor qilish (faqat bos).

### 5.6. Ishchi (tikuvchi)

Ilovaga amalda kirmaydi. Agar kirsa: bosh sahifada **Bugun — N ta** (katta raqam), **Mening ishim**,
**Oyligim**. "Mening ishim" — o'ziga yozilgan ishlar; "Oyligim" — 6.20-bo'lim.

---

## 6. Ekranlar katalogi

Har ekran: **kim ochadi → nima ko'rinadi → nima kiritiladi → amallar → qoidalar**.

### 6.1. Kirish va PIN — 3.1-bo'limda.

### 6.2. Bos "Asosiy oyna" — 5.1-bo'limda.

### 6.3. Filiallar (bos, ≡ → Ishlab chiqarish → Filiallar)

- Tepada davr (Bugun/Kecha/7 kun/Shu oy, bosh sahifa bilan umumiy).
- **Filiallar bo'yicha ish**: har filial — karta, ichida **Bichuv · Tikuv · Upakovka** katakchalari
  (davrda qabul qilingan komplekt). Izoh: "Raqam — tanlangan davrda shu bosqichda qabul qilingan
  komplekt soni". Karta bosilsa → **Filial sahifasi**.
- **Jarayon (hozir)**: har model — karta; ichida bosqich yorliqlari, masalan
  "Tikuv  Jarayonda 40 · tayyor 120", Bichuvda "Bichilyapti 30". Ishda hech narsa bo'lmasa —
  "Hozir ishda hech narsa yo'q". Jonli yangilanadi.

### 6.4. Filial sahifasi (bos, Filiallar → karta)

Sarlavha — filial nomi. Davr tanlovi, so'ng: **Pul** (foyda, tushum, chiqim, sotilganlar tannarxi,
xarajatlar, brak mato) · **Ishlab chiqarish** (3 katak + **Bo'limlar** ro'yxati — bosilsa o'sha bo'limning
ish yozish oynasi) · **Jarayon (hozir)** · **Sotuv va ombor** · **Xodimlar va oylik**
(faol xodimlar soni → Xodimlar; joriy davrda Hisoblangan, To'langan, Berilishi kerak → Oylik).

### 6.5. Bosqichlar zanjiri (admin va boshqaruvchi bosh sahifasi)

- 2 ustunli rangli plitkalar, zanjir tartibida: **Bichuv** (sarlavhasi "Bichilgan", izoh "Bichilyapti"),
  Averlok, Chok, Raspa, Chistka, Dazmol, Upakovka (+ zanjirdan tashqari bo'limlar Bichuvdan keyin).
- Har plitkada: **katta raqam — hozir "Jarayonda" turgan komplekt** (sanasidan qat'i nazar),
  ostida "Jarayonda" va "**bugun qabul: N**".
- Bo'limi yo'q bosqich — **kulrang "+" plitka**: bosilsa "«Dazmol» bo'limi qo'shilsinmi?" →
  (bos/admin filial tanlaydi) → bo'lim yaratiladi.
- Filialda hali bitta bo'lim ham bo'lmasa — tugma **"Bichuv → Upakovka zanjirini yaratish"**
  (tasdiq: "Bu filialda Bichuv, Averlok, Chok, Raspa, Chistka, Dazmol va Upakovka bo'limlari
  yaratilsinmi?").
- Pastda to'q ko'k panel: **Tayyor mahsulot — N ta**, "qadoqlangan, sotuvga tayyor · bugun +N".
- Plitka bosilsa → shu bo'limning **ishchilar ro'yxati** (6.6). Admin uchun bir xil bosqich bir nechta
  filialda bo'lsa avval filial so'raladi.

### 6.6. Ish yozish (bos, admin, boshqaruvchi)

Uch qadamli oqim, hammasi bitta ekranda (orqaga strelka oldingi qadamga qaytaradi):

**1-qadam — Bo'limlar** (faqat ≡ → "Ish yozish"dan kirilganda):
bo'limlar filial bo'yicha guruhlangan, har bo'lim yonida yashil "Bugun N ta". Pastda
**"Bo'lim qo'shish"**: tayyor nomlar ro'yxati (hali yo'qlari) yoki "Boshqa nom"; bos/admin filial tanlaydi.

**2-qadam — Ishchilar** (bo'lim ichida): har ishchi qatorida ism, ostida yorliqlar
"**Jarayonda N ta**" (to'q sariq) va "**Bugun N ta**" (yashil). Ishchi bosiladi.

**3-qadam — Ishchining ish kuni** (sarlavha — ishchi ismi; o'ng tepada soat belgisi → **Ishchi tarixi**):
- Tepada karta: "Bugun · 13.12.2026 · **N ta**" (bos/adminda yana " · summa so'm").
- Ikki bo'limli almashtirgich: **Jarayonda (N)** / **Qabul qilindi (N)** (Bichuvda
  "Bichilyapti / Bichilgan"). Qabul qilinganlar — oxirgi 15 kun; jarayondagilar — oxirgi 60 kun.
- **Ish kartalari** (bitta karta = bitta model + bitta rang + bitta kun + bitta holat):
  "MODEL: Tuyaqushcha", qismlar "Kofta · Ishton", "Qora · izoh · 13.12", katta son, holat yorlig'i.
  - **Bosish** → pastki oyna: ikki holat tugmasi (joriysi to'la rangda) va **O'chirish**.
    - "Qabul qilindi"ga o'tkazishda: **"Brak bormi?"** → "Brak (dona)" (0 — yo'q). Brak
      yozuvdagi sondan kam bo'lishi shart.
    - "Jarayonda"ga qaytarish / o'chirish keyingi bosqich olgan bo'lsa — to'xtatiladi.
    - O'chirishda tasdiq; bichuv yozuvi o'chsa olingan mato omborga qaytadi.
  - **Qalam** → "Sonini o'zgartirish".
  - **"+"** (faqat jarayondagi kartada) → shu modelga yana qism/rang/son qo'shish (kartaning rangi tanlangan bo'ladi).
  - **Bosib turish** → model formasi (6.10).
  - Navbatdagi (yuborilmagan) yozuv tahrirlanmaydi. Boshqaruvchi boshqa odam yozganini tahrirlay olmaydi
    ("Faqat o'zingiz yozgan bugungi yozuvni o'zgartira olasiz").
- Pastda katta tugma **"Model qo'shish"** → **Modelni tanlang** oynasi: modellar ro'yxati, har biri yonida
  "qoldi N ta" (oldingi bosqichdan kelgan bo'sh qoldiq), bos/adminda "1 dona: X so'm"; bosib turish —
  model tahriri; pastda "Model qo'shish". Model tanlangach → **kiritish oynasi**.

**Kiritish oynasi** (pastdan chiqadi; tartib qat'iy):

| # | Bo'lim | Nima qilinadi |
|---|---|---|
| 1 | Sarlavha | Model nomi; **Bichuvda model rasmi ham** (bichuvchi nima kesayotganini ko'radi) |
| 2 | **Zakaz** (ochiq zakaz bo'lsa) | chiplar "№12 · Mijoz · 20.12" va "Zakazsiz"; eng yaqin muddatlisi oldindan tanlangan |
| 3 | **Qismlar (bir nechtasini tanlash mumkin)** | Kofta, Ishton...; har qism yonida "qoldi N ta"; bosib turish — qismni tahrirlash; "Yangi qism" qo'shish |
| 4 | **Rangi (ixtiyoriy)** | rangli doiralar (bir nechta tanlanadi), yonida qoldiq; "+ Rang qo'shish"; bosib turish — rangni tahrirlash |
| 5 | **Nechta?** | katta son maydoni; ostida tez tugmalar **+10 / +14 / +15** (pachka sanog'i); bir nechta rang tanlansa — har rangga alohida son (bo'sh — umumiy son) va jami; ostida zanjir ma'lumoti: qayerdan nechta kelgan, nechtasi yozilgan, qancha qoldi. Ko'p yozilsa — qizil, saqlash o'chadi |
| 6 | **Olingan mato** (faqat Bichuvda, omborda mato bo'lsa) | mato chiplari "Nomi · 120 kg"; tanlansa "Mato kg" maydoni ("Yetarli emas" xatosi), ostida "1 donaga: 0.120 kg mato" |
| 6a | **Qo'shimcha** (Bichuv, yangi yozuv) | yig'iq bo'lim: qavat soni, 1 qavatdagi dona, mato metr, buklangan eni; taxminiy son (qavat × dona) va farq darhol ko'rinadi |
| 7 | **Nomi yoki izoh (ixtiyoriy)** | matn |
| 8 | **Marker (chizma) rasmi** (Bichuvda) | "Marker rasmini qo'shish" (kamera/galereya), almashtirish, o'chirish |
| — | Pastki tugma | Bichuvda **"Bichilyapti"**, boshqa bo'limlarda **"Jarayonda"**; qism tanlanmagan bo'lsa ustida "Qismni tanlang" |

Saqlashda nima bo'ladi:
- Har tanlangan **qism × rang** uchun alohida yozuv yaratiladi, hammasi **"Jarayonda"**.
- Shu kuni shu ishchida xuddi shu qism + rang + holatli yozuv bo'lsa — yangisi ochilmaydi,
  **eskisining soni oshadi**.
- Bos/admin yozayotganda modelning shu qism+bo'lim uchun narxi yo'q bo'lsa, ilova **"Narx?"** deb
  so'raydi va narxni darhol saqlaydi (bo'sh qoldirsa ham yozuv saqlanadi).
- Bichuvda: tanlangan mato kg ombordan **avtomatik ayriladi** (serverda yozuv bilan bitta amalda);
  bir kesishdagi hamma qism bitta guruh (tannarx uchun).
- Internet yo'q bo'lsa — navbat; marker rasmini keyin qo'shish kerak ("Yozuv navbatda: internet kelgach,
  yozuvni ochib marker rasmini qo'shing").

**Tezkor yo'llar:** `/bichuv`, `/tikuv`, `/upakovka` — o'sha asosiy bo'limning ishchilar ro'yxatini
to'g'ridan-to'g'ri ochadi.

### 6.7. Bugun kiritilgan ish / Bugun yozganlarim (bos, admin, boshqaruvchi)

- Bos va adminda sarlavha **"Bugun kiritilgan ish"**, boshqaruvchida **"Bugun yozganlarim"**.
- Bos/admin uchun: **kun almashtirgich** (‹ oldingi kun | sana — bosilsa kalendar | keyingi kun ›,
  "Bugun"/"Kecha" yoziladi; 2 yil orqagacha) va **filial filtri** (Hammasi / filiallar).
- **Kunlik jami**: "N ta yozuv" va bo'limlar bo'yicha dona (zanjir tartibida, bosqichlar qo'shilmaydi).
- Izoh: "O'zgartirish yoki o'chirish uchun yozuvni bosing".
- Har yozuv: ishchi (avatar + ism), mahsulot "Model · Kofta · Qora · razmer 16", vaqt va
  (bos/adminda) "Yozgan: Ism", o'ngda katta son, **bos/adminda summa**.
- Yozuv bosilsa — menyu: **Sonini o'zgartirish** · **Brak deb belgilash** (faqat qabul qilingan va
  > 1 dona) → "Nechta dona brak?" · **O'chirish** (tasdiq).
  Zanjir qoidalari amal qiladi (ko'paytirish — oldingi bosqich qoldig'igacha, kamaytirish —
  keyingi bosqich olganigacha).

### 6.8. Braklar (bos, admin, boshqaruvchi)

- Almashtirgich: **Tuzatilmagan** / **To'g'irlangan**.
- Tepada katta qizil (yoki yashil) jami: "Tuzatilmagan brak: N ta" / "To'g'irlangan: N ta";
  To'g'irlangan tabida izoh "To'g'irlangan donaga ish haqi yozilmaydi".
- Kartalar: mahsulot nomi, "Bo'lim · kun", ko'k "To'g'irlandi" yorlig'i, o'ngda katta son.
- Tuzatilmagan karta bosilsa → **"Nechta dona to'g'irlandi?"** (brak sonidan oshmaydi) →
  dona o'sha bosqichda yaroqli bo'lib qaytadi.
- Bo'sh bo'lsa — mos xabar. Brak qayerdan qo'shiladi: ish qabulida ("Brak bormi?") yoki
  "Bugun kiritilgan ish" → "Brak deb belgilash".

### 6.9. Ishchi tarixi (Ish yozish → ishchi → soat belgisi)

- Oy bo'yicha (masalan "Dekabr 2026", oylar almashtiriladi).
- Katta raqamlar: **Jami** dona, **Ish kunlari**, **Kuniga o'rtacha**, **Summa** (pul — bos/adminga).
- **Modellar** bo'yicha oy jami: model, dona, narx, summa ("× 5 000 = 120 000").
- Kunma-kun daftar: "Kofta oq 10 + pushti 14 = 24 × 5 000 = 120 000".

### 6.10. Modellar (bos, admin, boshqaruvchi)

- Ro'yxat: rasm (yo'q bo'lsa kulrang belgi), nomi, izoh "Model kodi: 1101 · Filial · 1 dona: X so'm"
  (kod va narx — faqat bosga). Bos/admin uchun filial filtri (Hamma filial / filiallar).
- Pastda **"Model qo'shish"**.
- **Bos** (serverda): model **bosilsa → Narxlar sahifasi** (6.11), **bosib turilsa → model formasi**.
  Boshqalar: bosish ham, bosib turish ham → forma. Yangi model saqlansa bos darhol Narxlar sahifasiga o'tadi.

**Model formasi** (tartib: rasm, kod, nom, filial, tarkib):
- **Model rasmi**: katta "Rasm qo'shish" maydoni yoki "Rasmni almashtirish" (kamera/galereya, 5 MB gacha).
- **Model kodi** (faqat bos), **Model raqami yoki nomi** ("Masalan: 1101 — Tuyaqushcha").
- **Filial** (bos/admin): Hamma filial / filiallar. Boshqaruvchida o'z filiali avtomatik.
- **Komplekt tarkibi** (faqat bos): qism chiplari (Kofta, Ishton...) — narx shu qismlarga bo'linadi.
- **O'chirish** (faqat bos/admin, tasdiq bilan). **Saqlash** pastda.

### 6.11. Model narxlari sahifasi (faqat bos, Modellar → model)

- Sarlavha: "Model nomi · Narxlar". Tepada "Model ma'lumoti" tugmasi (formaga).
- Tarkib tanlanmagan bo'lsa: "Avval model ma'lumotida komplekt tarkibini tanlang".
- **Bosqich narxlari (1 komplekt)**: faqat model filialida bo'limi bor bosqichlar (Bichuv, Averlok,
  Tikuv (chok), Chistka, Dazmol, Upakovka...). Har maydon so'mda; qo'shimcha xizmat bo'lsa ostida
  "Ishchiga: 2 800 so'm". Har bosqich yonida **"⋯" → "+ DTF qo'shish"**: DTF qatori — **Joyi**
  ("Ko'krak, Orqa") va **DTF narxi**, minus tugmasi (tasdiq bilan o'chadi).
- **Qo'shimcha xizmat**: Nomi va Xizmat narxi (har bosqich narxiga qo'shiladi).
- **Nastel (tannarx uchun)**: 1 nastel kg, 1 nastelda dona, Nastel matosi. Izoh: "Bichuv hali yo'q bo'lsa —
  tannarx shu bo'yicha taxminan".
- **Jami karta**: Ish haqi (komplekt) · DTF jami · Mato (komplekt) · **Tannarx (komplekt)** (katta, oltin).
- **Saqlash**. Saqlanmagan o'zgarish bilan orqaga chiqsa — so'raydi. Bosqich narxi o'chirilsa (0) —
  eski narx yopiladi.

### 6.12. Model ma'lumoti ("i")

Model kartasining burchagidagi "i": katta rasm (bichuvchi chizmani taniydi), model kodi,
qo'shimcha xizmat, narxlar yoki "Narxlar hali belgilanmagan".

### 6.13. Rasmlar (boshqaruvchi tabi; bos/admin ham ochadi)

Hamma model rasmlari katakchalarda (telefonda 2, planshetda 3–4 ustun), ostida model nomi.
Bosilsa butun ekranda, barmoq bilan kattalashtiriladi.

### 6.14. Zakazlar (bos, admin — boshqaradi; boshqaruvchi, sotuvchi — ko'radi)

**Ro'yxat:**
- Filtrlar: filial (bos/admin) va holat **Hammasi · Yangi · Jarayonda · Tugadi · Bekor**.
- Karta: model nomi + holat (rangli), mijoz, tayyorlik progress chizig'i, son, muddat
  (o'tgan bo'lsa qizil "Kechikdi"), filial.
- Bosilsa → zakaz sahifasi. Bos/adminda **bosib turish → o'chirish** (tasdiq).
- Pastda **"Yangi zakaz"** (bos/admin). Bo'sh ro'yxatda ham shu tugma.
- Boshqaruvchi ochganda hamma zakaz "ko'rildi" bo'ladi (pastki menyudagi qizil son o'chadi).

**Yangi zakaz formasi:**
- **Filial** (bos va filialsiz admin tanlaydi).
- **Model raqami yoki nomi** — yozilgan nom/kod bo'yicha model topiladi, yo'q bo'lsa **yangisi ochiladi**;
  **Rasm qo'shish** (modelga yuklanadi).
- **Reja soni** — yoki ranglar bo'yicha: rang + son qatorlari ("Rang qo'shish", qator o'chirish);
  unda reja = ranglar yig'indisi.
- **Mijoz nomi** (topiladi yoki yangisi ochiladi), **Muddat** (kalendar), **Izoh**, **Saqlash**.

**Zakaz sahifasi:**
1. Bosh karta: holat, mijoz, tayyorlik halqasi va katta son ("Tayyor N ta" / "Tugadi" / "Qoldi N ta").
2. **Muddat** (kechiksa qizil), **Reja** (N ta), **Sotildi** (N ta), izoh.
3. Model rasmi.
4. **Bosqichlar bo'yicha**: har bo'lim — "tayyor / reja" va progress.
5. **Tarkibi**: har rang (razmer) — tayyor / reja.
6. Ochiq zakazda (bos/admin): **Bekor qilish** va **Tugadi** (tasdiq bilan).

**Zakaz bilan bog'lanish:** ish yozishda (kiritish oynasining "Zakaz" bo'limi), mato bichuvga berishda,
sotuvda (mijozning shu modeldan faol zakazi bo'lsa sotuv avtomatik bog'lanadi).

### 6.15. Sotuvga berish (faqat sotuvchi, "Sotuvga" tabi)

Sarlavha **"Sotuvga berish"**. Raqamlangan qadamlar (tayyor bo'lgani ✓):

1. **Kimga berildi?** — mijoz chiplari; ostida "Yangi mijoz". Mijozning shu modeldan faol zakazi bo'lsa —
   "Zakaz №12 · 20.12" qatori (× — bog'lamaslik).
2. **Tayyor mahsulot** — ketma-ket: **Model** → **Turi** (qism; sukut bo'yicha "Kofta + Ishton" —
   hamma qismdan bir xil son, ya'ni komplekt) → **Rangi** ("Rangsiz" ham bor) → **Razmeri**.
   Tanlov bitta bo'lsa o'zi tanlanadi. Qoldiq **sotuvchining o'z filialidan**.
3. **Nechta?** — katta son; ostida yorliq "Omborda: 50 ta → Qoladi: 30 ta" yoki qizil "Yetarli emas"
   + "Hammasi: N ta" tugmasi.

Pastki panel: yetishmayotgan qadam nomi yoki "N ta", va **Saqlash**. Saqlangach "Saqlandi" xabari
(keyingi sotuv boshlanishi bilan yopiladi). **Narx kiritilmaydi** — uni bos "Sotuv tarixi"da qo'yadi.

### 6.16. Sotuv tarixi / Mening sotuvlarim (bos va sotuvchi)

- Sarlavha: bosda **"Sotuvlar"**, sotuvchida **"Mening sotuvlarim"**.
- Bosda filial filtri (Umumiy / filiallar).
- Kunlar bo'yicha kartalar: sarlavha — kun, o'ngda jami dona (komplektda). Qatorlar: mahsulot va mijoz,
  o'ngda son, **summa va foyda (faqat bos)**. Komplekt sotuvi — bitta qator.
- **Bosib turish** (bos, sotuvchi) → menyu: **Sonini o'zgartirish** (komplektda yo'q — o'chirib qayta
  sotiladi) · **Narxi (1 dona)** / **Komplekt narxi** (faqat bos) · **Mijozni almashtirish** · **O'chirish** (tasdiq).
- Navbatdagi sotuvlar ham qoldiqdan ayrilgan holda ko'rinadi.

### 6.17. Mijozlar (sotuvchi)

Mijozlar ro'yxati, **"Yangi mijoz"** (Mijoz nomi). Bosib turish → **Tahrirlash** (nomini o'zgartirish)
yoki **O'chirish** (tasdiq). Nom takrorlansa server "Bu nom bor" deydi.

### 6.18. Ombor — mato (bos, admin, boshqaruvchi, omborchi)

Tepada tablar: **Mato keldi · Bichuvga · Brak yozish · Qaytdi · Qoldiq**
(keng ekranda "Qoldiq" alohida o'ng panelda doim ko'rinadi).

**Amal formasi** (har tab uchun bir xil tuzilish):
1. **"1. Qaysi mato?"** — chiplar "Nomi · Rangi · 120 kg"; "Mato keldi"da **"Yangi mato"**
   (nomi + rangi ro'yxatdan).
2. **Filial** — bos, admin va filialsiz omborchi tanlaydi; mato filialga bog'langan bo'lsa — o'zgarmas belgi.
   Filialsiz boshqa foydalanuvchida — "Akkauntga filial biriktirilmagan".
3. **"2. Necha kg?"** — miqdor. Chiqimda (Bichuvga, Brak) qoldiqdan oshsa "Yetarli emas",
   aks holda "Qoladi: X kg".
   - "Mato keldi"da ixtiyoriy o'lcham: **Uzunligi (m), Eni (sm), Soni** (izohga yoziladi).
   - "Bichuvga"da ixtiyoriy **Zakaz** tanlovi.
   - Chiqimlarda **Izoh**.
4. **"3. 1 kg narxi:"** (faqat "Mato keldi", bos/admin/boshqaruvchi/omborchi) — **So'm / Dollar**,
   "Narxi (1 dona)" maydoni; dollarda ostida "1 $ = … so'm" va "100 $ = 1 210 000 so'm",
   so'mda "120 kg × 30 000 = 3 600 000 so'm".
5. **Saqlash**.

**Qoldiq ("Omborda bor:")**:
- Har mato: nomi, (filialsiz foydalanuvchida) filiali, katta qoldiq (0 — kulrang, manfiy — qizil),
  ostida harakatlar "Keldi 500 · Bichuvga 300 · Qaytdi 10 · Brak 5".
- **Jami** kg.
- Bos/admin: mato **bosilsa → qoldiqni tuzatish** (haqiqiy sanoq miqdori va "Tuzatish sababi").
- Hammaga: **bosib turish** → nomini o'zgartirish yoki o'chirish (tasdiq).
- "Mato qo'shish".

Formula: **Qoldiq = Keldi + Qaytdi − Bichuvga − Brak ± Tuzatish** (filial bo'yicha).
Bichuvda ish yozilganda tanlangan mato avtomatik "Bichuvga" bo'lib ayriladi.

### 6.19. Bozorlik / Xarajatlar (bos, admin, boshqaruvchi, omborchi)

Sarlavha **"Bozorlik"** (bos menyusida "Xarajatlar").
- Filtrlar: davr **Bugun · Hafta · Shu oy · Shu yil**; filial (bos/admin); tur **Hammasi · Ijara ·
  Svet, gaz, suv · Bozorlik · Boshqa**.
- **Jami sarf** — summa.
- Ro'yxat: nima olindi; ostida "sana · tur · (bekor qilingan) · izoh"; o'ngda summa.
- **Bos**: xato yozilganini **bosib turib bekor qiladi** → "Bekor qilish sababi" (o'chmaydi, kulrang bo'ladi).
- Pastda **"Xarajat yozish"** → forma:
  **Filial** (tanlaydiganlarga) · **Turi** (Ijara/Svet tanlansa nom o'zi yoziladi) · **Nima olindi**
  (ostida tez-tez olinadiganlar chiplari) · **So'm / Dollar** · **To'langan pul** (dollarda so'mga
  o'girib ko'rsatadi) · **Izoh** · **Saqlash**.

### 6.20. Oylik (faqat bos)

- **Davr almashtirgich** ‹ 1–15 dekabr 2026 › (sukut — birinchi ochiq davr).
- Filial filtri (Umumiy / filiallar).
- **Jami karta**: Hisoblangan · To'langan (yashil) · **Berilishi kerak** (katta). Yorliqlar:
  "Davr yopiq", "Narxi qo'yilmagan yozuvlar: N" (qizil).
- Xodimlar qatori (daftardagidek): ism — summa; ostida dona va qoldiq yoki "to'langan".
- Qator bosilsa → pastki oyna:
  - ism; belgilangan oylikli bo'lsa "Belgilangan oylik", aks holda **"Qilgan ishi"** — model/rang bo'yicha
    yoyilma;
  - Ish uchun · Bonus (yashil) · Jarima (qizil) · **Jami to'lanadi** · To'langan · **Berilishi kerak**;
  - tugmalar **Bonus**, **Jarima** (son kiritiladi; yopiq davrda o'chiq);
  - **To'landi** → summa (sukut — qoldiq) → tasdiq "«Ism»: X so'm to'lansinmi?" (to'lov qaytarilmaydi).
- **Excel** fayl yuklash.
- **Davr yopilsin / Davr qayta ochilsin** (tasdiq bilan).

### 6.21. Tarix — 15 kunlik oylik va hisob (bos, admin, boshqaruvchi)

Davr almashtirgich, filial filtri (bos/admin). Dashboard: **Hisoblangan oylik · To'langan oylik ·
Qoldiq (berilmagan)** (pul ko'rmaydiganlarga: "Summa serverda ruxsat ochilgach ko'rinadi; hozir dona soni"),
**Ishchilar** soni, **Jami dona**. Pastda **Ishchilar bo'yicha** ro'yxat.

### 6.22. Oyligim (sotuvchi, ishchi)

Davr (ochiq/yopiq), **Qilgan ishi**, Ish uchun, Bonus, Jarima, Jami to'lanadi, To'langan, Berilishi kerak.

### 6.23. Mening ishim (ishchi)

O'ziga yozilgan ishlar kunlar bo'yicha, dona soni bilan.

### 6.24. Hisobotlar — foyda, tushum, chiqim (faqat bos)

- Davr: **Bugun · Kecha · Aniq sana · 7 kun · Shu oy · Shu yil**; "Aniq sana"da ‹ oldingi kun · sana ·
  keyingi kun ›. Davr bosh sahifa bilan umumiy.
- Katta kartalar: **Foyda**, **Tushum**, **Chiqim** (% oldingi davrga nisbatan). Davrda hech narsa
  bo'lmasa — "Bu davrda sotuv va chiqim yo'q".
- Ogohlantirishlar (sariq): narxsiz sotuvlar, yuklanmagan qismlar.
- **Sotuv**: "Sotildi: N ta", ustunli grafik (yilda oyma-oy, boshqa davrda kunma-kun),
  **Eng ko'p sotilgan modellar**, **Mijozlar**.
- **Chiqim tarkibi**: Mato xarid · Bozorlik · Ish haqi (qilingan ish) · To'langan oylik · jami Chiqim;
  **Mijozlar qarzi (hozirgi holat)**.
- **Kirim-chiqim daftari**: kun bo'yicha "Sotuv: N ta", "Oylik to'lovi" va h.k.
- **Ishlab chiqarish**: bo'limlar bo'yicha (izoh: "Har bosqich alohida sanaladi"), **Boshqaruvchilar
  yozgan** (kim nechta yozuv), **Eng faol ishchilar**.
- **Excel fayllar**: ishlab chiqarish, sotuv, mato.

### 6.25. Tahlil (bos, admin, boshqaruvchi)

- Filial filtri (bos/admin).
- **Faqat bosda** yuqorida pul tahlili: **Xomashyo (mato)** qoldig'i va **Ombordagi mato qiymati**,
  **Ombordagi tayyor mahsulot qiymati**, **Modellar bo'yicha foyda** ("sotildi N").
- **Zanjir halqalari**: "Bichilganga nisbatan, boshidan beri" — har bosqich bichuvga nisbatan necha foiz.
- Bosqich tanlovi va davr **7 / 14 / 30 kun**: **Kunlar bo'yicha** ustunlar (bugungisi to'liq rangda,
  bosilsa kun va son), **Jami**, **Kuniga o'rtacha**, **Eng faol ishchilar**, **Modellar**.
- Hammasi komplektda sanaladi, pul faqat bosga.

### 6.26. Xodimlar (bos, admin, boshqaruvchi)

- Bos/admin uchun filial filtri.
- Tepada rahbarlar (lavozim · filial), keyin **bo'limlar bo'yicha guruhlar** ("Tikuv · filial 2 · 12 ishchi"),
  bo'limsiz ishchilar alohida. **O'chirilgan (bloklangan) xodimlar ro'yxatda ko'rinmaydi**.
- Boshqaruvchi faqat o'z filialini ko'radi va faqat **Ishchi**larni bosib tahrirlay oladi.
- Pastda **"Xodim qo'shish"** → forma:
  1. **F.I.Sh.**, **Telefon** (ilovaga kiradiganlarga majburiy).
  2. **Lavozim**: bos — hamma rol; admin/boshqaruvchi — faqat **Ishchi**.
  3. **Bo'lim** (Ishchi va Asosiy boshqaruvchi uchun; ishchiga majburiy).
  4. **Filial** (Hamma filial / filiallar; bosda "Filial qo'shish"). Filialga biriktirilgan qo'shuvchida —
     o'z filiali avtomatik.
  5. **Belgilangan oylik** (faqat bos/admin ko'radi).
  6. **Parol** (yangi, ilovaga kiradigan xodimga, kamida 8 belgi). Ishchiga telefon/parol kerak emas.
  7. Mavjud xodimda: **Parolni tiklash** va **Hamma qurilmadan chiqarish** (faqat bos), **O'chirish**
     (aslida serverda bloklash; tasdiq bilan).
  8. **Saqlash**.

### 6.27. Xodimlar ruxsatlari (faqat bos, Profil → "Xodimlar ruxsatlari")

Faol boshqaruvchilar ro'yxati. Bosilsa — hamma bo'limlar ro'yxati kalitlar bilan: qaysi bo'limlarga
shu boshqaruvchi ish yoza oladi. **Saqlash**.

### 6.28. Parollar (faqat bos, Profil → "Parollar")

Ilovaga kiradigan hamma xodim (lavozimi bilan). "Xodimni bosing va yangi parol bering" →
"Ism: yangi parol" (kamida 8 belgi). Bosning o'z paroli — eski parol bilan.

### 6.29. O'zgarishlar tarixi (faqat bos)

Kim, nima qildi, qachon (yangilari tepada): "qo'shdi / o'zgartirdi / o'chirdi / tizimga kirdi /
kira olmadi (parol xato) / tizimdan chiqdi / Excelga yukladi / to'lov qildi". Obyekt odam tilida
(Ish yozish, Sotuv, Model, Xodimlar, Zakazlar, Mato, Ishbay narxlar...). Ochilsa **Oldin / Keyin**
"maydon: qiymat" ko'rinishida. Pastda "Yana ko'rsatish".

### 6.30. Dollar kursi (bos, ≡ menyu)

Oynada: "1 $ = 12 100 so'm" va manba (CBU, sana yoki "qo'lda, sana"). Yangi kurs yozilsa — shu kun
hamma uchun o'sha kurs (mato kirimi va xarajatdagi dollar summalari shu bilan so'mga o'giriladi).

### 6.31. Profil (hamma)

Tepada bosh harflar, ism, lavozim. **Ism, Familiya, Telefon** ("Telefonni faqat boshliq o'zgartiradi"),
Saqlash. **Ko'rinish**: Oq / Qora / Qora va tillarang. **Til**: O'zbekcha (kirill) / (lotin).
**Parolni o'zgartirish** (eski + yangi). Bosda: **Xodimlar ruxsatlari**, **Parollar**.
**Yuborilmaganlar** (soni bilan). **Chiqish** (yuborilmagan yozuv bo'lsa ogohlantiradi).

### 6.32. Yuborilmaganlar (ishchidan boshqa hamma)

- Tepada holat: "N ta yozuv", sababi — internet yo'q yoki "N ta yozuvni server qabul qilmadi";
  internet bo'lsa "Internet bor — «Qayta urinish»ni bosing". "Qayta urinish" — hammasini qayta yuborish.
- Har qator: nima ("Sotuv · Qo'shish", "Mato keldi · Qo'shish", "Ish yozuvi · Tahrirlash"...),
  holati yoki serverning rad etish sababi, qachon yozilgani, "…" menyu: **Qayta urinish / O'chirish**.
- Bo'sh bo'lsa: "Hammasi serverga yuborilgan".

---

## 7. Uchidan-uchiga jarayonlar

### 7.1. Matodan sotuvgacha (bitta model misolida)

1. **Omborchi** → Ombor → "Mato keldi": "Futer qora", filial 2, 300 kg, 1 kg = 3 $ → saqlaydi.
   Qoldiq: 300 kg.
2. **Bos** → Modellar → "Model qo'shish": rasm, kod 1101, "Tuyaqushcha", filial 2, tarkib Kofta + Ishton →
   saqlaydi → Narxlar: Bichuv 1 000, Tikuv 3 000, Upakovka 500, qo'shimcha xizmat "Vishivka" 200,
   nastel 1.2 kg / 12 dona → pastda tannarx ko'rinadi → Saqlash.
3. **Boshqaruvchi** (filial 2) → bosh sahifa → **Bichuv** plitkasi → bichuvchi Ali → "Model qo'shish" →
   Tuyaqushcha → qismlar Kofta + Ishton, rang Qora, 100 ta, mato "Futer qora" 12 kg, marker rasmi →
   **"Bichilyapti"**. Natija: 2 yozuv (Kofta 100, Ishton 100), ombordan 12 kg ayrildi.
   Bichuv plitkasida "Bichilyapti 100".
4. Bichib bo'lingach: Ali kartasini bosadi → **"Bichilgan"** → "Brak bormi?" → 0. Endi Tikuvga 100 komplekt keldi.
5. **Tikuv** plitkasi → tikuvchi Vali → model → Kofta + Ishton, Qora, 60 ta → "Jarayonda".
   (Tikuvda shu model/rangdan jami 100 tagacha yozish mumkin, undan ortig'i bloklanadi.)
6. Vali tugatdi → "Qabul qilindi" → "Brak bormi?" → 2. 58 yaroqli keyingi bosqichga o'tdi,
   2 ta Braklarga tushdi. Keyin tuzatilsa — Braklar → "To'g'irlandi".
7. ... Chistka, Dazmol (agar bo'limi bo'lsa) ... **Upakovka** → qabul qilindi → **Tayyor mahsulot**
   +58 komplekt.
8. **Sotuvchi** → "Sotuv yozish" → mijoz "Anvar opa" → Tuyaqushcha · Kofta + Ishton · Qora → 20 →
   Saqlash. Tayyor mahsulot 38 ga tushadi.
9. **Bos** → ≡ → Sotuv tarixi → sotuvni bosib turadi → "Komplekt narxi" → 45 000 → endi tushum va
   foyda hisoblanadi (tannarxdan arzon bo'lsa server rad etadi).
10. 15-sanada **Bos** → Oylik → Ali, Vali... qatori → bonus/jarima → "To'landi" → oxirida "Davr yopilsin".

### 7.2. Zakaz bilan ishlash

Bos/admin → Zakazlar → "Yangi zakaz": model, ranglar bo'yicha reja (Qora 50, Pushti 30), mijoz, muddat →
ish yozishda bu zakaz "Zakaz" bo'limida chiqadi (eng yaqin muddatli oldindan tanlangan) → zakaz sahifasida
"Bosqichlar bo'yicha" progress o'sadi → mijozga sotilganda sotuv zakazga avtomatik bog'lanadi →
bos "Tugadi" bosadi. Muddati o'tgan ochiq zakaz bos bosh sahifasida "Kechikkan zakazlar"da qizil.

### 7.3. Internetsiz yozish

Internet yo'q → ish yozuvi saqlanadi, kartada "Yuborilmagan" → internet kelganda (yoki har 60 soniyada)
avtomatik yuboriladi. Server rad etsa (masalan, qoldiq yetmasa) → bosh sahifada qizil banner →
Yuborilmaganlar → sababni o'qib "Qayta urinish" yoki "O'chirish".

---

## 8. Hisob-kitob qoidalari va formulalar

| Nima | Qoida |
|---|---|
| Komplekt soni | qismlar bo'yicha eng kami (70 Kofta + 50 Ishton = 50) |
| Bosqichga kelgani | oldingi bosqichda "Qabul qilindi" bo'lgan son (filial + model + qism + rang bo'yicha) |
| Bo'sh qoldiq | kelgani − shu bosqichda yozilgani (jarayonda + qabul) |
| Tayyor mahsulot | Upakovkada qabul qilingan − sotilgan (filial bo'yicha) |
| Mato qoldig'i | Keldi + Qaytdi − Bichuvga − Brak ± Tuzatish |
| Ishchi haqi (1 dona) | bosqich narxi + qo'shimcha xizmat narxi (yozuvda muzlatiladi) |
| Yozuv summasi | (yaroqli dona) × narx; brakka pul yo'q |
| Oylik | faqat "Qabul qilindi"; server pulni komplekt to'liq qabul qilinganda hisoblaydi |
| Tannarx (komplekt) | Ish haqi + DTF + Mato |
| Foyda | Tushum − sotilganlar tannarxi − xarajatlar − brak (server) |
| Pul oqimi | haqiqiy pul harakati: tushum − mato xaridi − to'langan oylik − bozorlik (foydaga kirmaydi) |
| % o'zgarish | joriy davr / oldingi xuddi shunday davr |
| Pul | hamma joyda `Decimal`, ko'rsatish "1 140 000 so'm" |
| Sana | Toshkent vaqti; internetsiz yozuv o'z sanasi bilan yuboriladi |

---

## 9. Ruxsatlar matritsasi

✅ — to'liq, 👁 — faqat ko'radi, ◐ — cheklangan, — — yo'q.

| Imkoniyat | Bos | Admin | Boshqaruvchi | Sotuvchi | Omborchi | Ishchi |
|---|---|---|---|---|---|---|
| Pul (foyda, tushum, hisobotlar) | ✅ | — | — | — | — | — |
| Narx / summa ko'rish | ✅ | ✅ | — | — | — | — |
| Ish yozish | ✅ | ✅ (hamma filial) | ◐ o'z filiali / ruxsat bo'limlari | — | — | — |
| Birovning yozuvini tahrirlash | ✅ | ✅ | — (faqat o'ziniki) | — | — | — |
| Bugun kiritilgan ish, boshqa kun | ✅ | ✅ | ◐ faqat bugun | — | — | — |
| Braklar | ✅ | ✅ | ✅ | — | — | — |
| Modellar (qo'shish/tahrir) | ✅ | ✅ | ✅ | — | — | — |
| Model o'chirish, filial tanlash | ✅ | ✅ | — | — | — | — |
| Narxlar sahifasi (tannarx) | ✅ | — | — | — | — | — |
| Zakaz yaratish / holat / o'chirish | ✅ | ✅ | 👁 | 👁 | — | — |
| Sotuvga berish | — | — | — | ✅ | — | — |
| Sotuv tarixi | ✅ (+narx qo'yish) | — | — | ✅ (o'ziniki) | — | — |
| Mijozlar | — | — | — | ✅ | — | — |
| Mato ombori | ✅ | ✅ | ✅ | — | ✅ | — |
| Mato qoldig'ini tuzatish | ✅ | ✅ | — | — | — | — |
| Bozorlik yozish | ✅ | ✅ | ✅ | — | ✅ | — |
| Xarajatni bekor qilish | ✅ | — | — | — | — | — |
| Oylik (to'lash, yopish) | ✅ | — | — | — | — | — |
| 15 kunlik tarix | ✅ | ✅ | ◐ dona | — | — | — |
| O'z oyligi | — | — | — | ✅ | — | ✅ |
| Xodimlar | ✅ hamma rol | ◐ faqat ishchi | ◐ faqat ishchi, o'z filiali | — | — | — |
| Parol tiklash, chiqarish | ✅ | — | — | — | — | — |
| Ruxsatlar, Parollar, Audit | ✅ | — | — | — | — | — |
| Tahlil | ✅ (+pul) | ✅ | ✅ | — | — | — |
| Filiallar sahifasi | ✅ | — | — | — | — | — |
| Dollar kursi o'zgartirish | ✅ | — | — | — | — | — |
| Rasmlar | ✅ | ✅ | ✅ | — | — | — |

Ilovadagi cheklov (`lib/core/router/app_router.dart` → `_access`) faqat qulaylik uchun; haqiqiy himoya —
serverdagi ruxsatlar (403).

---

## 10. Ochiq savollar va ma'lum cheklovlar

Mijozdan javob kutilayotgan savollar (`AUDIT_REJA.md`, 2-bo'lim) — o'zingiz hal qilmang:
1. **To'g'irlangan brakka pul**: qaror "pul yo'q", ekranda ham shunday yozilgan, lekin server hozir
   to'g'irlangan donaga pul hisoblaydi. Qaysi biri to'g'ri?
2. **Sotuvchi akkauntida filial yo'q** → sota olmaydi. Qaysi filialga biriktirilsin?
3. **Admin summani ko'rsinmi?** Talab "kim yozgani va summasi bilan", server summani faqat bosga beradi.
4. Omborchining "Chiqish"i (katalog narxi bo'lsa sotuv bo'lib yoziladi) shunday qolsinmi?

Ma'lum cheklovlar:
- Bo'lim bosqichi **nomidan** aniqlanadi — nom o'zgarsa zanjir uziladi.
- Ishchi ilovaga kirmaydi; uning sahifalari kodda bor, lekin ishlatilmaydi.
- O'tgan sanaga ish yozish oynasi yo'q (faqat internetsiz yozuv o'z sanasi bilan ketadi).
- Avans to'lovi, mijoz qarzini yuritish oynasi yo'q.
- `AUDIT_REJA.md` dagi UI va ma'lumot qatlami auditi (3b, 3c) hali tugallanmagan.

---

## 11. Ekran → fayl xaritasi

| Ekran | Marshrut | Fayl |
|---|---|---|
| Kirish / PIN | `/login`, `/pin`, `/pin-setup` | `features/auth/presentation/login_screen.dart`, `pin_screen.dart` |
| Bosh sahifa (rolga qarab) | `/` | `features/home/presentation/home_screen.dart` |
| Bos asosiy oyna | `/` | `home/presentation/boss_overview.dart` + `boss/overview_money.dart`, `overview_today.dart` |
| Bos ≡ menyu, dollar kursi | — | `home/presentation/boss/boss_drawer.dart` |
| Filiallar, Filial sahifasi | `/filiallar`, `/filiallar/:id` | `home/presentation/boss/branches_screen.dart`, `overview_production.dart` |
| Bosqichlar zanjiri | — | `home/presentation/sections/stage_chain.dart` |
| Admin/boshqaruvchi ro'yxati | — | `sections/manager_section.dart`, `home_rows.dart`, `branch_dashboard.dart` |
| Sotuvchi / Omborchi / Ishchi bosh sahifasi | — | `sections/seller_section.dart`, `storekeeper_section.dart`, `tailor_section.dart` |
| Ish yozish | `/ish-yozish`, `/bosqich/:id`, `/bichuv`, `/tikuv`, `/upakovka` | `ish_yozish/presentation/work_screen.dart`, `work_day_parts.dart`, `model_picker.dart` |
| Kiritish oynasi | — | `ish_yozish/presentation/color_qty_sheet.dart`, `color_qty_sheet_parts.dart` |
| Bugun kiritilgan ish | `/bugun-yozganlarim` | `ish_yozish/presentation/today_entries_screen.dart` |
| Ishchi tarixi | `/ishchi/:id/tarix` | `ish_yozish/presentation/worker_history_screen.dart` |
| Mening ishim | `/men/ish` | `ish_yozish/presentation/my_work_screen.dart` |
| Braklar | `/braklar` | `brak/presentation/defects_screen.dart` |
| Modellar, model formasi | `/modellar` | `catalog/presentation/models_screen.dart`, `edit_sheets.dart`, `model_photo.dart` |
| Model narxlari | `/modellar/:id/narxlar` | `catalog/presentation/model_prices_screen.dart`, `model_prices_editor.dart` |
| Model ma'lumoti "i" | — | `catalog/presentation/model_info_sheet.dart` |
| Rasmlar | `/rasmlar` | `catalog/presentation/photos_screen.dart` |
| Zakazlar, zakaz sahifasi | `/buyurtmalar`, `/buyurtmalar/:id` | `buyurtma/presentation/orders_screen.dart`, `order_detail_screen.dart` |
| Sotuvga berish | `/sotuv` | `sotuv/presentation/sale_screen.dart` |
| Sotuv tarixi | `/sotuvlar` | `sotuv/presentation/sales_screen.dart` |
| Mijozlar | `/mijozlar` | `sotuv/presentation/customers_screen.dart` |
| Ombor (mato) | `/ombor` | `ombor/presentation/fabric_screen.dart` |
| Bozorlik / Xarajatlar | `/xarajatlar` | `xarajat/presentation/expenses_screen.dart` |
| Oylik | `/oylik` | `oylik/presentation/salary_screen.dart` |
| Tarix (15 kunlik) | `/tarix` | `oylik/presentation/history_screen.dart` |
| Oyligim | `/men/oylik` | `oylik/presentation/my_salary_screen.dart` |
| Hisobotlar | `/moliya`, `/hisobotlar` | `moliya/presentation/finance_screen.dart` |
| Tahlil | `/tahlil` | `hisobot/presentation/analytics_screen.dart`, `money_analytics.dart` |
| Xodimlar | `/xodimlar` | `xodimlar/presentation/staff_screen.dart` |
| Ruxsatlar / Parollar | `/ruxsatlar`, `/parollar` | `xodimlar/presentation/permissions_screen.dart`, `passwords_screen.dart` |
| O'zgarishlar tarixi | `/ozgarishlar-tarixi` | `audit/presentation/audit_screen.dart` |
| Profil | `/profil` | `profil/presentation/profile_screen.dart` |
| Yuborilmaganlar | `/yuborilmaganlar` | `sync/presentation/outbox_screen.dart` |
| Pastki menyu, sarlavha | — | `core/widgets/adaptive_scaffold.dart` |
| Rollar, ruxsat bayroqlari | — | `features/auth/domain/user.dart` (`writesWork`, `seesMoney`, `managesOrders`, `picksBranch`) |
| Marshrut ruxsatlari | — | `core/router/app_router.dart` (`_access`) |
| Zanjir mantig'i | — | `ish_yozish/domain/stock_chain.dart` |

Kod bilan ishlovchi uchun qoidalar: `CLAUDE.md` (testlar va APK faqat so'ralganda), UI qoidalari
`docs/UI_QOIDALAR.md`, matnlar faqat `lib/l10n/app_uz_Cyrl.arb` orqali (lotin avtomatik yasaladi).
