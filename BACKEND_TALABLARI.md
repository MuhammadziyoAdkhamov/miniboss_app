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
