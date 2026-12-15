> **Eskirgan (2026-12-09).** Amaldagi hujjat: [BACKEND_TOLIQ.md](BACKEND_TOLIQ.md).

# Backend uchun talablar (ilovadan bajarib bo'lmaydigan ishlar)

Sana: 2026-12-06. Ustuvorlik bo'yicha. Parol yoki telefon raqamlari bu faylda yo'q.

## Bloklovchi (ilova ishlamay turibdi)
1. **`GET /ombor/tayyor-mahsulot` 500 qaytaradi** (bos, admin, sotuvchi uchun tekshirilgan). Sotuvchi qoldiqni ko'rmaydi, sota olmaydi.
2. **2- va 3-filialda bo'limlar yo'q**, ikkala boshqaruvchi 2-filialga biriktirilgan: ularning bosh sahifasi bo'sh. Bo'limlar ochilsin (Бичув, Тикув, Чистка, Дазмол, Упаковка; Упаковка `yakuniy_bosqich=true`) yoki boshqaruvchi to'g'ri filialga o'tkazilsin.
3. Hamma test hisoblarining paroli bir xil: topshirishdan oldin almashtirilsin (ilovada Bos → Profil → Пароллар bor).

## Bichuv va mato (mijoz talabi)
4. **Ish yozuviga (`IshYozuviCreate`/`Out`) ixtiyoriy maydonlar:** `qavat` (int), `qavatdagi_soni` (int, bir qavatdan chiqadigan dona), `kg` (decimal), `metr` (decimal), `eni` (decimal, buklangan eni), `marker_rasm_url` + rasm yuklash endpointi (`PUT /ish-yozuvlari/{id}/marker`, 5 MB gacha).
   Hisob ilovada: taxmin = qavatdagi_soni × qavat; farq = soni − taxmin. Server `taxminiy` va `farq` ni ham qaytarsa yaxshi.
5. **Mato chiqimi va bichuv yozuvi bog'lanishi** (ikki marta kamaytirmaslik uchun): `MatoChiqim` ga `model_id` va ixtiyoriy `ish_yozuvi_id`. Qoida: qoldiqni faqat `/ombor/bichuvga` kamaytiradi, bichuv yozuvi faqat shunga havola qiladi.
6. **Mato kam qoldiq chegarasi:** `Mato` ga `min_qoldiq` (decimal), `MatoQoldiqOut` ga `kam: bool`.
7. **`omborchi` roli** ilova tomonida qo'llab-quvvatlanishi uchun rol ro'yxati va uning huquqlari yozib berilsin (mato kirim/chiqim, tuzatish, xarajatlar). `/xarajatlar` endpointi yo'q.

## Zakaz zanjiri
8. **`GET /ish-yozuvlari` ga `buyurtma_id` filtri** va zakaz javobida (`BuyurtmaOut`) bosqichlar bo'yicha sonlar: `bosqichlar: [{bolim_id, bajarilgan}]`. Hozir ilova hamma yozuvni yuklab telefonda hisoblaydi (yozuvlar ko'paygach sekinlashadi).
9. **Bo'limlar o'rtasida topshirish va "Qabul qildim"** uchun endpoint yo'q: `POST /otkazmalar {bolim_id_dan, bolim_id_ga, model_id, soni, buyurtma_id?}` va `POST /otkazmalar/{id}/qabul`.
10. **Bo'lim turi maydoni:** `Bolim.bosqich` (`bichuv|tikuv|chistka|dazmol|upakovka|boshqa`) — hozir ilova bo'limning bosqichini nomidan taxmin qiladi. Shuningdek `tartib`: Бичув va Тикув ikkalasi `tartib=1`, to'g'risi 1,2,3...
11. **Aggregat qoldiq:** `GET /hisobotlar/zanjir?filial_id=` — bo'lim/model bo'yicha jami sonlar (bosh sahifa kartalari uchun).

## Oylik va narx
12. Yopilgan oylik davrda **narxlar muzlatilishi** va qayta ochish (sabab bilan, faqat bos) — spetsifikatsiyada aytilmagan, tasdiqlansin.
13. `ModelOut` da `narx` yo'q: ilovada narx faqat `/ishbay-narxlar` dan. `IshYozuviBosOut` dagi `narx`/`summa` ilovada hozir o'qilmaydi — kerak bo'lsa ilova tomonida qo'shiladi (backend o'zgarishi shart emas).

## Sinxronlash
14. `/sync/push` javobida rad etish sababi (`sabab`) matn ko'rinishida bo'lsin (ilova uni foydalanuvchiga ko'rsatadi).
15. Ish yozuvi va sotuvni **tahrirlash/o'chirish** uchun idempotentlik: `PUT/DELETE` ga `uuid`/`Idempotency-Key` yoki versiya (`yangilangan`) bo'yicha ziddiyat aniqlash (`409`), ikki boshqaruvchi bir yozuvni o'zgartirsa jimgina ustidan yozilmasligi uchun.

## Dvoyka/troyka oqimi (2026-12-08)
16. **Ish yozuvi holati:** `holat` (`jarayonda|qabul_qilindi`) maydoni. Oylik, ishbay summa va tayyor mahsulot qoldig'i faqat `qabul_qilindi` yozuvlardan hisoblansin. Hozir ilova holatni `izoh` boshidagi `[J]` belgisida saqlaydi, server buni bilmaydi.
17. **Boshqaruvchiga oylik:** o'z filiali ishchilari bo'yicha `/oylik/davrlar` o'qish va hisob ko'rish (hozir 403).
18. **Model:** `kod` (string) va `tarkib` (mahsulot turlari ro'yxati: dvoyka/troyka) maydonlari. `ModelOut` da hozir faqat nomi va tavsif.

## Aniq tannarx va foyda (2026-12-09) — BAJARILDI, ishchi serverda (migratsiya `f3b8d1a7c904`)
Hisob serverda (`app/services/tannarx.py`); ilova faqat tayyor natijani ko'rsatadi. Hammasi faqat bos uchun (boshqalarga 403).
- `GET /hisobotlar/foyda?dan&gacha&filial_id` — tushum, sotuv tannarxi, xarajat turlari, mato braki, dona braki, foyda, narxsiz/tannarxsiz sotuvlar.
- `GET /modellar/{id}/tannarx`, `GET /hisobotlar/tannarxlar` — komplekt tannarxi: mato + ish haqi + qo'shimcha xizmat (umumiy xarajat ma'lumot uchun).
- `GET /hisobotlar/ombor-qiymati?filial_id` — mato qoldig'i va tayyor mahsulot qiymati.
- `GET /hisobotlar/jarayon?filial_id&dan&gacha` — bosqich bo'yicha ishda / tayyor / brak (komplekt hisobida).
- `GET|PUT /kurs/usd` — dollar kursi serverda (kuniga bir marta cbu.uz, bos qo'lda o'zgartira oladi).
- `POST /sotuvlar/komplekt` (idempotent, `komplekt_uuid`), `PUT /sotuvlar/komplekt/{id}` — komplekt narxi qismlarga tannarx ulushi bo'yicha bo'linadi; tannarxdan past narx → 400.
- `ish_yozuvlari`: `kesish_uuid`, `brak_soni` (qabul qilishda; brak donaga ish haqi to'lanmaydi — `soni` = yaroqli dona), `mato_id`/`mato_kg`.
- `modellar`: `model_code`, `qoshimcha_xizmat_nomi/narxi`, `nastel_kg`, `nastel_dona`, `nastel_mato_id`.
- Formulalar: material = Σ(kg × o'rtacha og'irlikli kg narxi) ÷ bichilgan dona; ish haqi = bosqichdagi haqiqiy o'rtacha (bo'lmasa belgilangan narx); foyda = tushum − sotuv tannarxi − xarajat − mato braki − dona braki.
- Yuklama sinovi (1 yil: 100 000 ish yozuvi, 10 000 sotuv): hamma hisobot < 1 s.
- Testlar: `python -m unittest tests.test_tannarx tests.test_pricing` (sinov bazasida, 16 ta).
