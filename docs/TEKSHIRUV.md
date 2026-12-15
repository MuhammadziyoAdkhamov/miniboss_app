# 2.0.0 — qo'lda tekshiruv ro'yxati (telefonda, 10–15 daqiqa)

Har qadamdan keyin kutilgan natija yozilgan. Xato chiqsa — ekran rasmini yuboring.

## 1. Bosh manager (1-filial)
1. Kirish: telefon + parol → bosh ekranda 8 ta rangli bosqich plitkasi.
2. **Hodimlar** → "Qo'shish": har bosqichdan bittadan hodim (lavozim chipi rangli).
3. **Modellar** → "Qo'shish": nomi, rangi, qismlar (Kofta, Ishton — Enter bilan chip), bosqich narxlari, "Hammasiga bir xil" qo'shimcha xizmat. Pastda "bir dona uchun jami" to'g'ri chiqadi. Saqlash.
4. **Xomashyo** (Ombor ichida yoki menyuda) → "Qo'shish": $ tanlansa pastda "≈ … so'm (kurs …)" chiqadi.
   - Bosh managerda Ombor "Faqat ko'rish" — xomashyoni omborchi yoki boshliq qo'shadi.
5. **Ishlab chiqarish** → "Yangi bichuv": mato va kg. Qoldiqdan ko'p kg yozilsa maydon qizil, Saqlash o'chadi.
6. Ochilgan ishda **Bichuv → Bajarildi**: Model tanlanadi, hodim, dona. Ro'yxatda nomi "Model · sana" bo'ladi.
7. **Overlok → Bajarildi**: dona avtomatik kutayotgan songa teng; ko'proq yozilsa qizil. Har bosqichni Upakovkagacha o'tkazing.
   - Upakovkadan keyin "Omborga tushdi: N dona".
8. **Brak** (bichuvdan keyingi bosqichda): dona + izoh majburiy. Kutayotgan son kamayadi.
9. Pastdagi tarixda yozuvni bosib turing → Tahrirlash / O'chirish (tasdiq so'raladi).
10. Tepadagi filialni 2 ga o'zgartiring → "Faqat ko'rish", qo'shish tugmalari yo'q.

## 2. Yordamchi manager (2- yoki 3-filial)
- Shu jarayon o'z filialida; xomashyo va xarajat qo'sha oladi.

## 3. Omborchi
- Xomashyo qo'shish, Xarajatlar, Tayyor mahsulot (upakovkadan tushgan son), Modellar faqat ko'rish.

## 4. Sotuvchi
- Zaxiram → modelga narx qo'yish. Sotuv → mijoz → model va son → jami → Saqlash. Tarixda bosib turib "Bekor qilish".

## 5. Boshliq
- Statistika tablari, Foydalanuvchilar (qo'shish, bloklash, parolni tiklash), ishlab chiqarish sahifasida "Tannarx" kartasi va "Qo'shimcha xarajat".
- Oylik: oy tanlash, hodim tafsiloti, avans va oylik berish.

## 6. Qo'shimcha (2-yangilanish)
- Hodimni bosing → tepada shu oy kartasi: dona, ish haqi, avans, qoldiq; bosilsa oylik tafsiloti.
- Planshet yoki web'da Modellar katak (grid) ko'rinishida.
- Xomashyo, Xarajatlar, Sotuvlar: "Sana" chipi → oraliq tanlash, qayta bosilsa tozalanadi.
- Faoliyat lentasi: "Foydalanuvchi" chipi bilan filtr.

## Avtomatik tekshiruv
- `flutter analyze` — xatosiz.
- `flutter test` — 42 test (rol menyusi, kirish huquqi, ko'rish rejimi, forma, formatlar, server xatosi).
