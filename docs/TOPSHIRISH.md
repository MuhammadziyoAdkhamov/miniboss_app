# TOPSHIRISH — MiniBoss ustida ishlayotgan yangi Claude sessiyasi uchun (2026-12-16)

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
- Sinov yozuvlari prodda (egasi o'zi o'chiradi): "Sport kostyum" modeli va ishlari, "Futer, Qora" mato, 1 bichuv, sotuvchida 2 dona, SINOV_Hodim'da 2 chala komplekt.

Batafsil eski qaydlar: `docs/DAVOM_ETTIRISH.md`.

## KEYINGI ISH (2026-12-16 kechqurun): ish jarayonini qayta qurish, 1-bosqich

Reja tasdiqlangan, kod hali yozilmagan. Avval to'liq o'qi: https://claude.ai/artifact/YGnWb5PpS5KZBa3q4mPuNU
(eng tepada "Kelishilgan qarorlar", oxirida "Reja qo'shimcha hal qiladigan kamchiliklar" K1-K10).

- Yo'l: Ishlar (8 bo'lim) → bo'lim → hodim. Hodim sahifasi: tablar "Jarayonda (n)" / "Bajarilgan (n)", "+ Model qo'shish", kartada faqat "Sanash".
- Olib tashlanadi: BatchDetailScreen (batch_detail_screen.dart) managerlar uchun butunlay, "Ochish", "Yangi bichuv" FAB, "Berildi" qadami.
- Tannarx managerga ko'rinmaydi (faqat boshliq, Statistikada).
- Server (/opt/tikuv-sexi, git yo'q, avval .bak nusxa, restartdan oldin egasidan so'ra): S1 plan_qty, S2 bichuv darhol start, S3 from_waiting (give+start bir tranzaksiya), S4 done'da brak_qty/brak_note, S5 cut_closed_on.
- Ilova fayllari: production/presentation/worker_work_screen.dart, production_sheets.dart, stage_board_screen.dart, batches/new_batch_screen.dart, data/repositories.dart, production_repository.dart.
- Oxirgi commit: fde4701 (tz-v2). Telefon sinov yo'li hujjatning "Ish tartibi va vaqt" bo'limida.
