# mini BOSS: backend uchun to'liq hujjat

Sana: 2026-12-09, yangilangan 2026-12-11 (0-bo'lim: holatlar jonli server kodi va `/openapi.json` bo'yicha qayta tekshirildi). Bu fayl BACKEND_TALABLAR.md, BACKEND_TALABLARI.md, BACKEND_TOPSHIRIQ.md va BACKEND_RUXSAT.md o'rnini bosadi. O'sha fayllar endi eskirgan.

Hamma faktlar ishchi serverdan olingan:
- kod: `/opt/tizimon`;
- marshrutlar: `app.openapi()` (132 yo'l, 186 amal);
- jadvallar: `app/models` (33 ta);
- alembic head: `a4d7e2b9c130`.

Hujjatda parol va telefon raqamlari yo'q.

**Belgilar:** ✅ serverda bor va ishlaydi · 🟡 qisman bor yoki tekshirish kerak · ❌ yo'q, qilish kerak.

---

## 0. Qisqa xulosa: nima qilish kerak

Server ishlarning katta qismini allaqachon bajaradi:
- holat (jarayonda / qabul qilindi);
- filiallar;
- tannarx va foyda;
- brak;
- komplekt sotuvi;
- ruxsatlar tizimi.

### 0.1. Qolgan ishlar (2026-12-11)

| # | Ish | Nega kerak | Holat | Vaqt |
|---|---|---|---|---|
| 1 | `PUT /modellar/{id}/narxlar` ni komplekt qoidasiga moslash yoki o'chirish | Endpoint bosqich narxini modelning **har bir qismiga to'liq** yozadi (Kofta 3000, Ishton 3000). Bos qarori (2026-12-11): narx **komplekt uchun**, qismlarga bo'linadi. Ilova bu endpointni ishlatmaydi va narxni `POST /ishbay-narxlar` bilan qismlarga bo'lib yozadi. Endpoint chaqirilsa, ishchiga ikki baravar haq yoziladi | ❌ | 1–2 soat |
| 2 | `raspa` bosqichi (`bolimlar.bosqich`) va uni zanjirga kiritish | Kelishilgan zanjir: Bichuv → Averlok → Chok/Tikuv → Raspa → Chistka → Dazmol → Upakovka. Server zanjiri (`services/ish_zanjiri.py`) faqat `bichuv/averlok/dtf/tikuv/chistka/dazmol/upakovka` ni oladi, Raspani tashlab o'tadi. Ilova esa Raspa bo'yicha tekshiradi: ikkala hisob farq qiladi | ❌ | 1 soat |
| 3 | Har filialda bo'limlarning `bosqich` va `tartib` qiymatlarini tekshirish | Server zanjirni `tartib` (teng bo'lsa `id`) bo'yicha quradi. "Кичик омбор" Averlokka birlashtirilgan (2026-12-09 qarori): unga `bosqich = averlok` kerak (`kichik_ombor` emas). Bichuv bo'limlarida `bichuv = 1` bo'lsin: mato chiqimi shunga bog'liq | 🟡 | 30 daqiqa |
| 4 | Omborchiga `GET /ombor/mato-harakatlari` ruxsati (o'z filiali) | Omborchi mato tarixini ko'rmaydi (403, 2026-12-07) | 🟡 tekshirilmagan | 20 daqiqa |
| 5 | Sotuvchidan `model_*`, `rang_*`, `tur_*`, `razmer_*`, `malumotnoma` odatiy ruxsatlarini olib tashlash | Sotuvchi model yaratmasligi kerak | 🟡 tekshirilmagan | 15 daqiqa |
| 6 | Boshqaruvchi o'z filiali ishchilariga avans va oylik to'lovini yozishi | Mijoz talabi (2026-12-08). `POST /oylik/tolovlar` faqat bos uchun edi | 🟡 tekshirilmagan | 2 soat |
| 7 | Komplektga haq faqat hamma qism qabul qilinganda (4.7) | Mijoz bilan kelishilmagan | 🟡 savol | – |
| 8 | Hujjatdan yashirilgan eski yo'llarni o'chirish: `/auth/men*`, `/foydalanuvchilar/{id}/bloklash`, `/faollashtirish`, `/ruxsat-turlari` | Ilova 2026-12-11 dan rasmiy yo'llarni ishlatadi (`/profil*`, `PATCH /foydalanuvchilar/{id}/holat`). Eski ilova versiyalari (≤ 1.0.9) hali ularni chaqiradi: hamma telefon yangilangach o'chirilsin | – keyin | 15 daqiqa |

### 0.2. 2026-12-09 ro'yxatidan bajarilganlar (server kodida tekshirildi)

| Ish | Holat |
|---|---|
| `PUT /sotuvlar/komplekt/{komplekt_uuid}` | ✅ |
| `OMBORDAN_KOP_SOTISH = False` (`routers/sotuvlar.py:50`) | ✅ |
| Zanjir tekshiruvi serverda: kirish va kamaytirish, bo'lim qatorlari qulflanadi, 409 (`services/ish_zanjiri.py`) | ✅ |
| Bichuv yozuvi va mato chiqimi bitta tranzaksiyada (`mato_harakatlari.ish_yozuvi_id`); yozuv o'chirilsa mato o'zi qaytadi. Ilova 2026-12-11 dan alohida `/ombor/bichuvga` yubormaydi (oldin mato ikki marta ayrilardi) | ✅ |
| `qaytdi` harakat turi, `POST /ombor/qaytdi`; ilova ulangan | ✅ |
| Model nomi filial ichida unikal (`uq_modellar_filial_nomi`) | ✅ |
| Mato filial bo'yicha (`matolar.filial_id` majburiy, `uq_matolar_filial_nomi`); ilova `filial_id` yuboradi, nomga "[N]" yozmaydi | ✅ |
| `PUT /ish-yozuvlari/{id}` `tur_id`, `rang_id`, `razmer_id` ni qabul qiladi; ilova qism/rang o'zgarishida bitta PUT yuboradi | ✅ |
| O'z telefonini o'zgartirish: `PUT /profil` `telefon` qabul qiladi | ✅ |
| `GET /ombor/mato-harakatlari` da `offset` | ✅ |
| Swagger ochiq: `/docs`, `/openapi.json` (142 yo'l, 203 amal); repodagi `docs/openapi.json` yangilandi | ✅ |

---|---|---|---|---|
| 1 | `PUT /sotuvlar/komplekt/{komplekt_uuid}` qo'shish | Ilova komplekt narxini shu yo'l bilan o'zgartiradi, serverda esa faqat `POST` bor. Hozir 404 qaytadi | ❌ | 1 soat |
| 2 | `OMBORDAN_KOP_SOTISH = False` qilib, xizmatni qayta ishga tushirish | Hozir `True`: ombordagidan ko'p sotish mumkin, qoldiq minusga tushadi. Bos bunga qarshi | ❌ | 10 daqiqa |
| 3 | Zanjir tekshiruvi serverda (4.1, 4.2-qoida) | Ortiqcha yozish faqat telefonda tekshiriladi. Ikki kishi bir vaqtda yoki internetsiz yozsa, tekshiruv o'tib ketadi | ❌ | 5 soat |
| 4 | Bichuv yozuvi va mato chiqimini bitta tranzaksiyaga birlashtirish (4.4-qoida) | Hozir ilova ikkita alohida so'rov yuboradi. Biri o'tib, ikkinchisi o'tmasa, balans buziladi | ❌ | 3 soat |
| 5 | `qaytdi` harakat turi (mato omborga qaytdi) | Ilova qaytishni hozir `kirim` sifatida, izohda "Қайтди" deb yozadi. Bu narxsiz kirim bo'lib, kirim hisobotini buzadi | ❌ | 1.5 soat |
| 6 | Omborchiga `GET /ombor/mato-harakatlari` ruxsati (o'z filiali) | Omborchi mato tarixini ko'rmaydi (403) | ❌ | 20 daqiqa |
| 7 | Sotuvchidan `model_*`, `rang_*`, `tur_*`, `razmer_*`, `malumotnoma` odatiy ruxsatlarini olib tashlash | Sotuvchi model yaratmasligi kerak | ❌ | 15 daqiqa |
| 8 | Boshqaruvchi o'z filiali ishchilariga avans va oylik to'lovini yozishi | Mijoz talabi (2026-12-08). Hozir `POST /oylik/tolovlar` faqat bos uchun | ❌ | 2 soat |
| 9 | Model nomi filial ichida unikal bo'lishi: `UNIQUE(filial_id, nomi)` | Hozir nom butun bazada unikal. 2 ta filial bir xil nomli model ocha olmaydi | ❌ | 1 soat |
| 10 | Modelning har bosqichdagi narxi: bitta endpoint (4.6-qoida) | Model formasida narxlar bir joyda kiritiladi | 🟡 | 3 soat |
| 11 | "Kichik ombor" uchun `bosqich` qiymati (`kichik_ombor`) | Hozir uchala filialda u `boshqa` bo'lib turibdi | ❌ | 30 daqiqa |
| 12 | Komplekt ish haqi qoidasini tasdiqlash (4.7-qoida, 9-bo'limdagi savol) | Hozir haq har qismga alohida yoziladi | 🟡 | savol |
| 13 | `PUT /auth/men` `telefon` qabul qilsin | Foydalanuvchi o'z raqamini o'zgartirishi uchun | ❌ | 1 soat |
| 14 | Mato filial bo'yicha (4.5-qoida) | Mato nomi butun bazada unikal; qoldiq esa filial bo'yicha | 🟡 | savol |

Jami: ~19 soat, ya'ni taxminan 2.5 ish kuni. 1, 2, 6 va 7-bandlar 2 soat ichida bitadi va eng ko'p foyda beradi.

---

## 1. Biznes jarayoni

Sex bolalar kiyimi tikadi: dvoyka (2 qism) va troyka (3 qism, masalan Kofta + Ishton + Kostyum). 3 ta filial bor. Har filialda bir xil zanjir:

```
Mato ombori → Bichuv → [Averlok] → [DTF] → Tikuv → (Kichik ombor) → Chistka → Dazmol → Upakovka → Tayyor ombor → Sotuv
```

- Kvadrat qavsdagi bosqichlar ixtiyoriy. Model ulardan o'tmasligi ham mumkin: `modellar.dtf_yoqilgan` yoki shu bosqich bo'yicha yozuv yo'qligi bilan aniqlanadi.
- **Kichik ombor** zanjirning bosqichi emas, chetdagi joy. Tikuvdan qabul qilinib, darhol Chistkaga o'tmagan mol shu yerda turadi. Chistka baribir Tikuvdan oladi.
- **Upakovka** yakuniy bosqich (`bolimlar.yakuniy_bosqich = 1`). U yerda qabul qilingan dona tayyor omborga o'tadi.
- **Komplekt soni** = modelning qismlari bo'yicha **eng kam** son. Misol: bichuvda 70 Kofta va 50 Ishton chiqdi, demak 50 komplekt.
- Har bosqichda ish ikki holatdan o'tadi:
  - **Jarayonda**: ish ishchiga berildi.
  - **Qabul qilindi**: sanab olindi.

  Oylik, keyingi bosqich qoldig'i va tayyor ombor faqat "Qabul qilindi" bo'yicha hisoblanadi.
- **Brak** qabulda belgilanadi (`brak_soni`). Tuzatilgan brak o'sha bosqichga yaroqli dona bo'lib qaytadi. Tuzatish uchun ish haqi to'lanmaydi.

### Rollar (`foydalanuvchilar.rol`)

| Rol | Kim | Ilovaga kiradimi | Filial |
|---|---|---|---|
| `bos` | Sex egasi: hamma narsa, pul, hisobotlar | ha | hammasi |
| `admin` | Asosiy boshqaruvchi: hamma filial, ish, ombor, zakaz | ha | hammasi, yozishda tanlaydi |
| `boshqaruvchi` | Filial boshqaruvchisi: ish yozadi, model, xodim, oylik | ha | faqat o'ziniki |
| `sotuvchi` | Tayyor mahsulotni sotadi | ha | o'ziniki |
| `omborchi` | Mato kirimi, bozorlik xarajatlari | ha | o'ziniki; filiali bo'lmasa, yozishda tanlaydi |
| `tikuvchi` | Ishchi. Unga ish yoziladi va oylik hisoblanadi | **yo'q** | o'ziniki |

Bazadagi joriy holat (2026-12-09):

| | 1-filial | 2-filial | 3-filial | Filialsiz |
|---|---|---|---|---|
| boshqaruvchi | **0** ❌ | 2 | 1 | – |
| tikuvchi | 13 | 8 | 1 | – |
| sotuvchi | – | – | – | 1 🟡 |
| omborchi | – | – | – | 1 🟡 |

- 1-filialga boshqaruvchi kerak.
- Sotuvchiga filial berilishi kerak. Ilova filialsiz sotuvchiga sotish oynasida filial tanlatadi, lekin bu noqulay.

---

## 2. Rollar va ruxsatlar

Serverdagi tizim (`app/utils/ruxsatlar.py`): har ruxsatning rolga qarab odatiy qiymati bor. Bos istalgan xodimga ruxsatni alohida yoqib yoki o'chirib qo'ya oladi (`foydalanuvchilar.ruxsatlar` JSON). Bu tizim yaxshi, o'zgartirilmasin.

### 2.1. Ruxsat kalitlarining kerakli odatiy qiymatlari

| Kalit | bos | admin | boshqaruvchi | sotuvchi | omborchi | O'zgartirish |
|---|---|---|---|---|---|---|
| `ish_berish` | ✅ | ✅ | ✅ | – | – | – |
| `mato_ombori` | ✅ | ✅ | ✅ | – | ✅ | – |
| `ombor_xarid` | ✅ | ✅ | – | – | ✅ | – |
| `asosiy_ombor` | ✅ | ✅ | – | – | ✅ | – |
| `sotish` | ✅ | ✅ | ✅ | ✅ | – | – |
| `mijoz_ochirish` | ✅ | – | – | ✅ | – | – |
| `zakazlar` | ✅ | ✅ | ✅ | ✅ | – | – |
| `rasmlar` | ✅ | ✅ | ✅ | – | – | – |
| `xodimlar` | ✅ | ✅ | – | – | – | 🟡 boshqaruvchiga ham kerak, faqat o'z filiali tikuvchilari uchun (ilovada boshqaruvchi xodim qo'shadi) |
| `model_qoshish`, `model_*`, `rang_*`, `tur_*`, `razmer_*`, `malumotnoma` | ✅ | ✅ | ✅ | **–** ❌ | – | Sotuvchidan olib tashlansin |
| `model_rasm_*` | ✅ | ✅ | ✅ | – | – | – |

Qo'shimcha qoida: boshqa filialning modelini **o'chirish** va umumiy rang yoki tur **nomini o'zgartirish** faqat bos va admin uchun. Rang va tur hamma filialga umumiy. Ilova buni hozir o'zi cheklaydi; server ham tekshirsin.

### 2.2. Endpoint ruxsatlari: o'zgarishi kerak bo'lganlar

Qolgan hamma endpoint ruxsatlari to'g'ri (to'liq ro'yxat 5-bo'limda).

| Endpoint | Hozir | Kerak |
|---|---|---|
| `GET /ombor/mato-harakatlari` | bos, admin, boshqaruvchi | + `mato_ombori` ruxsati borlar (omborchi), o'z filiali bo'yicha |
| `POST /oylik/tolovlar`, `DELETE /oylik/tolovlar/{id}` | bos | + boshqaruvchi: faqat o'z filiali ishchilari, faqat ochiq davr |
| `POST /oylik/davrlar/{id}/xodimlar` | bos | + boshqaruvchi: o'z filiali |
| `GET /oylik/davrlar/{id}` (boshqaruvchi) | ruxsat bor | 🟡 Tekshirilsin: javobda faqat o'z filiali ishchilari bo'lsin |
| `PUT /ishbay-narxlar/{id}` | bos | + admin, boshqaruvchi (o'z filiali bo'limlari) |
| `POST /foydalanuvchilar` (boshqaruvchi) | 🟡 | Boshqaruvchi faqat `tikuvchi` va faqat o'z filialiga qo'sha olsin |

### 2.3. Filial doirasi (hamma endpointlar uchun)

- Filialli foydalanuvchi faqat o'z filialini ko'radi va yozadi. Server buni `filial_doirasi` va `yozish_filiali` bilan tekshiradi ✅.
- Bos va admin o'qishda `filial_id` filtrini beradi. Yozishda `filial_id` majburiy.
- Filialsiz omborchi va sotuvchi yozishda `filial_id` ni o'zi beradi, ilova filialni tanlatadi. Server buni qabul qilishi kerak 🟡 (tekshirilsin).

---

## 3. Ma'lumotlar modeli

Faqat ilova uchun muhim maydonlar ko'rsatilgan. **Yangi** belgisi qo'yilgani: qo'shish kerak.

### 3.1. `filiallar` ✅
`id, nomi (unique), manzil, faol`.

### 3.2. `bolimlar` 🟡
`id, filial_id, nomi, bosqich, tartib, yakuniy_bosqich, faol, rasmli, bichuv`. `UNIQUE(filial_id, nomi)`.

- `bosqich` hozir quyidagi qiymatlardan birini oladi: `bichuv|averlok|dtf|tikuv|chistka|dazmol|upakovka|boshqa`.
- **Yangi qiymat:** `kichik_ombor`. Uchala filialdagi "Кичик омбор" bo'limiga shu qiymat qo'yilsin.
- Ilova hozir bosqichni bo'lim **nomidan** aniqlaydi. Keyingi versiyada `bosqich` maydoniga o'tadi. Shuning uchun har bo'limning `bosqich` qiymati to'g'ri bo'lishi shart. Hozir to'g'ri, faqat Kichik ombor `boshqa` bo'lib turibdi.
- `tartib` zanjir bo'yicha bo'lsin: 1 Bichuv, 2 Averlok, 3 DTF, 4 Tikuv, 5 Kichik ombor, 6 Chistka, 7 Dazmol, 8 Upakovka.

### 3.3. `foydalanuvchilar` ✅
`id, fio, ism, familiya, telefon (unique, +998XXXXXXXXX), parol_hash, rol, filial_id, bolim_id, belgilangan_oylik, faol, ruxsatlar (JSON)`.
- Tikuvchida telefon va parol yo'q (`CHECK login_majburiy`).
- `boshqaruvchi_bolimlari`: boshqaruvchi qaysi bo'limlarga yoza oladi.

### 3.4. Katalog ✅
- `mahsulot_turlari` (qismlar: Kofta, Ishton...), `ranglar` (`hex_kod`), `razmerlar` (`tartib`). Hammasi umumiy, `nomi` unique.
- `modellar`: `id, nomi, model_code (unique), tarkib (JSON: tur_id ro'yxati — komplekt qaysi qismlardan iborat), tavsif, rasm, filial_id, dtf_yoqilgan, qoshimcha_xizmat_nomi, qoshimcha_xizmat_narxi, nastel_kg, nastel_dona, nastel_mato_id, faol`.
  - ❌ `nomi` hozir butun bazada unikal. Kerak: `UNIQUE(filial_id, nomi)`.
  - Takror nomga server **409** qaytarsin, matni "Бу ном бор". Ilova shu matnni ko'rsatadi.

### 3.5. `ishbay_narxlar` ✅
`model_id, tur_id, bolim_id, narx, amal_boshi, amal_oxiri`.
- Yangi narx qo'shilganda eskisi avtomatik yopiladi.
- Eski yozuvlar o'zgarmaydi: yozuvda `narx` saqlanadi.

### 3.6. `ish_yozuvlari` (asosiy jadval) ✅
| Maydon | Ma'nosi |
|---|---|
| `uuid` | Ilova yaratadi. Bir xil uuid ikki marta kelsa, ikkinchi yozuv yaratilmaydi |
| `sana, ishchi_id, bolim_id, buyurtma_id?, model_id, tur_id, rang_id?, razmer_id?` | Kim, qayerda va nima qildi |
| `soni` | Yaroqli dona (ish haqi va keyingi bosqich uchun) |
| `holat` | `jarayonda` yoki `qabul_qilindi` |
| `brak_soni, tuzatilgan_soni, tuzatilgan_sana` | Qabulda chiqqan brak va uning tuzatilgani |
| `narx` | Yozilgan kundagi ishbay narx (muzlatilgan) |
| `qoshimcha_xizmat_narxi_snapshot` | Modelning qo'shimcha xizmat narxi (muzlatilgan) |
| `summa` | `(soni − tuzatilgan_soni) × narx` (hisoblanadigan ustun) |
| `mato_id, mato_kg, mato_metr, mato_eni, qavat_soni, qavatdagi_dona, marker_rasm, kesish_uuid` | Faqat bichuv uchun |
| `izoh, yozgan_id, ochirilgan` | `ochirilgan`: yumshoq o'chirish |

Ilova bilan moslik:
- Ilova `holat` va `mato_id` ni yuboradi ✅.
- Eski ilova versiyalari izohga `[J]` va `[M:id:kg]` belgilarini yozardi. Server ularni o'qiydi ✅. Bu moslik saqlansin.

### 3.7. `ish_topshiriqlari` 🟡
- Serverda to'liq "topshiriq → bajardi → qabul" oqimi bor, lekin ilova uni **ishlatmaydi**.
- Ilova bir xil oqimni `ish_yozuvlari.holat` orqali yuritadi.
- Ikkita parallel yo'l bo'lmasligi kerak. Shuning uchun `ish_yozuvlari.holat` asosiy yo'l bo'ladi (savol 9.1).

### 3.8. Mato
- `matolar` ✅: `id, nomi (unique), olchov (kg|metr), rang_id, min_qoldiq, rasm, faol`.
- `mato_harakatlari` ✅: `mato_id, filial_id, harakat_turi, miqdor, narx, valyuta, kurs, narx_asl, jami_summa, yetkazuvchi_id, rang_id, buyurtma_id, sana, yaratgan_id, izoh`.
  - `harakat_turi` hozir: `kirim|bichuvga|brak|tuzatish`.
  - **Yangi qiymatlar:**
    - `qaytdi` ✅: bichuvdan omborga qaytgan mato (+);
    - ixtiyoriy `ish_yozuvi_id`: bichuv yozuviga bog'lash (4.4-qoida).
- `yetkazib_beruvchilar` ✅.

### 3.9. Sotuv va ombor ✅
- `sotuvlar`: `uuid, sana, filial_id, model_id, tur_id, rang_id, razmer_id, soni, mijoz_id, buyurtma_id, narx, sold_price, cost_price_snapshot, jami_summa, bergan_id, izoh, komplekt_uuid`.
- `mijozlar`, `mijoz_qarzlari` (`qarz` +, `tolov` −).
- `asosiy_ombor_*`: tayyor mahsulotning qo'lda kiritiladigan katalogi va kirimi. Ilova hozir ishlatmaydi.

### 3.10. Pul ✅
- `oylik_davrlari`: 1–15 va 16–oy oxiri; `ochiq|yopiq`.
- `oylik_hisoblari`: `ishbay|belgilangan`, bonus, jarima.
- `oylik_tolovlari`: `avans|oylik`, `naqd|karta`.
- `ombor_yozuvlari`: omborchi kirim, chiqim, xarajat.
- `kassa_yozuvlari`: bos kassasi.
- `kurslar`: USD kursi; cbu.uz dan kuniga bir marta olinadi, bos qo'lda o'zgartira oladi.

### 3.11. Boshqa ✅
`buyurtmalar` (+ `buyurtma_tarkibi`, `buyurtma_korishlar`), `ish_rasmlari`, `audit_jurnali`, `kirish_sessiyalari`.

---

## 4. Mantiq qoidalari

Har qoida uchun berilgan: formula, misol va xato kodi. Xato matni **kirill o'zbekcha**: ilova uni foydalanuvchiga o'zgartirmasdan ko'rsatadi.

### 4.1. Zanjir qoldig'i va ortiqcha yozish bloki ✅ (Raspa yo'q: 0.1-bo'lim, 2-band)

**Bosqichga kelgani** = oldingi bosqichda `qabul_qilindi` bo'lgan `soni` yig'indisi. Kalit: filial, model, qism (`tur_id`), rang.

**Bosqichda bo'sh qolgani** = kelgani − shu bosqichda yozilgani (`jarayonda` + `qabul_qilindi`).

- Oldingi bosqich – zanjirda shu filialda bo'limi bor yoki shu model bo'yicha yozuvi bor eng yaqin bosqich. Ixtiyoriy bosqichlar (Averlok, DTF) o'tkazib yuboriladi.
- Kichik ombor hisobga kirmaydi: Chistka Tikuvdan oladi.
- Bichuvning oldingi bosqichi yo'q, unga cheklov qo'yilmaydi.

Qoida: `POST /ish-yozuvlari` va `PUT` (son oshganda), agar `soni > bo'sh qolgani` bo'lsa → **409** "Олдинги бўлимдан фақат N та келган".

Misol: Bichuvda Kofta, Qizil, 100 ta qabul qilindi. Tikuvda 70 ta yozilgan. Yangi 40 ta yozilsa → 409 "Олдинги бўлимдан фақат 30 та келган".

- Tekshiruv tranzaksiya ichida, qulf bilan bajarilsin (`SELECT ... FOR UPDATE`). Shunda ikki kishi bir vaqtda yozganda ham o'tib ketmaydi.
- Bu hisob `GET /hisobotlar/zanjir` da allaqachon bor ✅. O'sha funksiyani qayta ishlatish kifoya.

### 4.2. Kamaytirish, o'chirish va holatni qaytarish bloki ✅

**Keyingi bosqich olgani** = keyingi bosqichdagi yozuvlar yig'indisi, shu kalit bo'yicha.

Quyidagi amallar oldingi bosqich qabul qilganini keyingi bosqich olganidan pastga tushirsa → **409** "Кейинги бўлим бундан N тасини олган: ундан кам қилиб бўлмайди":
- yozuvni kamaytirish (`PUT soni`);
- o'chirish (`DELETE`);
- `qabul_qilindi` → `jarayonda` ga qaytarish.

Misol: Bichuv 100 ta qabul qildi, Tikuv 80 tasini oldi. Bichuv yozuvini 60 ga tushirib bo'lmaydi. 80 gacha mumkin.

### 4.3. Komplekt = eng kam qism ✅ (hisobotlarda) / 🟡 (zanjirda)

`komplekt soni = min(qism bo'yicha qabul qilingan son)` modeldagi `tarkib` qismlari bo'yicha.

- Qismlar turli kunlarda yozilishi mumkin. Ular yig'indi sifatida bir marta sanaladi.
- `/hisobotlar/jarayon` buni komplektda hisoblaydi ✅.
- `/hisobotlar/zanjir` va bosh sahifa ham komplektda bersin 🟡: qism bo'yicha ham, komplekt bo'yicha ham maydon kerak.

### 4.4. Bichuv va mato bitta amalda ✅

Bichuv yozuvi `mato_id` va `mato_kg` bilan kelganda, server **o'sha tranzaksiyada** `mato_harakatlari` ga yozadi: `bichuvga`, `miqdor = mato_kg`, `ish_yozuvi_id`.

| Amal | Server nima qiladi |
|---|---|
| Bichuv yozuvi yaratildi | `bichuvga` harakati yaratiladi |
| Yozuvning `mato_kg` i o'zgardi | Harakat miqdori yangilanadi |
| Yozuv o'chirildi | Harakat bekor qilinadi, mato qoldiqqa qaytadi |

Qoldiq yetmasa → **409** "Омборда етарли эмас: X кг бор".

**Ilova bilan kelishuv:** hozir ilova ikkita alohida so'rov yuboradi: `/ombor/bichuvga` va o'chirilganda izohi "Қайтди" bo'lgan `/ombor/mato-kirim`. Server 4.4-qoidani bajara boshlasa, mato ikki marta ayiriladi. Shuning uchun:
1. Server `IshYozuviOut` javobiga `mato_harakati_id` qo'shadi.
2. Ilova bu maydon bor bo'lsa, alohida so'rov yubormaydi.

Ikkalasi bir vaqtda chiqariladi. Ilovadagi o'zgarish 30 daqiqalik ish.

### 4.5. Mato balansi ✅

```
Qoldiq   = Kirim + Qaytdi − Bichuvga − Brak ± Tuzatish   (filial bo'yicha)
Berilgan = Bichilgan + Qaytgan + Chiqindi
```

- `/ombor/mato-qoldigi` javobiga `qaytdi` ustuni qo'shilsin.
- Mato nomi hozir butun bazada unikal, qoldiq esa filial bo'yicha (`mato_harakatlari.filial_id`) ✅. Ilova mato ro'yxatini filial bo'yicha ko'rsatadi.
- Savol 9.3: har filialning o'z mato katalogi bo'ladimi?

### 4.6. Narx: bosqich narxi + qo'shimcha xizmat 🟡

Mijoz talabi:
- Narx **1 komplekt** uchun, har **bosqich** bo'yicha beriladi.
- Qo'shimcha xizmat narxi **har bosqich narxiga to'liq qo'shiladi** (A variant, tasdiqlangan).

```
ish haqi (1 dona, bosqich B) = bosqich_narxi[B] + modellar.qoshimcha_xizmat_narxi
```

Misol: Tikuv 3 000 so'm, qo'shimcha xizmat 200 so'm → Tikuvdagi yozuv narxi 3 200 so'm.

Hozir server narxni `ishbay_narxlar(model_id, tur_id, bolim_id)` da saqlaydi: qism va bo'lim bo'yicha. Model formasi uchun bitta endpoint kerak:

```
PUT /modellar/{id}/narxlar
{ "amal_boshi": "2026-12-10",
  "bosqichlar": [ {"bosqich": "bichuv", "narx": "800"}, {"bosqich": "tikuv", "narx": "3000"}, ... ],
  "qoshimcha_xizmat_nomi": "Принт", "qoshimcha_xizmat_narxi": "200" }
```

- Server bu so'rovni `ishbay_narxlar` qatorlariga yoyadi: model filialidagi (`filial_id` bo'sh bo'lsa, hamma filialdagi) shu bosqichli har bo'lim × `tarkib` dagi har qism.
- `GET /modellar/{id}/narxlar` xuddi shu shaklda qaytarsin.
- Komplekt narxi qismlarga qanday bo'linadi: savol 9.2.

### 4.7. Oylik ✅ / 🟡

- Faqat `holat = qabul_qilindi` yozuvlar hisoblanadi ✅ (`services/oylik.py`).
- Brak donaga haq yo'q: `soni` faqat yaroqli dona. Tuzatilgan brakka ham haq yo'q: `summa` dan `tuzatilgan_soni` ayiriladi ✅.
- Yopilgan davrda yozuvlarni hech kim o'zgartira olmaydi ✅.
- 🟡 Mijoz talabi: komplektga haq faqat **hamma qism qabul qilinganda** to'lanadi. Hozir har qism alohida to'lanadi. Savol 9.2.

### 4.8. Brak ✅
- `POST /ish-yozuvlari/{id}/brak`: faqat `qabul_qilindi` yozuvdan.
- `POST /ish-yozuvlari/{id}/tuzatildi`: `tuzatilgan_soni ≤ brak_soni`.
- `GET /ish-yozuvlari?brak=true`: Braklar bo'limi uchun.

### 4.9. Sotuv ✅ / ❌
- Tayyor ombor qoldig'i = yakuniy bosqichda `qabul_qilindi` bo'lgan son − sotilgan son, filial bo'yicha ✅.
- ✅ (2026-12-11) Ombordagidan ko'p sotish taqiqlangan. `routers/sotuvlar.py:50` da `OMBORDAN_KOP_SOTISH = False` qilib, xizmatni qayta ishga tushirish kerak. 14-qatordagi izoh ham teskari yozilgan, uni ham tuzatish kerak.
- Komplekt sotuvi: `POST /sotuvlar/komplekt` ✅. Bitta `komplekt_uuid` ostida qismlar soni bo'yicha qatorlar yaratiladi. Narx qismlarga tannarx ulushi bo'yicha bo'linadi. Narx tannarxdan past bo'lsa → 400.
- ❌ `PUT /sotuvlar/komplekt/{komplekt_uuid}` `{komplekt_narx}`: ilova narxni shu yo'l bilan o'zgartiradi. Hamma qism narxi qayta bo'linadi.
- Ilova `GET /sotuvlar` ni sahifalab o'qiydi (`limit=1000`, `gacha`) ✅.

### 4.10. Tannarx va foyda ✅
Hisob `services/tannarx.py` da, faqat bos ko'radi.

```
material = Σ(kg × o'rtacha kg narxi) ÷ bichilgan dona
ish haqi = bosqichdagi haqiqiy o'rtacha (bo'lmasa, belgilangan narx)
foyda    = tushum − sotuv tannarxi − xarajat − mato braki − dona braki
```

`qaytdi` harakati qo'shilgach (4.5), qaytgan mato bichilgan matoga kirmasin.

### 4.11. Nom takrori ✅
`nomi` unique: model, rang, tur, razmer, mato, mijoz, yetkazib beruvchi, filial. Takror nom → **409** "Бу ном бор". Model uchun bu qoida filial ichida ishlasin (3.4).

### 4.12. Offline va idempotentlik ✅
- Ilova internetsiz amallarni navbatga yozadi. Har amalda `uuid` bor. `POST /sync/push` har amal uchun `AmalNatija {id, holat, status_code, javob, sabab}` qaytaradi ✅.
- Bir xil `uuid` qayta kelsa, ikkinchi yozuv yaratilmaydi ✅.
- Rad etilgan amalda `sabab` foydalanuvchiga tushunarli kirill matn bo'lsin.
- `PUT` ziddiyati: boshqa odam o'zgartirgan bo'lsa → 409 "Бу ёзувни бошқа одам ўзгартирди" ✅.

---

## 5. Endpointlar

**Ilova** ustuni: ✅ ilova ishlatadi; – ishlatmaydi. Ilova ishlatmaydigan endpointlar o'chirilmasin.

| Guruh | Endpoint | Kim | Ilova | Holat |
|---|---|---|---|---|
| Auth | `POST /auth/kirish`, `/auth/yangilash`, `/auth/chiqish` | hamma | ✅ | ✅ |
| | `GET/PUT /auth/men`, `PUT /auth/men/parol`, `GET /auth/men/sessiyalar` | login | ✅ | ❌ `PUT /auth/men` da `telefon` yo'q |
| Filial | `GET /filiallar` | login | ✅ | ✅ |
| | `POST/PUT/DELETE /filiallar/{id}` | bos | – | ✅ |
| Bo'lim | `GET /bolimlar`, `/bolimlar/{id}/ishchilar` | bos, admin, boshqaruvchi, `ish_berish` | ✅ | ✅ |
| | `POST/PUT /bolimlar` | bos, admin, boshqaruvchi | ✅ | ✅ |
| | `DELETE /bolimlar/{id}` | bos | ✅ | ✅ |
| Xodim | `GET/POST/PUT /foydalanuvchilar…`, `/parol`, `/bloklash`, `/chiqarish`, `/bolimlar`, `/rasm` | bos, admin, `xodimlar` | ✅ | 🟡 2.2-bo'lim |
| | `PUT /foydalanuvchilar/{id}/ruxsatlar`, `GET /ruxsat-turlari` | bos | – | ✅ |
| Katalog | `GET/POST/PUT/DELETE /modellar`, `/ranglar`, `/mahsulot-turlari`, `/razmerlar`, `GET /malumotnomalar` | ruxsat kalitlari | ✅ | 🟡 2.1, 3.4-bo'limlar |
| | `PUT/DELETE /modellar/{id}/rasm` | `model_rasm_*` | ✅ | ✅ |
| | `PUT/GET /modellar/{id}/narxlar` | bos, admin, boshqaruvchi | ✅ (keyingi versiya) | ❌ yangi, 4.6 |
| Ish | `POST/GET /ish-yozuvlari`, `GET/PUT/DELETE /ish-yozuvlari/{id}` | `ish_berish` | ✅ | ❌ 4.1, 4.2, 4.4 |
| | `POST /ish-yozuvlari/{id}/brak`, `/tuzatildi` | `ish_berish` | ✅ | ✅ |
| | `PUT/DELETE /ish-yozuvlari/{id}/marker` | `ish_berish` | ✅ | ✅ |
| | `GET /ish-yozuvlari/bugun-yozganlarim`, `/yozuvchilar`, `/bolimlar/{id}/bugun`, `/men/ish-yozuvlari` | turlicha | ✅ | ✅ |
| | `/ish-topshiriqlari/*` | `ish_berish` | – | 🟡 savol 9.1 |
| Narx | `GET/POST /ishbay-narxlar` | bos, admin, boshqaruvchi | ✅ | ✅ |
| | `PUT /ishbay-narxlar/{id}` | bos | ✅ | 🟡 2.2 |
| Mato | `GET/POST /matolar`, `GET /ombor/mato-qoldigi`, `POST /ombor/mato-kirim`, `/bichuvga`, `/brak` | `mato_ombori` | ✅ | 🟡 4.4, 4.5 |
| | `PUT/DELETE /matolar/{id}`, `POST /ombor/tuzatish` | bos, admin | ✅ | ✅ |
| | `GET /ombor/mato-harakatlari` | bos, admin, boshqaruvchi | ✅ | ❌ omborchi, 2.2 |
| | `PUT/DELETE /ombor/mato-harakatlari/{id}` | `mato_ombori` | ✅ | ✅ |
| | `/yetkazib-beruvchilar` | `mato_ombori` | – | ✅ |
| | `POST /ombor/qaytdi` (yoki `mato-kirim` da `turi=qaytdi`) | `mato_ombori` | ✅ | ❌ yangi, 4.5 |
| Sotuv | `GET /ombor/tayyor-mahsulot` | `sotish`, `asosiy_ombor` | ✅ | ✅ |
| | `POST/GET /sotuvlar`, `GET/PUT/DELETE /sotuvlar/{id}`, `POST /sotuvlar/komplekt` | `sotish` | ✅ | ✅ (+ 4.9 bayrog'i) |
| | `PUT /sotuvlar/komplekt/{uuid}` | `sotish` | ✅ | ❌ yangi |
| | `/mijozlar`, `/qarzlar` | `sotish` | ✅ | ✅ |
| Zakaz | `GET /buyurtmalar…`, `/yangi`, `/korildi` | `zakazlar` | ✅ | ✅ |
| | `POST/PUT/DELETE /buyurtmalar` | bos, admin | ✅ | ✅ |
| Oylik | `GET /oylik/davrlar`, `/{id}`, `/tolovlar`, `GET /men/oylik` | hamma (o'zi yoki filiali) | ✅ | 🟡 2.2 |
| | `POST/PUT` oylik amallari | bos | ✅ | ❌ boshqaruvchi, 2.2 |
| Xarajat | `GET/POST /xarajatlar` | bos, admin, boshqaruvchi, `ombor_xarid` | ✅ | ✅ |
| | `POST /xarajatlar/{id}/bekor` | bos | ✅ | ✅ |
| Hisobot | `/hisobotlar/foyda`, `/tannarxlar`, `/ombor-qiymati`, `/jarayon`, `/model-foydasi`, `/modellar/{id}/tannarx` | bos | ✅ | ✅ |
| | `/hisobotlar/zanjir` | bos, admin, boshqaruvchi | – | 🟡 4.3 |
| | `/hisobotlar/ishlab-chiqarish`, `/sotuv`, `/mato` (+ `/excel`) | bos | ✅ | ✅ |
| | `/kurs/usd` | o'qish: login, yozish: bos | ✅ | ✅ |
| Boshqa | `/ish-rasmlari`, `/audit-jurnali`, `/rasmlar/*`, `/sync/pull`, `/sync/push` | turlicha | ✅ | ✅ |
| | `/omborchi/*`, `/kassa/*`, `/asosiy-ombor/*`, `/panel/*` | turlicha | – | ✅ ilova hozir ishlatmaydi |

---

## 6. Ma'lum xatolar va kamchiliklar

1. ❌ `PUT /sotuvlar/komplekt/{uuid}` yo'q, ilova esa uni chaqiradi.
2. ❌ `OMBORDAN_KOP_SOTISH = True`. Bundan tashqari 14-qatordagi izoh teskari: `True` aslida "tekshirma" degani.
3. ❌ Zanjir va mato tekshiruvi serverda yo'q (4.1, 4.2, 4.4).
4. ❌ Omborchiga mato tarixi yopiq (403).
5. ❌ Sotuvchida model, rang va tur yaratish ruxsati ochiq.
6. 🟡 Prod'da `/openapi.json` va `/docs` yopiq. Xavfsizlik uchun bu to'g'ri. Lekin har o'zgarishdan keyin `app.openapi()` natijasini repodagi `docs/openapi.json` ga yuboring: hozirgisi eskirgan (75 yo'l, haqiqatda 132).
7. 🟡 Web versiya `/app/` hozir 1.0.2. Ilova kodi undan yangi. Yangilashni ilova tomoni qiladi (SAYT_JOYLASH.md).

---

## 7. Topshirishdan oldin (server va ma'lumotlar)

- [x] Sinov yozuvlari tozalangan: 0 ta ish yozuvi, 0 ta sotuv (2026-12-09 tekshirildi).
- [ ] 1-filialga boshqaruvchi ochish; 3-filialga ishchilar qo'shish.
- [ ] Sotuvchiga va omborchiga filial biriktirish (yoki "hamma filial" degan kelishuv).
- [ ] "Кичик омбор" bo'limlariga `bosqich = kichik_ombor` qo'yish.
- [ ] Hamma hisobning parolini almashtirish. Hozir hammasida bir xil sinov paroli turibdi.
- [ ] `OMBORDAN_KOP_SOTISH = False` qilib, `systemctl restart tizimon`.
- [ ] Bazaning zaxira nusxasi `/root/tizimon-backups/` da.

---

## 8. Qabul tekshiruvi (har rol tokeni bilan)

Har band — bitta curl yoki pytest ssenariysi. Kutilgan javob qavs ichida.

1. Bos: Bichuv → 100 Kofta Qizil `qabul_qilindi` (201). Tikuv → 70 (201). Tikuv → yana 40 (**409**, "фақат 30 та").
2. Boshqaruvchi: Bichuv yozuvini 60 ga kamaytirish (**409**, "70 тасини олган"). 80 ga kamaytirish (200).
3. Bichuv yozuvi `mato_id`, `mato_kg = 12` bilan: mato qoldig'i 12 kg ga kamayadi. Yozuvni o'chirish: qoldiq qaytadi, `qaytdi` harakati ko'rinadi.
4. Tikuvchining oylik davri: `jarayonda` yozuv summaga kirmaydi. `qabul_qilindi` ga o'tgach kiradi.
5. Sotuvchi: tayyor ombordagidan ko'p sotish (**409** yoki **400**). Komplekt sotuvi (201). `PUT /sotuvlar/komplekt/{uuid}` narx bilan (200).
6. Omborchi: `GET /ombor/mato-harakatlari` (200, faqat o'z filiali). `POST /modellar` (403).
7. Sotuvchi: `POST /modellar` (**403**).
8. 2-filial boshqaruvchisi: 3-filial bo'limiga yozuv (**403**). O'z filiali ishchisiga avans (201).
9. 1-filialdagi "Test" modeli bor, 2-filialda ham "Test" modeli yaratiladi (201). 1-filialda ikkinchi "Test" (**409**).
10. Bir xil `uuid` li `POST /ish-yozuvlari` ikki marta yuboriladi: bitta yozuv, ikkinchisi xuddi shu javobni qaytaradi.

---

## 9. Backendchidan javob kerak

1. **`ish_topshiriqlari` va `ish_yozuvlari.holat`.** Ilova `ish_yozuvlari.holat` ni ishlatadi. `ish_topshiriqlari` ni qoldirasizmi yoki keyinroq ilova unga o'tsinmi? Tavsiya: holat bilan qoling, topshiriqlarni o'chirmang, lekin rivojlantirmang.
2. **Komplekt ish haqi.** Mijoz aytdi: narx 1 komplektga, haq faqat hamma qism qabul qilinganda. Hozir narx qism bo'yicha (`tur_id`) va har qismga alohida to'lanadi. Variantlar:
   - (a) qism narxlari yig'indisi = komplekt narxi bo'lib qolaveradi (hozirgi holat, oddiy);
   - (b) komplekt narxi + "to'liq komplekt bo'lganda" hisoblash.

   Qaysi biri? Bu savol bos bilan ham tasdiqlanadi.
3. **Mato katalogi.** Har filialning o'z mato ro'yxati bo'ladimi (`matolar.filial_id`) yoki ro'yxat umumiy, qoldiq filial bo'yicha (hozirgidek) qoladimi?
4. **Vaqt.** 0-bo'limdagi bandlardan qaysilarini va qaysi sanagacha qilasiz?

Har o'zgarishdan keyin yangi `openapi.json` yuboring, ilova tomoni darhol moslashadi.
