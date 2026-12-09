> **Eskirgan (2026-12-09).** Amaldagi hujjat: [BACKEND_TOLIQ.md](BACKEND_TOLIQ.md).

# mini BOSS: backend uchun to'liq topshiriq (2026-12-07)

Mobil ilova (Flutter) va veb-versiya tayyor. Quyidagilar serverda qilinsa, hammasi ishlaydi. Hujjat backend dasturchi uchun: ilova nimani chaqirishi, qaysi maydon nomlari bilan va kim uchun ruxsat kerakligi yozilgan.

Hozirgi API: `https://189-74-101-44.sslip.io` (FastAPI). Eski spetsifikatsiya: `docs/openapi.json` (eskirgan, `omborchi` va `/xarajatlar` unda yo'q).

**Ilova ishlatadigan maydon nomlari taxminiy bo'lganlari** `*` bilan belgilangan: ular boshqacha bo'lsa, ayting yoki shu nomni qo'llang. Ilovada o'zgartirish bir joyda.

## 0. Umumiy qoida (filial bo'yicha cheklash)
- Foydalanuvchining `filial_id` si bor bo'lsa (admin, boshqaruvchi, ishchi): server har yozishda `filial_id` ni **majburan o'zinikiga** qo'yadi va ro'yxatlarda **faqat o'z filialini** (va `filial_id IS NULL` umumiy yozuvlarni) qaytaradi.
- Bos va filialsiz admin hamma filialni ko'radi va yozishda `filial_id` ni o'zi tanlaydi.
- Boshqa filial yozuviga murojaat: 403 yoki 404.

## 1. Rollar va ruxsatlar (ENG MUHIM)
Rollar: `bos`, `admin` (asosiy boshqaruvchi), `boshqaruvchi` (filial), `sotuvchi`, `omborchi`, `tikuvchi` (ishchi; login yo'q).

Admin va boshqaruvchi bosh sahifada **bir xil** ishlaydi. Farqi: admin zakaz yaratadi, boshqaruvchi zakazni faqat o'qiydi.

| Amal | bos | admin | boshqaruvchi | omborchi |
|---|---|---|---|---|
| `POST/PUT /foydalanuvchilar` (faqat `rol=tikuvchi`) | hamma rol | o'z filiali | o'z filiali | yo'q |
| `GET /foydalanuvchilar` | hamma | o'z filiali | o'z filiali | yo'q |
| `POST/PUT /bolimlar` | ha | ha | ha | yo'q |
| `GET /bolimlar`, `/bolimlar/{id}/ishchilar`, `/bolimlar/{id}/bugun` | hamma | o'z filiali | o'z filiali | yo'q |
| `POST/PUT/DELETE /modellar`, `/ranglar`, `/mahsulot-turlari`, model rasmi | ha | ha | ha | yo'q |
| `POST/GET /ish-yozuvlari` (+ PUT/DELETE, marker) | ha | ha | ha | yo'q |
| `GET /matolar`, `POST /matolar`, `/ombor/mato-qoldigi`, `/ombor/mato-kirim`, `/ombor/bichuvga`, `/ombor/brak` | ha | ha | ha | **ha** |
| `GET/POST /xarajatlar` | ha | ha | ha | **ha** |
| `POST /buyurtmalar`, `PUT/DELETE /buyurtmalar/{id}` | ha | **ha** | yo'q (faqat GET) | yo'q |
| `GET /buyurtmalar` | hamma | hamma | o'z filiali | yo'q |
| `GET /ish-yozuvlari`: `narx` va `summa` maydonlari | ha | ha | **yuborilmasin** | — |
| `POST /ishbay-narxlar` (narx belgilash) | ha | yo'q | yo'q | yo'q |
| Parol tiklash, majburan chiqarish, `/ombor/tuzatish`, `/xarajatlar/{id}/bekor` | ha | yo'q | yo'q | yo'q |
| Oylik, moliya, hisobotlar, audit | ha | yo'q | yo'q | yo'q |

`omborchi` roli serverda **mavjud bo'lishi** kerak: `POST /foydalanuvchilar` `{rol: "omborchi"}` qabul qilinsin va kirish (login) ishlasin.

## 2. Modellar filial bo'yicha
- `modellar` jadvaliga `filial_id` ustuni (NULL = hamma filialga umumiy; mavjud modellar shunday qoladi).
- `GET /malumotnomalar` ichidagi `modellar`: foydalanuvchining filiali + `filial_id IS NULL`. Har model obyektida `filial_id` qaytsin.
- `POST/PUT /modellar` `{nomi, filial_id?}`: filialli foydalanuvchida server `filial_id` ni o'zinikiga qo'yadi. Bos o'zi tanlaydi.
- Qaytgan model obyektida `filial_id` bo'lsin (ilova bo'yicha filial nishoni ko'rsatadi).

## 3. Zakazlar filial bo'yicha
- `buyurtmalar` jadvaliga `filial_id`.
- `POST /buyurtmalar` `{..., filial_id}`; `GET /buyurtmalar` va `GET /buyurtmalar/{id}` javobida `filial_id` bo'lsin.
- Filialli foydalanuvchida server o'z filialini qo'yadi va ro'yxatni cheklaydi.

## 4. Bo'limlar va ishlab chiqarish zanjiri
Zanjir: **Бичув → Тикув → (Кичик омбор) → Чистка → Дазмол → Упаковка**. Oldingi bosqich yozgani keyingisiga **avtomatik** keladi, tasdiq bosqichi yo'q. Hisob ilova tomonida, ish yozuvlari bo'yicha qilinadi; serverdan faqat to'g'ri bo'limlar va yozuvlar kerak.

- Har filialda bo'limlar (nomi aynan shunday, kirilcha): `Бичув`, `Тикув`, `Чистка`, `Дазмол`, `Упаковка`. `Кичик омбор` ixtiyoriy.
- `Упаковка` uchun `yakuniy_bosqich = true`.
- `POST /bolimlar` tanasi: `{nomi, tartib, yakuniy_bosqich, filial_id}`. `filial_id` filialli foydalanuvchida majburan o'zinikiga qo'yiladi. Ilova bo'limni bosh sahifadagi tugmadan (zanjirni yaratish) yaratadi, shuning uchun admin va boshqaruvchiga ruxsat shart.
- Hozirgi muammo: boshqaruvchilar 2 va 3-filialga biriktirilgan, bo'limlar esa faqat 1-filialda. Yo'l: shu filiallarda yuqoridagi bo'limlarni yaratish (ilova tugma bilan o'zi qiladi) yoki boshqaruvchilarni to'g'ri filialga ko'chirish.
- `GET /bolimlar/{id}/ishchilar`, `GET /ish-yozuvlari` va `GET /ish-yozuvlari/yozuvchilar` filial bo'yicha cheklansin.
- `GET /ish-yozuvlari` javobida: `id, ishchi_id, bolim_id, model_id, mahsulot_turi_id, rang_id, miqdor, sana, izoh, yozuvchi_id`. Bos va admin uchun qo'shimcha `narx` va `summa`.
- Ish yozuvi POST tanasida `uuid` bor (takror yuborilsa bitta yozuv bo'lsin, ya'ni idempotent). Internetsiz navbat shunga tayanadi.

## 5. Ishbay narx va komplekt
- Model yaratilganda kiritiladigan narx — bir komplektning jami ish haqi. Ilova uni filial kesimida barcha mahsulot turi × bo'lim stavkalariga teng taqsimlab, mavjud `POST /ishbay-narxlar` orqali saqlaydi. Bos keyin stavkalarni alohida o'zgartira oladi.
- Server narx va summani har bir ish yozuviga biriktirsin, oylik shu yozuvlardan hisoblansin.
- Hozirgi API'da mahsulot turlari modelga alohida biriktirilmagan. Model-tarkib jadvali va `/modellar` javobidagi tarkib maydoni keyingi bosqich (shart emas).

## 6. Oylik davrlar (avtomatik)
- Davrlar 15 kunlik: 1–15 va 16–oy oxiri. Hozir ilovani bos ochganda yetishmagan davrlar `POST /oylik/davrlar {boshlanish, tugash}` bilan yaratiladi.
- **Server tomonida kunlik rejalashtirilgan vazifa (cron) qo'shilsin:** har kuni (masalan 00:05, Toshkent vaqti) joriy va keyingi davr yo'q bo'lsa avtomatik yaratilsin. Shunda dasturchilarsiz va bos ilovani ochmasa ham davrlar uzluksiz davom etadi.
- Mavjud davrlar orasida bo'sh joy bo'lsa, ilova yetishmaganlarini to'ldiradi (24 tagacha).

## 7. Xarajatlar (bozorlik): omborchi uchun
- `GET /xarajatlar?davr_turi=kun|hafta|oy|yil&sana=YYYY-MM-DD` (hozir ilova `davr_turi` va `sana` yuboradi).
- `POST /xarajatlar` `{uuid, nomi, summa, izoh?}`, bunda `uuid` idempotent. Javob va ro'yxatda: `id, nomi, summa, sana/yaratilgan, izoh, filial_id, bekor`.
- `POST /xarajatlar/{id}/bekor` `{sabab}`: faqat bos.
- Ruxsat: bos, admin, boshqaruvchi, omborchi (1-bandga qarang).

## 8. Mato ombori
- Kirim narxi omborchi tomonidan ham kiritiladi (`POST /ombor/mato-kirim`).
- `bichuvga`, `brak`: bos, admin, boshqaruvchi, omborchi.
- `tuzatish` va `/ombor/mato-harakatlari` o'qish: faqat bos.

## 9. Ma'lum xatolar
- `GET /ombor/tayyor-mahsulot` bos, admin va sotuvchi uchun **500** qaytaradi. Shu sababli sotuv ishlamaydi. **Tuzatilsin** (asosiy ombor qoldig'i: model, rang, miqdor).
- Hamma test hisoblar bir xil parolda: topshirishdan oldin almashtirilsin.

## 10. Veb-versiyani joylash
`SAYT_JOYLASH.md` bo'yicha: fayllar `/var/www/miniboss/app`, nginx `location /app/`, `sqlite3.wasm` uchun `application/wasm` mime. Yangi veb-build kerak (`flutter build web --base-href /app/`), eski zip bugungi o'zgarishlarni o'z ichiga olmaydi.

## Qabul tekshiruvi (har bir rol tokeni bilan)
1. **Boshqaruvchi (2-filial):** tikuvchi qo'sha oladi, bo'lim yaratadi (5 ta zanjir), model qo'shadi (faqat o'z filialida ko'rinadi), mato kirimi va xarajat qo'sha oladi. 1-filial yozuvlarini ko'rmaydi. Zakaz yarata olmaydi. Ish yozuvida `narx` ko'rinmaydi.
2. **Admin:** yuqoridagilar va zakaz yaratadi, holatini o'zgartiradi.
3. **Omborchi:** login qiladi, mato kirimi va xarajat qo'sha oladi, boshqa narsaga kira olmaydi.
4. **Bos:** hamma narsa, oylik davrlar o'zi ochiladi, `/ombor/tayyor-mahsulot` 200 qaytaradi.
5. **Oylik cron:** ertasi kuni yangi davr paydo bo'lganini tekshiring.
