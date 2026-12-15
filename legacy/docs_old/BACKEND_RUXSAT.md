> **Eskirgan (2026-12-09).** Amaldagi hujjat: [BACKEND_TOLIQ.md](BACKEND_TOLIQ.md).

# Backend: ochilishi kerak bo'lgan ruxsatlar

Server: https://189-74-101-44.sslip.io. Holat 2026-12-07 da tekshirilgan.

| Endpoint | bos | admin | boshqaruvchi | Kerak |
|---|---|---|---|---|
| `GET /ishbay-narxlar` | 200 | 200 | **403** | boshqaruvchiga ochilsin: o'z filiali bo'limlari |
| `POST /ishbay-narxlar` | 200 | ? | **403** | admin va boshqaruvchiga ochilsin: o'z filiali bo'limlari |
| `GET /ish-yozuvlari` (`narx`, `summa` maydonlari) | bor | bor | yashirin | boshqaruvchiga o'z filiali uchun ko'rsatilsin |
| `GET /oylik/davrlar`, `GET /oylik/davrlar/{id}` | 200 | **403** | **403** | admin: hammasi; boshqaruvchi: faqat o'z filiali ishchilari (o'qish) |
| `GET /oylik/tolovlar` | 200 | **403** | **403** | admin va boshqaruvchi o'qisin (to'lashni faqat bos qiladi) |
| `GET /ombor/mato-harakatlari` | 200 | **403** | **403** | admin va boshqaruvchi o'qisin |

Ilova tayyor. Ruxsat ochilgach, boshqaruvchida "Ishbay narxlar" tugmasi va Tarix ekranidagi so'mdagi summalar o'zi chiqadi, ilovani yangilash shart emas.

Oylik davri har oyda 1–15 va 16–oy oxiri bo'yicha. Davrni `POST /oylik/davrlar` bilan bos ochadi.

## Filial bo'yicha ajratish kerak
- `/matolar`, `/ombor/mato-qoldigi`, `/ombor/mato-*`: `filial_id` yo'q. Uch filialning matosi bitta omborda aralashadi.
- `/ombor/tayyor-mahsulot`: filial bo'yicha qoldiq yo'q.

## Foydalanuvchi o'z telefonini o'zgartirishi
- `PUT /auth/men` `telefon` ni qabul qilmaydi (422). O'z telefonini o'zgartirish ochilsin (unikal tekshiruv bilan).
