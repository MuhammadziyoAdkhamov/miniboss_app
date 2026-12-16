# Audit, TZ va reja: bo'lim → hodim → ish

Sana: 16.12.2026. Asos: ilova kodi (`tz-v2`), serverdagi backend kodi, `TZ_v2_2026-12-16.txt`.
Audit kodni o'qib qilindi. Telefonda sinalmagan joylar alohida yozilgan.

## 1. Loyihadagi holat

### Asosiy ish yo'li (egasining talabi)

| Talab | Holat | Hozir qanday |
|---|---|---|
| Bo'limga kirganda hodimlar ismi ro'yxat bo'lib chiqadi | Qisman | Ro'yxat bor, lekin standart holatda faqat ishi bor hodim ko'rinadi. Qolganlar uchun "Hammasi" yoqiladi |
| Ism bosilsa, hodimning o'z sahifasi ochiladi | Yo'q | Ism bosilmaydi, hamma narsa bitta kartaga siqilgan |
| Chapda Jarayonda, o'ngda Bajarilgan | Yo'q | Kartada faqat uchta son bor |
| Sana bo'yicha: model, nechta, soat, pul | Qisman | Oylik bo'limida oy bo'yicha ro'yxat bor. Soat yo'q, bitta kunni tanlab bo'lmaydi |
| Ishton, kostyum alohida beriladi va hisoblanadi | Yo'q | Server faqat butun modelni sanaydi. Qism nomlari modelda bor, ishda ishlatilmaydi |
| Komplekt soni | Yo'q | Qism hisobi bo'lmagani uchun chiqarib bo'lmaydi |
| Pul hisobi | Bor | Dona × bo'lim narxi. Qism bo'yicha narx yo'q |
| Keyingi bo'limni tanlash | Qisman | "Bajarildi" oynasida tanlanadi, lekin faqat oldinga |
| Kichik izoh ("i" tugmasi) | Yo'q | |

### Mijozning 5 ta talabi

| № | Yo'nalish | Holat | Sababi |
|---|---|---|---|
| 1 | Hodim tanlash, qoldiq | Qisman bor | Hodim tanlanadi, ortiq berib bo'lmaydi. Lekin bajarilgan ish darrov keyingi bo'limning "Kutmoqda" soniga o'tadi. Bichuvning o'zida "hali berilmagan 30 ta" ko'rinmaydi. Oylik daftari ishlaydi |
| 2 | Moslashuvchan yo'l | Qisman bor | Oraliq bo'limni tashlab ketish mumkin. Orqaga (masalan, Chistkadan Raspaga) server ruxsat beradi, ilova ko'rsatmaydi. "Bir chok" va "Chizka" bo'limlari yo'q, bo'limlar ro'yxati kodga yozib qo'yilgan |
| 3 | Boshliq analitikasi | Qisman bor | 8 ta kartochka, bo'limlar grafigi, xarajat ulushi, top modellar bor. Kunlik ishlab chiqarish va sotuv grafigi "Umumiy"da yo'q. Bitta xato topildi (pastda) |
| 4 | Ombor va tafsilot | Qisman bor | Model bo'yicha qoldiq bor, sotuvchiga berilganda kamayadi. Rang soni qo'lda yoziladi va chiqimda kamaymaydi. Harakatlarda kim va kimga ko'rinmaydi. Statistika sonlari bosiladi, lekin yozuvlarning o'zi emas, jamlanma chiqadi |
| 5 | Xarajat va bozor xaridi | Qisman bor | Ip, furnitura: miqdor, o'lchov, narx kiritiladi va xarajatga qo'shiladi. Kategoriya serverda alohida maydon emas, izoh ichida turadi, shuning uchun kategoriya bo'yicha aniq hisobot chiqmaydi |

### Topilgan xato

Boshliq statistikasidagi "Jarayonda" kartochkasi bichuvdagi **ishlar sonini** boshqa bo'limlardagi **donaga** qo'shib yuboradi. Bitta ochiq bichuv "1 dona" bo'lib chiqadi. Bundan tashqari hodimga berilgan, lekin "Boshladi" bosilmagan ish bu songa kirmaydi.

## 2. Mijozga aytish uchun

> Tayyor: hodimga ish berish, bajarilganini yozish, oylik hisobi, ombor qoldig'i, sotuvchiga berish, ip va furnitura xarajatini kiritish, boshliq uchun kartochka va grafiklar.
>
> Qo'shilmoqda: har hodimning o'z sahifasi (jarayonda va bajarilgan), qismlarni (ishton, kofta) alohida berish va alohida narxlash, ishni istalgan bo'limga o'tkazish, omborda rang bo'yicha aniq qoldiq, har son bosilganda to'liq tafsilot.

## 3. Yangilangan TZ

`TZ_v2_2026-12-16.txt` dagi "2-versiya qo'shimchalari" kuchda qoladi. Quyidagisi uni aniqlashtiradi.

### 3.1. Tushunchalar

- **Berildi:** hodimga topshirilgan dona.
- **Jarayonda** = berildi − bajarildi − brak. Alohida "Boshladi" bosqichi olib tashlanadi: ish berilishi bilan jarayonda hisoblanadi.
- **Tayyor:** bo'limda bajarilgan, hali keyingi hodimga berilmagan dona.
- **Komplekt:** qismlar ichidagi eng kam son. 10 kofta va 8 ishton = 8 komplekt, 2 kofta ortiqcha.
- Qismi yo'q model butunligicha sanaladi.

### 3.2. Bo'lim ekrani

- Tepada: Jarayonda, Tayyor, Bugun bajarildi.
- Bo'limning hamma faol hodimi ism bilan chiqadi, ishi borlar tepada. Har qatorda: jarayonda nechta, bugun nechta va necha so'm.
- Ism bosilsa, hodim sahifasi ochiladi.
- Ostida "Tayyor" ro'yxati: model, qism, rang, dona va "Keyingi bo'limga" tugmasi.

### 3.3. Hodim sahifasi

- Tepada: ism, bo'lim, bugungi dona va pul, shu oy jami pul.
- **Chap: Jarayonda.** Har ish alohida karta: model, qism va rang, "30 / 50", berilgan sana va soat, tugasa necha pul. Tugma: "Bajarildi".
- **O'ng: Bajarilgan.** Kun tanlanadi: Bugun, Kecha, Sana. Model bo'yicha guruhlanadi: qismlar soni, komplekt, soat, pul. Pastda kun jami.
- "+ Ish berish" tugmasi hodim tanlangan holda ochiladi.
- Yozuv bosib turilsa: tahrirlash, o'chirish.

### 3.4. Ish berish

- Model → qism (Komplekt yoki alohida) → rang (ixtiyoriy) → nechta.
- "Qayerdan": shu model tayyor turgan bo'limlar va soni. Bitta bo'lsa, o'zi tanlanadi.
- Saqlanganda manba bo'limning Tayyor soni shu zahoti kamayadi. Berilmagani o'sha yerda qoladi.
- Tayyordan ortiq berib bo'lmaydi.

### 3.5. Keyingi bo'lim

- "Bajarildi" bosilganda keyingi bo'limni tanlash **shart emas**: ish bo'limning Tayyorida turadi.
- Tanlash ikki joydan: Tayyor qatoridagi "Keyingi bo'limga" tugmasi yoki istalgan bo'limda "Ish berish".
- Yo'nalish erkin: Overlok → Raspa → Chistka, Bichuv → Dazmol, orqaga qaytish ham.
- Bo'lim modelda yoqilgan bo'lishi kerak. Bichuv doim birinchi, Upakovka doim oxirgi.
- Ish yo'li ko'rinadi: "Bichuv → Overlok · Ishton 30 · Kamola · 14:20".
- Yo'qolgan yoki yaroqsiz dona faqat "Brak" orqali hisobdan chiqadi. Boshqa yo'l bilan son kamaymaydi.

### 3.6. Narx va pul

- Modelda jadval: bo'lim × qism. Komplekt narxi = qismlar yig'indisi.
- Narx ish berilgan paytda yozib qo'yiladi. Keyin model narxi o'zgarsa, eski ish puli o'zgarmaydi.
- Pul faqat bajarilgan donaga hisoblanadi.

### 3.7. Upakovka va ombor

- Upakovka komplektda kiritiladi. Qism yetmasa: "Ishton yetmaydi: 40 ta bor".
- Omborga model va rang bo'yicha tushadi, sotuvchiga berilganda shu rangdan kamayadi.

### 3.8. Tafsilot va izoh

- Son bosilsa: nima, qaysi model, nechta, qaysi bo'lim, kimga, kim kiritdi, sana va soat. Ro'yxat jami bosilgan songa teng.
- Bo'lim va hodim sahifasida "i" tugmasi: Jarayonda, Tayyor, Komplekt nima ekani 1 gap bilan.

### 3.9. Analitika va xarajat

- "Jarayonda" faqat donani sanaydi, bichuvdagi ishlar alohida ko'rsatiladi.
- Kunlik ishlab chiqarish va sotuv grafigi qo'shiladi.
- Xarajatda tur, kategoriya, miqdor, o'lchov va birlik narxi serverda alohida maydon bo'ladi.

## 4. O'zgarishlar ro'yxati

### Baza va server

| Joy | O'zgarish |
|---|---|
| `stage_works`, `stage_takes`, `stage_defects` | `part_id`, `color` (bo'sh = butun model) |
| `stage_takes` | `from_stage` (qayerdan olindi), `rate_uzs` (berilgandagi narx) |
| yangi `model_part_prices` | model, qism, bo'lim, narx, qo'shimcha |
| `stock_balances`, `stock_moves`, `sale_items` | `color` |
| `expenses` | `kind`, `category`, `qty`, `unit`, `unit_price`; eski izohlardan ko'chiriladi |
| yangi `departments` | bo'limlar ro'yxati kod o'rniga bazada; "Bir chok", "Chizka" qo'shiladi |
| `services/production.py` | hisob partiya + bo'lim + qism + rang kesimida |
| yangi so'rovlar | hodim sahifasi, tayyor ishlar, tafsilot |

### Ilova

| Fayl | O'zgarish |
|---|---|
| `stage_board_screen.dart` | hamma hodim ro'yxati, Tayyor bloki, "i" |
| yangi `worker_work_screen.dart` | Jarayonda va Bajarilgan |
| `production_sheets.dart` | qism, rang, "Qayerdan"; "Boshladi" olib tashlanadi |
| `models_screen.dart` | bo'lim × qism narx jadvali |
| `stock_screen.dart` | rang qoldig'i serverdan, harakatda kim va kimga |
| `overview_tab.dart` | "Jarayonda" xatosi, kunlik grafik, yozuvlargacha tafsilot |

### "Boshladi" olib tashlanganda eski ochiq ishlar

- Hodimga berilgan, lekin boshlanmagan ish **Jarayonda** bo'lib ko'rinadi. Son o'zgarmaydi: jarayonda = berildi − bajarildi − brak.
- Boshlangan ish ham Jarayonda qoladi.
- Hech kimga berilmagan ish oldingi bo'limning **Tayyor** soniga o'tadi (hozir keyingi bo'limda "Kutmoqda").
- Boshlanmagan bichuv ham bichuvchining Jarayonda ro'yxatida turadi.
- Eski yozuvlar o'chirilmaydi va pulga ta'sir qilmaydi. O'tishdan oldin va keyin har bo'lim jami solishtiriladi.

### Eski yozuvlar

38 ta bajarilgan ish (5 612 000 so'm) o'zgarmaydi. Ochiq eski bichuvlar "butun model" sifatida oxirigacha boradi, yangi bichuvlar qism bilan ochiladi.

## 5. Bosqichlar

1. **Hodim sahifasi.** Ism → Jarayonda va Bajarilgan, kun tanlash, soat, pul, "i". Baza o'zgarmaydi.
2. **Tayyor va erkin yo'l.** Berilmagan son bo'limda qoladi, istalgan bo'limga o'tadi, "Boshladi" yo'qoladi.
3. **Qism, rang, komplekt va qism narxi.** Eng katta bosqich, pulga tegadi.
4. **Ombor rangi va tafsilot.**
5. **Analitika va xarajat maydonlari.**
6. **To'liq zanjir sinovi** hamma rolda, keyin APK va web.

Har bosqichdan oldin zaxira nusxa olinadi, backend testlari o'tkaziladi, telefonda ko'rsatiladi.

## 6. Aniqlashtirish kerak

- **"Chizka" va "Bir chok"** alohida bo'limmi? TZ ro'yxatida Chistkadan alohida turibdi. Boshqa javob bo'lmasa, ikkalasi qo'shiladi.
- **"Zakazlar"** ekrani eski versiyada bor edi, TZ v2 va yangi ilovada yo'q. Aytilmaguncha qo'shilmaydi.
