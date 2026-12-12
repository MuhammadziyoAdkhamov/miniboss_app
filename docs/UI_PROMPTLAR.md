# UI promptlari: boshqa akkauntda bittadan yuborish uchun

## Qanday ishlatiladi
1. Claude Code'ni shu papkada oching: `c:\Users\TheMillionaire\Downloads\MY_QUESTs\miniboss\miniboss` (`main` branch).
2. Pastdagi promptlardan **bittasini** to'liq nusxalab yuboring. Tugashini kuting: oxirida commit qiladi.
3. `/clear` qiling va keyingi promptni yuboring. Tartib: 1 → 2 → … → 9 → YAKUNIY.
4. Promptlarni parallel yubormang: hammasi bitta `main` da ishlaydi.

Allaqachon tayyor va `main` da: #3 Bugungi ishlar, #8 Sotuv, #9 Zakazlar, hamda dizayn tokenlari (a6b5ef1).

---

## 1 — Bosh sahifa
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Bosh sahifani tartibli va tushunarli qil.
Fayllar: lib/features/home/presentation/home_screen.dart (1581 qator, barcha rollar uchun 16 klass). Yangi fayllarni faqat lib/features/home/presentation/sections/ ichida yarat. boss_overview.dart va boss/boss_drawer.dart ga tegma.
O'zgarish:
- Rollar bo'yicha bo'limlarni sections/ ga ajrat (HomeScreen nomi va konstruktori home_screen.dart da qoladi).
- Har rolda eng muhimi tepada: boshqaruvchi/admin uchun bosqich tugmalari (_ChainGrid); sotuvchi uchun "Sotish" va tayyor mol; tikuvchi uchun o'z ishi va oyligi.
- Katta o'qiladigan raqamlar, 13 px izohlar yo'q, 360 px da overflow yo'q.
- Filial kartalarida Bichuv/Tikuv/Upakovka alohida ko'rsatiladi, bosqichlar bo'yicha yig'ilgan "jami dona" hech qachon ko'rsatilmaydi.

Yarim qilingan ish bor: c:\Users\TheMillionaire\Downloads\MY_QUESTs\miniboss\miniboss\.claude\worktrees\agent-a4ecf8772574cfaa0\lib\features\home\presentation\sections\ (commit qilinmagan; oldingi agent manager, sotuvchi, tikuvchi va omborchi bo'limlarini yozayotgan edi).
- Uni ko'rib chiq.
- Yaxshi bo'lsa lib/features/home/presentation/sections/ ga ko'chirib, davom ettir.
- home_screen.dart o'sha worktree'da o'zgartirilmagan, uni o'zing bo'lasan.

Skrinshot kalitlari: 03_home_bos, 04_home_admin, 04b_home_boshqaruvchi, 05_home_sotuvchi, 06_home_tikuvchi.
```

## 2 — Ish yozish kartasi
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Ish yozish kartasini va son kiritish oynasini tartibli qil.
Fayllar: lib/features/ish_yozish/presentation/model_work_card.dart (1583 qator). Yangi fayllarni faqat shu papkada yarat. work_screen.dart, department_screen.dart, my_work_screen.dart, today_entries_screen.dart, worker_history_screen.dart ga tegma.
O'zgarish:
- _ColorQtySheet (son kiritish oynasi, ~690 qator) va pickerlarni (_ModelPicker, _ItemChip, _CutFields, _ChainInfo) alohida fayllarga ajrat.
- ModelWorkCard, ColorQtyTile, WorkBreakdown public nomlari o'zgarmaydi. Boshqa fayllar import qiladigan narsalar model_work_card.dart dan export bilan ishlashda davom etsin.
- Oynada aniq tartib: model/rang/qism → son → saqlash.
- "Saqlash" tugmasi pastda, klaviatura maydonni yopmaydi, tap ≥48, 360 px da overflow yo'q.

Yarim qilingan ish bor: c:\Users\TheMillionaire\Downloads\MY_QUESTs\miniboss\miniboss\.claude\worktrees\agent-a392515174aa928df\lib\features\ish_yozish\presentation\ (commit qilinmagan).
- Undagi fayllar: model_work_card.dart (o'zgartirilgan), color_qty_sheet.dart, color_qty_sheet_parts.dart, model_picker.dart (yangi).
- main dagi model_work_card.dart o'sha worktree asosidan beri o'zgarmagan. Shuning uchun bu 4 faylni ko'chirib, tekshirib, davom ettirsang bo'ladi.

Skrinshot kalitlari: 07_work, 09b_worker. Oynani ko'rish uchun vaqtincha test qo'shsang bo'ladi.
```

## 3 — Ish yozish ekrani
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Ish yozish ekranini tartibli qil.
Fayllar: lib/features/ish_yozish/presentation/work_screen.dart, department_screen.dart, my_work_screen.dart. model_work_card.dart va undan ajratilgan fayllarga tegma.
O'zgarish:
- Ishchi kuni kartalari (_WorkerDay, _card) aniq tartibda: ishchi → model → ranglar/sonlar → holat.
- Har ekranda bitta asosiy harakat, pastda.
- Holat ranglari bir xil: jarayonda = to'q sariq, qabul qilindi = palette.success.
- Raqamlar katta, 360 px da overflow yo'q.
- Bo'lim ekrani va "mening ishim" (tikuvchi) ekrani ham shu tartibli ro'yxat uslubida.

Yarim qilingan ish bor: c:\Users\TheMillionaire\Downloads\MY_QUESTs\miniboss\miniboss\.claude\worktrees\agent-a5d451a16695e93f8\lib\features\ish_yozish\presentation\work_screen.dart (commit qilinmagan).
- Avvalgi promptda model_work_card.dart o'zgargan bo'lishi mumkin, shuning uchun ko'chirishdan oldin solishtir.
- Faqat foydali qismlarini ol.

Skrinshot kalitlari: 07_work, 09_department, 09b_worker, 10_mywork.
```

## 4 — Bos sahifasi
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Bosning asosiy sahifasini va ≡ menyusini tartibli qil.
Fayllar: lib/features/home/presentation/boss_overview.dart, lib/features/home/presentation/boss/boss_drawer.dart. home_screen.dart va sections/ ga tegma.
O'zgarish:
- BossOverview:
  - davr chiplari;
  - pul bloki aniq ierarxiyada: Foyda eng katta, keyin Tushum, Chiqim, Sotildi, Tayyor, oldingi davrga nisbatan % bilan;
  - "Diqqat" ogohlantirishlari o'qiladigan;
  - filial × (Bichuv/Tikuv/Upakovka) jadvali 360 px telefonda overflowsiz sig'adi (gorizontal skroll yoki ixcham ko'rinish);
  - menyu plitalari tartibli.
- Bos avval bu sahifaga past baho bergan, chunki pul ko'rinmas va matn mayda edi. Pul ko'zga tashlansin, hamma matn ≥15.
- Bosqichlar bo'yicha yig'ilgan "jami dona" ko'rsatilmaydi.
- boss_drawer: guruhlangan tartibli qatorlar, o'qiladigan izohlar.

Skrinshot kaliti: 03_home_bos (test/shots/tablet/ da planshet rasmi ham bor). Menyuni ko'rish uchun vaqtincha test qo'shsang bo'ladi.
```

## 5 — Modellar katalogi
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Modellar katalogini tartibli qil.
Fayllar: lib/features/catalog/presentation/ ichidagi hamma fayl (models_screen.dart, model_photo.dart, edit_sheets.dart, model_info_sheet.dart, photos_screen.dart).
O'zgarish:
- Model qatorlari: rasm, kod, nom, asosiy ma'lumot.
- Model formasi bo'limlarga guruhlanadi: kod, rasm, bosqich narxlari (Bichuv/Averlok/Tikuv/DTF/Chistka/Dazmol/Upakovka), qo'shimcha xizmat. "Saqlash" pastda, klaviatura maydonni yopmaydi, saqlanganda toast.
- Narx maydonlari faqat bos uchun, mavjud rol tekshiruvlari qoladi.
- Narx mantiqiga umuman tegma: narx komplekt uchun va qismlarga bo'linadi.
- Tahrir va info oynalari: aniq sarlavhalar, 14 px matn yo'q, tap ≥48.
- Rasmlar ekrani: tartibli grid.
- edit_sheets.dart dagi kiyim rangi namunalari Color(0x..) bo'lib qolishi mumkin.
- model_photo widgetlari boshqa feature'larda ham ishlatiladi, nomlarini o'zgartirma.

Yarim qilingan ish bor: c:\Users\TheMillionaire\Downloads\MY_QUESTs\miniboss\miniboss\.claude\worktrees\agent-a1fa4d34268f7a226\lib\features\catalog\presentation\ (commit qilinmagan).
- Undagi fayllar: edit_sheets.dart, model_info_sheet.dart, models_screen.dart.
- main dagi bu fayllar o'sha worktree asosidan beri o'zgarmagan. Ko'chirib, tekshirib, davom ettirsang bo'ladi.

Skrinshot: ModelsScreen va PhotosScreen ni vaqtincha '21_models', '22_photos' qilib qo'sh (konstruktorlarini tekshir).
```

## 6 — Kirish, profil, xarajat, audit
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Kirish, PIN, profil, xarajatlar va audit ekranlarini tartibli qil.
Fayllar: lib/features/auth/presentation/login_screen.dart, pin_screen.dart (auth_controller.dart ga TEGMA), lib/features/profil/presentation/*, lib/features/xarajat/presentation/*, lib/features/audit/presentation/*.
O'zgarish:
- Kirish: aniq ierarxiya (logo/sarlavha → login → parol → "Kirish" AppButton), klaviatura maydonni yopmaydi, xato matni o'qiladigan.
- PIN: katta raqamlar, klaviatura tugmalari ≥48.
- Profil: guruhlangan qatorlar (ism, parolni o'zgartirish, sessiyalar, tema, til, chiqish), formalarda "Saqlash" pastda va saqlanganda toast.
- Xarajatlar: tartibli ro'yxat; qo'shish formasida maydonlar mantiqiy tartibda, "Saqlash" pastda, klaviatura maydonni yopmaydi.
- Audit: filtr va qatorlar o'qiladigan.
- Parollar hech qachon saqlanmaydi va ko'rsatilmaydi.

Skrinshot kalitlari: 01_login, 02_pin, 20_profile. ExpensesScreen va AuditScreen ni vaqtincha qo'sh.
```

## 7 — Moliya va tahlil
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Moliya va tahlil ekranlarini tartibli qil.
Fayllar: lib/features/moliya/presentation/* (finance_screen.dart, model_cost_card.dart), lib/features/hisobot/presentation/* (analytics_screen.dart, money_analytics.dart).
O'zgarish:
- Davr tanlash tartibli, tap ≥48.
- Pul kartalari aniq ierarxiyada: asosiy raqam katta, yorliq o'qiladigan.
- Model tannarxi kartasi o'qiladigan.
- Grafik yorliqlari va izohlari o'qiladigan, 12 px yo'q, kamida AppFont.caption.
- 360 px da overflow yo'q.
- Ma'lumot yo'q davr uchun aniq bo'sh holat.
- Hisob-kitoblarga (tannarx, foyda) umuman tegma.

Skrinshot kaliti: 19_reports. AnalyticsScreen ni vaqtincha '21_analytics' qilib qo'sh.
(Eslatma: eski worktree agent-a2703b47494c936c0 buzilgan, undan foydalanma.)
```

## 8 — Mato ombori va brak
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Mato ombori va Braklar ekranlarini tartibli qil.
Fayllar: lib/features/ombor/presentation/fabric_screen.dart, lib/features/brak/presentation/defects_screen.dart.
O'zgarish:
- FabricScreen:
  - _StockCard: qoldiq kg katta va aniq; kirim, bichuvga, qaytdi va tuzatish qatorlari tartibli.
  - Amal tugmalari bir xil (AppButton turlari).
  - _FabricForm oynasi: maydonlar mantiqiy tartibda, "Saqlash" pastda, klaviatura maydonni yopmaydi.
  - Filial tanlanmaguncha "Saqlash" o'chiq turadi (mavjud xatti-harakat, saqla).
- DefectsScreen (ikki tab: brak / tuzatilgan): jami va qatorlar o'qiladigan, 13–14 px matn yo'q.

Skrinshot kaliti: 13_fabric. DefectsScreen ni vaqtincha '21_defects' qilib qo'sh.
```

## 9 — Xodimlar va oylik
```
Avval docs/UI_QOIDALAR.md ni o'qi va unga to'liq amal qil.

Vazifa: Xodimlar va oylik ekranlarini tartibli qil.
Fayllar: lib/features/xodimlar/presentation/* (staff_screen.dart, permissions_screen.dart, passwords_screen.dart), lib/features/oylik/presentation/* (salary_screen.dart, history_screen.dart, my_salary_screen.dart).
O'zgarish:
- StaffScreen:
  - xodim qatorlari tartibli: avatar, ism, rol/bo'lim;
  - qo'shish/tahrir formasida maydonlar mantiqiy tartibda, "Saqlash" pastda, klaviatura maydonni yopmaydi;
  - xodimni "o'chirish" aslida bloklash: confirmDialog orqali bo'ladi va keyin xodim ro'yxatdan yashiriladi, "Bloklangan" so'zi hech qayerda ko'rinmaydi;
  - boshqaruvchilar xodimlarni faqat ko'radi (mavjud tekshiruvlar qoladi).
- Ruxsatlar va parollar ekranlari: aniq guruhlangan qatorlar, switchlar ≥48.
- SalaryScreen (15 kunlik davrlar): davr navigatsiyasi aniq, har ishchi jami summasi katta va tekislangan, to'lash harakati aniq va tasdiqlash so'raydi.
- History va MySalary (tikuvchining o'z oyligi): summalar o'qiladigan.
- Oylik hisob-kitobiga umuman tegma.

Skrinshot kalitlari: 14_salary, 15_mysalary, 18_staff.
```

## YAKUNIY — matnlar, goldenlar, tozalash
```
Avval docs/UI_QOIDALAR.md ni o'qi.

Vazifa: UI ishini yakunla.
1. Bu l10n kalitlarini qo'sh (avval app_uz_Cyrl.arb, keyin app_uz.arb, keyin `flutter gen-l10n`; gen_latin_arb ni ishlatma) va tegishli joyda ishlat:
   - noOrders: Ҳозирча заказ йўқ / Hozircha zakaz yoʻq. Zakazlar ro'yxati bo'sh bo'lganda, hozir noData turibdi (lib/features/buyurtma/presentation/orders_screen.dart).
   - orderCancelAction: Бекор қилиш / Bekor qilish. Zakaz sahifasidagi bekor qilish tugmasi, hozir statusCancelled turibdi (order_detail_screen.dart).
   - outboxEmpty: Ҳаммаси серверга юборилган / Hammasi serverga yuborilgan. Hozir saved turibdi (lib/features/sync/presentation/outbox_screen.dart).
   - outboxRejectedHint: {n} та ёзувни сервер қабул қилмади / {n} ta yozuvni server qabul qilmadi. Hozir rejectedBanner turibdi.
   - outboxOnlineHint: Интернет бор — «Қайта уриниш»ни босинг / Internet bor — «Qayta urinish»ni bosing. Hozir queued turibdi.
   - SaleScreen'dagi "Saqlash" tugmasini O'ZGARTIRMA: test/u4_sales_orders_test.dart uni qidiradi.
2. Oldingi promptlar hisobotlarida taklif qilingan umumiy widgetlar (masalan, kun/oy navigatori, DateField, ProgressRow) bir nechta faylda takrorlangan bo'lsa, ularni lib/core/widgets/kit.dart ga ko'chir va takrorlarni olib tashla. Takror bo'lmasa tegma.
3. `flutter analyze` → "No issues found!".
4. Goldenlarni yangila: `flutter test test/zz_shots_test.dart --update-goldens`. Bir nechta PNG'ni Read bilan ochib ko'r. Overflow xatosi bo'lmasin.
5. Commit qil (lib, l10n va test/shots PNG'lari).
6. Eski worktree'larni o'chir: `git worktree list`, keyin har biri uchun `git worktree remove --force <yo'l>` va `git branch -D worktree-agent-...`. Faqat `.claude/worktrees/agent-*` larni, boshqasiga tegma.
7. Qisqa yakuniy hisobot: nima qilindi, qolgan kamchiliklar.
```
