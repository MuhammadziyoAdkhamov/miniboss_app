# mini BOSS — soddalashtirish rejasi

Holat: tahlil va reja. Kod funksiyalari hali o'zgartirilmagan.

## Maqsadni to'g'ri belgilash

"99% soddalashtirish"ni kod yoki biznes funksiyalarining 99 foizini o'chirish deb
talqin qilmaslik kerak: bu ishlab chiqarish, ombor, oylik va savdo jarayonlarini
yo'qotadi. Maqsad — foydalanuvchiga bir vaqtda ko'rinadigan tanlovlar va
tushunarsiz qadamlarni keskin kamaytirish, ammo muhim funksiyalar va ma'lumot
butunligini saqlash.

## Hozirgi holat

- Ilovada 6 rol mavjud: `bos`, `admin`, `boshqaruvchi`, `sotuvchi`, `omborchi`,
  `tikuvchi` (`lib/features/auth/domain/user.dart`).
- Marshrutlar role bo'yicha cheklanadi (`lib/core/router/app_router.dart`).
- `bos` va `admin` uchun pastki navigatsiya yo'q; boshqaruvchida 3, sotuvchida
  4, omborchida 3 va tikuvchida 3 ta pastki bo'lim bor
  (`lib/core/widgets/adaptive_scaffold.dart`).
- Bosh sahifalar roldan kelib chiqib alohida quriladi
  (`lib/features/home/presentation/home_screen.dart`), lekin boshqaruvchining
  ish, xodim, model, mato, bozorlik, zakaz va rasm yo'llari bir sahifaga
  yig'ilgan. Boss bosh sahifasida ishlab chiqarish, filiallar, oylik,
  moliya/hisobot va boshqaruv yo'llari ko'p.
- Ish yozish, sotuv, xodim, zakaz, mato va xarajat shakllari turli tanlov va
  qo'shimcha maydonlarga ega. Ularni bir xil katta formaga majburlash emas,
  vazifaga qarab bosqichma-bosqich ochish kerak.
- `AI_TOPSHIRIQ.md`, `TOPSHIRISH.md`, `CLAUDE_PROGRESS.md` va `README.md`dagi
  ayrim rol/test/status ma'lumotlari bir-biriga mos emas. Ayrim eski reja
  bandlari esa kodda allaqachon bajarilgan.
- Backendning filial va rol bo'yicha haqiqiy ruxsatlari to'liq tasdiqlanmagan.
  UI'ni soddalashtirish bahonasida ruxsatni kengaytirish yoki backend
  tekshiruvini olib tashlash mumkin emas.

## Umumiy dizayn qoidalari

1. Har rolda bosh sahifada ko'pi bilan 1 ta asosiy amal va 2 ta muhim
ko'rsatkich bo'lsin. Qolgan ishlar `Boshqa`/`Boshqaruv` ichida guruhlanadi.
2. Har bir foydalanuvchiga faqat o'z ishiga taalluqli menyu va maydonlar
ko'rsatilsin. Rol huquqi backend va routerda ham saqlansin.
3. Kundalik amal odatda 3 bosqichdan oshmasin: obyektni tanlash → miqdor/
tasdiq → saqlash. Kam ishlatiladigan sozlama `Qo'shimcha` ichida qolsin.
4. Tanlovlar faqat oldingi tanlovga bog'liq variantlarni ko'rsatsin; bitta
variant bo'lsa avtomatik tanlansin. Qoldiq, birlik va xato oldindan ko'rinsin.
5. Har sahifada bitta asosiy tugma bo'lsin. O'chirish, bekor qilish va narx
kabi xavfli amallar tasdiq bilan va faqat ruxsatli rolda qolsin.
6. Offline/navbat holati qisqa va aniq ko'rinsin: "Internet yo'q — saqlandi,
yuborilishi kutilmoqda" yoki "Yuborilmadi — sababini ko'ring". Xatoni
yashirmaslik, takror yozuvning oldini olish kerak.
7. Qiyin jarayonni yashirishdan oldin xodim bilan real qurilmada tekshirish;
ishlatilmayotganini isbotlamasdan funksiyani o'chirmaslik kerak.

## Har bir rol uchun aniq maqsadli ko'rinish

### 1. Bos / egasi

**Hozir:** ishlab chiqarish zanjiri, bugungi ish, filiallar, oylik va boshqaruv
havolalari bir sahifada (`home_screen.dart`). Pastki navigatsiya yo'q.

**Soddalashtirish:**
- Bosh sahifa: "Bugun" (ishlab chiqarish va sotuv), qoldiq/ogohlantirish,
  bitta "Boshqaruv" tugmasi.
- "Boshqaruv" bo'limiga: xodimlar, modellar, bo'limlar, zakaz, mato, xarajat,
  hisobot/moliya, oylik va audit.
- Filiallar bo'yicha ko'rsatkichni faqat 2+ filial mavjud bo'lsa ochish;
  filialni bosh sahifada doimiy alohida katta blok qilmaslik.
- Oylikni bosh sahifada jami va to'lanmagan qoldiq sifatida ko'rsatish;
  batafsil hisobni oylik sahifasida qoldirish.
- Narx, xarajatni bekor qilish, inventarizatsiya kabi xavfli amallarni
  boshqaruv bo'limida tasdiqli saqlash.

### 2. Admin

**Hozir:** bosh sahifadagi zanjir va boshqaruvchi ro'yxatiga o'xshash havolalar;
marshrutda xodim, model, bo'lim, mato, xarajat va zakaz mavjud.

**Soddalashtirish:**
- Bosh sahifa: filial bo'yicha bugungi natija, "Ish yozish", "Xodimlar".
- "Boshqaruv" ichida: modellar, bo'limlar, zakazlar, mato va xarajat.
- Filialga tegishli obyektni qo'shishda filial avtomatik tanlansin; faqat
  ruxsatli admin/bosga filial tanlash ko'rsatilsin.
- Bosga tegishli moliya, oylik to'lash, audit va parol boshqaruvini admin
  ekranlaridan yashirish; backend ham ruxsat bermasligi shart.
- Admin uchun boshqaruvchi va boshliq menyularini bir xil qilish kerak emas:
  backend vakolatlari bilan alohida role matritsasi saqlansin.

### 3. Boshqaruvchi

**Hozir:** bosh sahifada bo'lim zanjiri, oylik ko'rsatkichi va bugungi ish,
bo'limlar, xodimlar, modellar, mato, xarajat; pastki navda Home, Rasmlar,
Zakazlar.

**Soddalashtirish:**
- Bosh sahifa markazida bitta yirik "Ish yozish" tugmasi va bugungi
bo'lim/xodim natijasi.
- Ish yozishda avval o'z bo'limi/ishchisi ko'rinsin, keyin model va qoldiq,
son. Filial nomi faqat sarlavhada bir marta.
- Boshqa bo'lim, xodim, model, mato, bozorlik, zakaz, marker/rasm — "Boshqa"
menyuda. Rasmlar/zakazlar pastki navigatsiyada doim ko'rinib turmasin, faqat
foydalanish tezligi tasdiqlansa qoldiriladi.
- Faqat o'z filiali xodimlari va ma'lumotlari ko'rsatilishi davom etsin.
- Model, xodim, mato va xarajat qo'shish huquqini backend bilan tasdiqlamasdan
faollashtirmaslik; oldingi `CLAUDE` rejasida bunday kengaytirish taklif
qilingan, ammo bu reja emas, tasdiqlanishi kerak bo'lgan ruxsat o'zgarishi.

### 4. Sotuvchi

**Hozir:** asosiy "Sotuv yozish", tayyor mahsulot qoldig'i, bugungi savdo,
mijozlar, zakazlar va mening oylig'im; to'rtta pastki bo'lim.

**Soddalashtirish:**
- Bosh sahifa: qoldiqni qidirish va bitta "Sotuv" amali; bugungi sotuv jami.
- Sotuv oqimi: qoldiqdan model → mavjud rang/razmer → miqdor → mijoz/tasdiq.
  Mavjud bo'lmagan kombinatsiya tanlanmasin, qoldiqdan ko'p sotishga yo'l
  qo'yilmasin.
- Buyurtma mos kelsa avtomatik bog'lash; mijoz maydoni va istisno faqat
  kerak bo'lganda ochilsin.
- Navigatsiya: Home, Sotuv, Sotuvlar; mijozlar, zakazlar va oylikni
  "Boshqa"ga ko'chirish. Oylik ish jarayonida asosiy amal emas.
- Narx maydonlari faqat server/rol ruxsat berganda ko'rinsin.

### 5. Omborchi

**Hozir:** Home, Mato ombori, Xarajat/bozorlik; mato sahifasida kirim,
bichuvga berish, brak va telefon ko'rinishida alohida qoldiq tab.

**Soddalashtirish:**
- Bosh sahifa: mato qoldig'i va ikkita asosiy amal — "Mato kirim" hamda
  "Bozorlik".
- Mato ombori bitta qoldiq sahifasi bo'lsin; kirim/bichuvga/brak qoldiq
  yonidagi aniq amal sifatida modal forma ochsin. Desktopda panel ko'rinishi
  mumkin, telefonda esa bitta ustun.
- Miqdor bilan birlik (kg/metr), tanlangan mato, joriy qoldiq va harakat
  natijasi saqlashdan oldin ko'rinsin.
- "Qoldiqni tuzatish" va xarajatni bekor qilish faqat tegishli huquq bilan.
- Offline amalni yuborilmaganlar ro'yxatidan ko'rish saqlansin, lekin
  navbatning texnik tafsiloti bosh sahifada ko'paytirilmasin.

### 6. Tikuvchi

**Hozir:** bugungi dona, mening ishlarim, mening oyligim; Home, Ish, Oylik
pastki bo'limlari.

**Soddalashtirish:**
- Home'da bugungi dona va eng muhim navbat holati.
- Ishlar: kunlar bo'yicha sodda ro'yxat; oylik: davr, hisoblangan, to'langan,
  qoldiq. Narxlarni rol ruxsatisiz ko'rsatmaslik.
- Navigatsiyani Home, Ishlar va Oylikdan oshirmaslik.
- Tikuvchiga boshqaruvchi funksiyalari, umumiy navbat amallari va boshqa
  xodim ma'lumotlari chiqmasin. Yuborilmay qolgan yozuvni yo'qotib qo'ymaslik
  uchun xabar tushunarli bo'lsin va takror yozishdan himoya qilsin.

## Amalga oshirish bosqichlari

### 0-bosqich — xatti-harakatni o'lchash va ruxsatni muzlatish

- Hozirgi release'da har rol uchun asosiy 3 vazifani sinab, qadamlar va
  foydalanuvchi tushunmagan joylarni yozib olish.
- Har rol uchun: ko'rish, yaratish, tahrirlash, bekor qilish, narx ko'rish
  matritsasini backend egasi bilan tasdiqlash.
- Mavjud rol siyosati va serverga oid noaniqliklar hujjatlashtiriladi; bu
  bosqichda endpoint, database, offline navbat o'zgartirilmaydi.

### 1-bosqich — menyu va bosh sahifalarni yengillashtirish

- Har rolning birlamchi amalini ajratish.
- Ikkilamchi havolalarni tushunarli `Boshqa`/`Boshqaruv` guruhiga o'tkazish.
- Filial va zanjir ma'lumotini takror ko'rsatmaslik.
- Tizimga kirish, PIN, profil va rolga oid route guard'larni saqlash.

### 2-bosqich — eng ko'p ishlatiladigan ikki oqim

- Ish yozish: ishchi → model/mahsulot → miqdor → saqlash; qoldiq live ko'rinadi,
  ortiqcha yozuv oldindan bloklanadi, qo'shimcha bichuv maydonlari ixtiyoriy
  ochiladi.
- Sotuv: qoldiqdagi mahsulot → miqdor → mijoz/tasdiq; mavjud bo'lmagan
  variantlar berkitiladi.
- Har ikkala oqimda offline/idempotency va sana qoidalari regress qilmasligi
  shart.

### 3-bosqich — ombor, bozorlik, xodim va zakaz shakllari

- Har bir shaklda roldan tashqari maydonlarni yashirish.
- Ombor operatsiyalarini qoldiqdan boshlanadigan soddalashtirilgan amal
  sifatida taqdim etish.
- Xodim va zakaz shaklida faqat amalda kerakli maydonlarni birinchi ekranda
  qoldirish; qolganini qo'shimcha bo'limga o'tkazish.

### 4-bosqich — hisobot/sozlama va eskirgan yo'llarni tozalash

- Hisobotni kundalik qaror uchun kerakli 2–3 ko'rsatkichga qisqartirish;
  to'liq Excel va auditni ikkilamchi sahifada saqlash.
- Foydalanilmaydigan ekran/route/importni faqat qidiruv, test va foydalanuvchi
  tasdig'idan keyin o'chirish.
- README, AI_TOPSHIRIQ, TOPSHIRISH, KEYINGI_QADAMLAR va
  CLAUDE_PROGRESS'dagi rol, test soni, server va release ma'lumotini bitta
  tasdiqlangan haqiqatga moslash.

### 5-bosqich — tekshirish va qabul qilish

- Har rolda kirish, ruxsat, asosiy amal, bekor qilish, loading/error/empty
  holatlarini tekshirish.
- Offline: bir amal faqat bir marta ketishi, logout yoki boshqa user kirganda
  yozuvlar yo'qolmasligi/oshkor bo'lmasligini tasdiqlash.
- Kichik telefon, katta shrift, tablet va Windows/Web ko'rinishlarini tekshirish.
- Avval unit/widget testlar va `flutter analyze`; so'ng foydalanuvchi test
  akkauntlari bilan serverga read-only tekshiruv. Productionga test yozuv
  kiritishdan oldin alohida rozilik olish.

## Qabul mezonlari

- Har rolning bosh sahifasida bir qarashda tushunarli bitta asosiy amal.
- Oddiy kundalik ish 3–5 aniq qadam ichida yakunlanadi; tanlovlar oldindan
  filtrlangan.
- Bir rolda kerak bo'lmagan boshqaruv/narx/ma'lumot ko'rinmaydi.
- Qoldiqdan ko'p yozish/sotish mumkin emas; noto'g'ri yoki offline yozuv
  jimgina yo'qolmaydi.
- Hech bir muhim mavjud vazifa yo'qolmaydi: kam ishlatiladiganlar ikkinchi
  darajali menyuga ko'chadi, faqat biznes egasi tasdiqlasa olib tashlanadi.
- Hamma yangi matnlar kirill/lotin tarjimasiga kiritiladi; role matrix,
  route, offline va asosiy formalar uchun test qo'shiladi.

## Hali kerak bo'lgan dalillar

- Mijoz qaysi rol uchun qaysi amallarni amalda ishlatishini 1 kunlik kuzatish.
- Boshqaruvchi/adminning model, xodim, mato va xarajat bo'yicha haqiqiy
  server vakolatlari.
- Tayyor mahsulot qoldig'i endpointi va yangi domen orqali login hamda WS
  oqimining real tasdig'i.
- "99%" nimani anglatishini aniqlash: ko'rinadigan menyu/qarorlar sonimi yoki
  umuman funksiyalarni qisqartirishmi. Xavfsiz tavsiya — birinchisini keskin
  kamaytirish, ikkinchisini esa biznes egasi bilan bandma-band tasdiqlash.
