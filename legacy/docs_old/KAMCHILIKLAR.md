# mini BOSS: tuzatilmagan kamchiliklar (2026-12-08)

Kod auditi natijasi. Tartib muhimlik bo'yicha. Telefonda qo'lda tekshirilmagan.

## 1. Eng kritik (topshirishdan oldin)

- [x] **1.1. Ortiqcha yozish bloki ishlamaydi.** Yangi ish "Jarayonda" saqlanadi (`work_screen.dart:462`), zanjir esa "Jarayonda"ni sanamaydi (`stock_chain.dart:198`). Bichuvdan 70 kelsa ham Tikuvga 70+70+70 yozish mumkin. "Tayyor"ga o'tkazishda ham tekshiruv yo'q.
- [x] **1.2. O'chirish, kamaytirish, "Jarayonda"ga qaytarish keyingi bo'limni buzadi.** Kamaytirishda tekshiruv yo'q (`today_entries_screen.dart`, `_fitsChain`). Xato hech qayerda ko'rinmaydi. *(2026-12-09: keyingi bo'lim olganidan kamga tushirish va o'chirish bloklanadi, sababi aytiladi.)*
- [x] **1.3. Sotuvchi va Bos qoldig'i farq qiladi.** *(2026-12-09 serverda tekshirildi: ombor, oylik, tannarx va buyurtma faqat `qabul_qilindi` ni sanaydi, muammo yo'q.)* Server "Jarayonda" belgisini (`[J]`) bilmaydi: chala ish sotuvga tayyor ko'rinadi. Oylik ham chala ishga hisoblanishi mumkin (tekshirilmagan). *Server ishi.*
- [x] **1.4. Omborchi mato kirim/chiqim qila olmaydi.** Serverda uning filiali yo'q, ilova filialsizga taqiqlaydi (`fabric_repository.dart`, `fabric_screen.dart`). Filial tanlash qo'shilishi yoki serverda filial berilishi kerak.
- [x] **1.5. Komplekt sotilmaydi.** Sotuvda Kofta va Ishton alohida tanlanadi. *(Endi "Кофта + Иштон" bitta tanlov, sukut bo'yicha shu.)*
- [x] **1.6. Komplekt soni noto'g'ri chiqishi mumkin.** Qismlar turli kunda yozilsa 2 marta sanaladi; sonlar har xil bo'lsa (70 va 50) eng kattasi olinadi (`work_models.dart`, `collapseSets`). *(Endi eng kam qism olinadi, turli kunlar bir marta sanaladi.)*
- [x] **1.7. Mato balansi** (2026-12-08: bichuvda mato tanlanadi va kg ombordan avtomatik ayriladi, "Қайтди" amali qo'shildi; bichuv yozuvi o'chirilsa mato avtomatik qaytadi; tahrirda kg o'zgartirilmaydi). "Berilgan = Bichilgan + Qaytgan + Chiqindi" hisoblanmaydi, "Qaytgan" amali yo'q, bichuvdagi kg ombor chiqimiga bog'lanmagan. *(Ombor qatorida "Келди · Бичувга · Брак" ko'rinadi.)*
- [x] **1.8. Boshqaruvchi boshqa filial modelini o'chira oladi.** Qism va rang nomini o'zgartirish hamma filialga ta'sir qiladi. *(Endi faqat bos/admin o'chiradi va umumiy nomni tahrirlaydi.)*

## 2. Ikkinchi darajali

### Server va ma'lumotlar
- [ ] 1-filialda boshqaruvchi hisobi yo'q.
- [ ] 2-filialda 1 ta, 3-filialda 0 ta ishchi.
- [ ] Mato tarixi admin, boshqaruvchi, omborchiga yopiq (403).
- [ ] Sotuvchiga model yaratish ruxsati ochiq.
- [ ] Hamma hisobda bir xil parol: topshirishdan oldin almashtirilsin.
- [x] Sinov yozuvlari topshirishdan oldin tozalansin. *(2026-12-09: ishchi bazadan ish yozuvlari, mato harakatlari, ombor yozuvi, oylik davrlari o'chirildi; zaxira `/var/backups/tizimon/release-20261209-103959/`. Qoldi: foydalanuvchilar, filial, bo'lim, model, mato, ishbay narx, mijoz, buyurtma.)*

### Mantiq
- [~] Bir xil nomli model, rang, qism, xodim tekshirilmaydi. *(Model, rang, qism, mato — tekshiriladi; xodim — yo'q, bir xil ismli odamlar bo'lishi mumkin.)*
- [ ] Ortiqcha yozish faqat telefonda tekshiriladi (ikki kishi yoki internetsiz yozsa o'tib ketadi).
- [ ] Bo'lim bosqichi nomidan aniqlanadi: nom o'zgarsa zanjir uziladi.
- [ ] Zanjir (`allEntriesProvider`) va sotuvlar ro'yxati (`salesProvider`) har safar butun tarixni yuklaydi: bir yildan keyin sekinlashadi (sana bo'yicha sahifalashga o'tkazish kerak). Tannarx/foyda hisobi bundan xoli — serverda.
- [x] Sotuvlar ro'yxati 1000 ta bilan cheklangan. *(Sahifalab hammasi yuklanadi.)*
- [x] Internetsiz mato chiqimi qoldiqdan ayrilmaydi.

### Web / iPhone
- [ ] Serverdagi web versiyasi 1.0.2 ko'rsatadi (kod 1.0.9).
- [ ] Safari 7 kun kirilmasa saqlangan ma'lumotni o'chiradi.

### UI va testlar
- [x] Bosh sahifadagi to‘q ko‘k karta: nomi "Кичик омбор", izohi "қадоқланган, сотувга тайёр", soni tayyor mahsulotniki. Nomi bilan mazmuni mos emas: mijozdan aniqlash kerak.
- [ ] "Kostyu / m" kabi bo'linib ketgan matn: qaysi ekranda ekanini telefonda aniqlash kerak.
- [x] Testlarning bir qismi yiqiladi (7-dekabrda 277 tadan 41 tasi). *(2026-12-09: 278/278 o'tadi.)*

## 4. 2026-12-09 Bos: aniq tannarx va foyda (reja bo'yicha)
- [x] Foyda formulasi noto'g'ri edi (davrda sotib olingan butun mato chiqim deb ayrilardi). Endi: tushum − sotilganlar tannarxi − xarajatlar − brak (`moliya/domain/cost_engine.dart`). Mato xaridi va oylik to'lovi — "Pul oqimi" kartasida.
- [x] Ilova serverdagi `holat`ni o'qimasdi: server `[J]`ni izohdan olib `holat=jarayonda` qiladi, ilova esa hammasini "Qabul qilindi" deb ko'rardi; holat almashtirish serverga yetmasdi. Endi o'qishda ham, PUT'da ham `holat` ishlatiladi.
- [x] `/xarajatlar` sukut bo'yicha 100 ta qaytaradi — oy/yil xarajati kesilardi. Endi sahifalab olinadi.
- [x] Server: mato kirimi va xarajatda `valyuta` (UZS/USD), `kurs`, `narx_asl`/`summa_asl`; xarajatda `tur` (ijara, kommunal, bozorlik, boshqa). Migratsiya `e7a1c3b5d802`, zaxira `/root/tizimon-backups/*-pre-cost.*`.
- [x] Bos: ≡ menyu; Asosiy oyna Umumiy | filial tablari, "Jarayon"; model kartasida tannarx; sotuv tarixida filial va foyda; analitikada mato va tayyor mahsulot qiymati; oylik filial bo'yicha; dollar kursi cbu.uz dan avtomatik.
- [x] *(2026-12-09: endi yangi `/hisobotlar/foyda` hisobiga ulangan, tuzatish kerak emas.)* Eski izoh: `/hisobotlar/model-foydasi` 1 dona tannarxni "hamma ishlatilgan mato ÷ faqat qadoqlangan dona" deb hisoblaydi (jarayondagi ish ko'p bo'lsa tannarx oshib ketadi) va matoni faqat `ish_topshiriqlari` orqali bog'laydi. Ilova uni ishlatmaydi; server egasi tuzatsin yoki o'chirsin.
- [ ] Mato harakatlari bir so'rovda 1000 tagacha olinadi (serverda `offset` yo'q). Kirimlar 1000 dan oshsa, serverga `offset` qo'shish kerak.

## 3. 2026-12-09 testlarda topilib tuzatilganlar
- [x] Filialsiz omborchi bozorlik xarajatini saqlay olmasdi ("filial biriktirilmagan"). Endi filialni o'zi tanlaydi.
- [x] Chiqishda "N ta yozuv yuborilmagan" ogohlantirishi ba'zan chiqmasdi. Endi bir martalik so'rov bilan aniq sanaladi.
- [x] Bos sahifasidagi menyu kartasi kichik ekran va katta shriftda 4 px siqilib, sariq-qora chiziq chiqarardi.

## 2026-12-09: aniq tannarx va foyda
- [x] Tannarx, foyda, ombor qiymati, jarayon hisobi serverga ko'chdi; dollar kursi serverda; komplekt sotuvi bitta so'rov; tannarxdan arzon sotuv to'xtatiladi; brak qabul qilishda yoziladi (brak donaga ish haqi yo'q).
- [x] Model formasi (bos): kod, qo'shimcha xizmat, nastel; model kartasida "i" — narxlar bilan ma'lumot.
- [x] Bosh sahifa: katta raqam — Jarayonda, pastda — bugun qabul; "tayyor mahsulot" matni alohida qatorda; filial kartochkasida raqam izohi.
- [ ] Telefonda 5 qadamli sinov (mato kirimi → bichuv → qabul (brak) → qadoqlash → komplekt sotuvi) va SQL bilan solishtirish.
- [ ] Ishchi parollar almashtirilsin.

## 2026-12-09: Brak bo'limi va to'g'irlash
- [x] Server: `ish_yozuvlari.tuzatilgan_soni`, `tuzatilgan_sana` (migratsiya `a4d7e2b9c130`). `POST /ish-yozuvlari/{id}/brak` (yaroqlidan brak belgilash), `POST /ish-yozuvlari/{id}/tuzatildi` (brak shu bosqichda yaroqli bo'ladi), `GET /ish-yozuvlari?brak=true`. `summa = (soni - tuzatilgan_soni) * narx`: to'g'irlangan donaga ish haqi yozilmaydi, brak zarari foydadan qaytadi (`brak_soni` kamayadi).
- [x] Ilova: "Braklar" sahifasi (Tuzatilmagan | To'g'irlangan), bugungi yozuvda "Brak deb belgilash", bos menyusi va boshqaruvchi bosh sahifasida kirish.
- [x] `OMBORDAN_KOP_SOTISH = False`: omborda yetmasa sotuv bloklanadi (restartdan keyin).
- [ ] Yozuvning hammasini brak qilib bo'lmaydi (`soni > 0` cheklovi): kamida 1 dona yaroqli qoladi, aks holda yozuvni o'chirish kerak.
- [ ] Telefonda sinov: brak belgilash → Braklar → To'g'irlandi → oylik o'zgarmasligi → sotuv.
