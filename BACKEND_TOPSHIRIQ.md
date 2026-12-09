> **Eskirgan (2026-12-09).** Amaldagi hujjat: [BACKEND_TOLIQ.md](BACKEND_TOLIQ.md).

# Mini BOSS: backend uchun topshiriq (boshqaruvchi jarayoni)

Server: https://189-74-101-44.sslip.io

## Nega
Hozir server faqat tugagan ishni saqlaydi (`/ish-yozuvlari`). Sexda esa ish avval xodimga beriladi, keyin sanab qabul qilinadi. Shu ikki qadam serverda kerak.

Endpoint va maydon nomlari taklif. O'zgartirsangiz, yakuniy `openapi.json` ni yuboring.

## 1. Topshiriq (yangi)
`POST /topshiriqlar`: ishni berish, holati `jarayonda`.
- `uuid`, `buyurtma_id`, `bolim_id`, `ishchi_id`, `model_id`
- `qatorlar`: `[{rang_id, razmer_id?, soni}]`, soni komplektda (modeldagi hamma qism birga beriladi)
- bichuv uchun: `mato_id`, `mato_kg`, `mato_metr?`, `mato_eni?`, `qavat_soni?`, `qavatdagi_dona?`

`POST /topshiriqlar/{id}/qabul`: sanab qabul qilish.
- `uuid`, `qatorlar`: `[{tur_id, rang_id, razmer_id?, qabul_soni, brak_soni}]`, `sana`. Qismlar (ishton, kofta, kostyum) alohida qabul qilinishi mumkin.

`GET /topshiriqlar?holat=&bolim_id=&ishchi_id=&buyurtma_id=`

`PUT` / `DELETE /topshiriqlar/{id}`: xato kiritilganni tuzatish, audit jurnaliga yoziladi.

Qoidalar:
- Holatlar: `jarayonda`, `qisman` (bir qismi qabul qilingan), `qabul_qilindi`, `bekor`.
- Ish haqi faqat TO'LIQ komplektga yoziladi: modeldagi hamma qism qabul qilingach. Komplekt soni = qismlar bo'yicha qabul qilingan sonning eng kichigi. Narx qabul kunidagi narx bo'lib qotadi.
- Keyingi bosqichga oldingi bosqichda qabul qilinganidan ko'p berib bo'lmaydi.
- Bichuvda mato berilganda ombor qoldig'idan `mato_kg` ayiriladi.
- Bir `uuid` ikki marta kelsa, ikki marta yozilmaydi (ilova internetsiz ham ishlaydi).

## 2. Bosqichlar
`/bolimlar` ga `bosqich` maydoni: `bichuv`, `dtf`, `overlok`, `tikuv`, `chistka`, `dazmol`, `upakovka`. Tartib shu (tasdiqlangan). Hozir ilova bosqichni bo'lim nomidan taxmin qiladi.

`dtf` va `overlok` ixtiyoriy: modelda narxi bo'lmasa, o'sha model bu bosqichdan o'tmaydi.

Kichik ombor: tikuvdan qabul qilinib, qolib ketgan molni xodimsiz o'tkazib qo'yish (`POST /ombor/kichik`: model, rang, soni). Chistkaga berishda avval tikuvdagi, keyin kichik ombordagi mol olinadi.

## 3. Model va narx
- `/modellar` ga `kod` maydoni (rasm va filial bor) va `turlar`: komplekt qaysi qismlardan iborat.
- Narx 1 komplektga qo'yiladi, qismlarga (ishton, kofta, kostyum) bo'linmaydi.
- `PUT /modellar/{id}/narxlar`: `{bosqichlar: [{bosqich, narx}], qoshimcha_xizmat, amal_boshi}`
- Har bosqichdagi ish haqi = bosqich narxi + qo'shimcha xizmat. Masalan, tikuv 3000 va qo'shimcha 200 bo'lsa, 3200.
- Narx o'zgarsa, eski yozuvlar o'zgarmaydi.

## 4. Filial
- `/matolar`, `/ombor/mato-*`: `filial_id`.
- `/ombor/tayyor-mahsulot`: filial bo'yicha qoldiq.
- Mato kirimi: `eni`, `metr`, `rulon_soni` maydonlari (nom, rang, kg, yetkazib beruvchi bor).
- Filialli foydalanuvchi faqat o'z filialini ko'radi va yozadi. Buni server tekshirsin.

## 5. Ruxsatlar
| Amal | bos | admin | boshqaruvchi (o'z filiali) | omborchi (o'z filiali) |
|---|---|---|---|---|
| Mato kirimi | ha | ha | ha | ha |
| Topshiriq berish va qabul | ha | ha | ha | yo'q |
| Model va narx | ha | ha | ha | yo'q |
| Oylik: ko'rish, davr ochish, avans va to'lov | ha | ha | ha | yo'q |
| Xarajat kiritish | ha | ha | ha | yo'q |

Boshqaruvchi `/ishbay-narxlar` va `/oylik/*` da hozir 403 oladi.

## 6. Boshqa
`PUT /auth/men` `telefon` ni ham qabul qilsin (hozir 422).

## Javob kerak
1. Qaysilarini qilasiz va qaysi sanagacha?
2. Mavjud sinov yozuvlari o'chiriladimi? (`BAZA_TOZALASH.md`)
