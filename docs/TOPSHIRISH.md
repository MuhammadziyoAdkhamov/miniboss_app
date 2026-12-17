# TOPSHIRISH — MiniBoss ustida ishlayotgan yangi Claude sessiyasi uchun (2026-12-17)

## Ish uslubi (egasi shuni kutadi)
- O'zbekcha, qisqa. Har bosqichda bitta qatorlik holat va foiz; boshida taxminiy vaqt.
- Avval qil, keyin qisqa ayt. Eng kam vaqt oladigan yo'l. Ortiqcha savol yo'q.
- Ekspert sifatida ishla: egasi ko'rmayotgan xatolarni o'zing top va ayt.
- **Har o'zgarishni telefonda o'zing bosib tekshir.** `dart analyze lib` toza bo'lsin, keyin hot restart, keyin ekran rasmi.
- Sinalmagan narsani "tayyor" dema; nima sinalgani va sinalmaganini ochiq ayt.
- So'ramasa: `flutter test` yo'q, APK yo'q, commit/push yo'q. `miniboss_app_full` reposiga umuman tegma.
- Parol/token hech qayerga yozilmaydi; ilovaga egasi o'zi kiradi.

## Interfeys qoidalari
- Daftardek sodda: ortiqcha qadam va so'z yo'q.
- Bo'limlarda faqat **Jarayonda** va **Bajarilgan** (keyingi bo'lim olguncha o'sha yerda turadi).
- Tanlangan narsa doim **yashil + ✓** (`kSelectedColor`, `AppSegmented`).
- Mato ko'pincha dollarda; rang mato kelganda majburiy, omborga o'zi o'tadi.
- Pul faqat **to'liq komplektga** (qismlar ichidagi eng kam son). Qism nomlari modelda beriladi.
- Sinov ma'lumotiga haqiqiyga o'xshash nom ber.

## Frontend
- Shu papka. Flutter, Riverpod 3 (qo'lda), go_router, dio. `lib/features/<f>/{data,domain,presentation}`. Branch `tz-v2`.
- Telefonda: `flutter run -d <device>` terminal tabida; DTD orqali hot restart.
- Telefonni boshqarish (adb + ekran rasmi): `bash docs/tools/ph.sh rasm t:540,1900 w:3`, `bash docs/tools/sheet.sh chiqish rasm1 rasm2`. Koordinata 1080x2340; rasm 540x1170 (×2).

## Backend (ishlab turgan prod!)
- `https://189-74-101-44.sslip.io/api/v1`, FastAPI + MySQL. `ssh -o BatchMode=yes root@189.74.101.44` (kalit shu kompyuterda).
- Kod `/opt/tikuv-sexi` (git EMAS). Xizmatlar: tikuv-api, tikuv-bot, tikuv-cron.
- Python muhit bilan: `systemd-run -q --pipe --wait -p User=tikuv -p WorkingDirectory=/opt/tikuv-sexi -p EnvironmentFile=/etc/tikuv-sexi/env -p Environment=PYTHONPATH=/opt/tikuv-sexi .venv/bin/python fayl.py`. env faylini chop etma.
- Tuzatish: `ssh ... '.venv/bin/python -' <<'EOF'` bilan aniq matn almashtir, `compile()` qil, `import app.main` tekshir, restart, `journalctl -u tikuv-api` da Traceback yo'qligini ko'r.
- Sinov: tashqi tranzaksiya + `Session(join_transaction_mode="create_savepoint")` + `rollback()` — prod ma'lumoti o'zgarmaydi.
- Prod'ga ma'lumot yozish/o'chirishdan va server restartidan oldin egasidan so'ra.
- Bosqichlar 8 ta: bichuv, overlok, tikuv, raspa, chistka, piston, dazmol, upakovka. `chizka` serverda yo'q.

## Bugun qilingan
- Server: `part_moves` jadvali (migratsiya b7e2d90c4f16), `/production/parts` (bir nechta qism: `parts: []`), chala komplektga ikki marta pul to'lanmaydi, `StageSummary.ready`, ombor rangi mato rangidan avtomatik (`app/services/stock.py`).
- Ilova (**commit qilinmagan**): komplekt kiritish va `parts_card.dart`, Jarayonda/Bajarilgan, yashil tanlov, $ standart, rang majburiy, raqam maydonida select-all, tasdiq tugmasi "Yo'q", chizka olib tashlandi.

## Holat
- Telefonda sinalgan: bosh manager (mato → bichuv → overlok → tikuv → upakovka → ombor → sotuvchiga berish, oylik), sotuvchi (narx, sotuv, bekor qilish).
- Sinalmagan: boss, yordamchi manager, omborchi ekranlari (server so'rovlari o'tgan); raspa/chistka/piston/dazmol; pul berish; o'chirish/tahrirlash; internetsiz.
- Qolgan ish: yuqoridagilarni sinash; APK (egasi so'rasa, boshqa telefonlarda eski ilova); `docs/openapi.json` ga `/production/parts`; sotuvni 3 qadamdan 1 ekranga (taklif).

Batafsil eski qaydlar: `docs/DAVOM_ETTIRISH.md`.

## ISH JARAYONI QAYTA QURILDI (2026-12-17). Server ishlayapti, ilova commit qilinmagan

Reja: https://claude.ai/artifact/YGnWb5PpS5KZBa3q4mPuNU

**Ishlash tartibi**
- Ishlar (8 bo'lim) → bo'lim → hodim. Hodimda "Jarayonda" / "Bajarilgan", "+ Model qo'shish" va "Sanash". Bo'limda "Kutmoqda" kartasi yo'q: olinmagan ish "Model qo'shish" ichida chiqadi.
- "Tikuv" bo'limi endi **Chokchi** (kodda va bazada kaliti `tikuv` bo'lib qoldi).
- Bichuvda bir yo'la bir nechta rang, har rangda bir nechta mato. Har rang alohida bichuv.
- Boshqa bo'limlarda bir nechta model/rang birga olinadi, har biriga o'z soni.
- Sanashda komplekt yoki har qismga alohida son. Ish haqi to'liq komplektga, ortgan qism keyingi komplektga o'tadi. Brak faqat qismlar soni teng bo'lganda yoziladi.
- "Model yoki rangni tuzatish" hamma bosqichda: ish hamma bo'limda birga o'zgaradi, model o'zgarsa ish haqi qayta hisoblanadi. Sotilgan ishda server ruxsat bermaydi.
- Menejerlarga sotuv, tannarx va xomashyo xaridi puli ko'rinmaydi (server ham bermaydi), faqat xarajat va ish haqi.
- Sana filtrida bitta kun tanlanadi, oraliq "Bir necha kunni tanlash"da.

**Server**
- Yangi: `POST /production/cuts`, `POST /production/fix`, `StartIn.items`, `/production/parts` da `items`, `color`, `batch_id`. Alembic head: `f2c7d1e8b5a6`.
- Zaxira: `/root/backup-tikuv-20261216-jarayon/` (jarayondan oldin), `/root/backup-tikuv-20261217-qism/` (qism va rangdan oldin, `db.sql` bilan).

**Telefonda sinalgan**
- Bosh manager: 8 bo'limning hammasi omborgacha, ikki rangli bichuv, har xil qism soni, ko'p tanlov, qaytarish, brak, rangni tuzatish.
- Yordamchi manager (3-filial, bo'sh filial): hamma ekranlar ochildi, ma'lumot kiritilmadi.

**Telefonda sinalmagan**
- Modelni (rangni emas) tuzatish, bichuvni "Tugatish", tahrirlash, o'chirish, pul berish, internetsiz.
- Bosh managerning Statistika, Faoliyat, Ombor ekranlari ma'lumot bilan; boss; omborchi.

**Qolgan ish**
- `docs/openapi.json` yangilanmagan.
- Bitta komplekt qismlarini ikki hodimga bo'lib berish yo'q.

**Baza 0 ga tushirildi (2026-12-17, egasi tasdiqladi)**
- Qolgani: 7 login, 3 filial, dollar kursi. Model, hodim va hamma yozuvlar o'chirildi.
- Tozalashdan oldingi zaxira: `/root/backup-tikuv-20261217-nolga/db-oxirgi.sql`, rasmlar `uploads/`.

**Reliz 2.1.0+16 (2026-12-17)**
- `release/miniboss-2.1.0.apk` (imzosi 2.0.5 bilan bir xil, ustidan o'rnatiladi), `release/miniboss-web-2.1.0.zip` (`/app/` uchun).
- Saytda (`/var/www/tikuv-app`, https://189-74-101-44.sslip.io/app/) 2.1.0 turibdi; eskisi `/var/www/tikuv-app.2.0.4`.
- APK'ni Bash'dan yig'ish "loopback connection" xatosini beradi, terminal tabida yig'iladi.
- Xomashyo narxi: managerga faqat o'zi kiritgan yozuvda ko'rinadi (server boshqasida 0 beradi).
