# Backend uchun: TZ 2-versiya bo'yicha hali yo'q API lar

Sana: 16.12.2026. Asos: `docs/TZ_v2_2026-12-16.txt` ("2-versiya qo'shimchalari") va jonli spec `docs/openapi.json` (66 yo'l).

**Holat (16.12.2026, serverga qo'yildi, migratsiya `a1f4c8e2b905`):**

- `GET/PUT /shared/{scope}?entity_id=&filial_id=`, body `{value, version}`, eski versiya 409 `VERSION_CONFLICT`. Scope: `expense_categories`, `departments`, `color_palette`, `part_prices`, `cut_pieces`, `stock_colors`. Ilova endi shu yerda saqlaydi, hamma telefonda bir xil.
- `sales.client_id` ixtiyoriy (mijozsiz sotuv). Takror model nomi 409 `MODEL_EXISTS`.
- Bosh manager: xomashyo, xarajat, ombor o'z filialida yozadi, hamma filialni ko'radi; statistika ochiq. Yordamchi: faqat o'z filiali statistikasi. Tannarx va foyda faqat Boshliqda.
- Sotuv avval sotuvchining o'z qo'lidagi tovardan, keyin filial omboridan yechadi (10-band hal bo'lgan).

**Ilovadan olib tashlandi (16.12, egasi qarori):** qism narxlari (1-, 2-band), "Tuzatishga" braki (4-band), bo'limlar sozlamasi (7-band): hisob-kitobga ta'sir qilmas edi. Serverdagi `part_prices` va `departments` scope'lari qolgan, ilova ishlatmaydi.

Umumiy qoidalar hozirgidek qoladi: `/api/v1`, JWT, `Idempotency-Key`, xato `{code, message, params}`, filial ko'rish qoidalari, pul — butun so'm.

---

## 1. Model qismlari narxi (bo'lim × qism)

Hozir `ModelPart {id, name, sort}` va `ModelStage {stage, enabled, price_uzs}` alohida, narx faqat bosqich bo'yicha. TZ v2 bo'yicha narx **bo'lim × qism** kesimida bo'ladi.

```
GET  /models/{id}/prices
  -> [{stage, part_id, price_uzs}]
PUT  /models/{id}/prices
  body [{stage, part_id, price_uzs}]
```

- Komplekt narxi = qismlar narxi yig'indisi (server hisoblaydi va `ModelStage.price_uzs` ga yozadi).
- Qo'shimcha xizmat va DTF har qism uchun alohida.

## 2. Ish berish va Bajarildi — qism bilan

Mavjud `POST /production/give | start | done` ga ixtiyoriy maydonlar qo'shiladi:

```
parts: [{part_id, qty}]   // bo'lmasa — komplekt (hamma qismga qty)
color: string?            // faqat bichuv done
batch_id: int?
note: string?
repair: bool              // "Tuzatish (to'lovsiz)": summa 0
```

- `WorkerRow` va `ModelQty` ga `by_part: [{part_id, part_name, qty}]` qo'shiladi.
- Xato kodlari:
  - `PART_QTY_EXCEEDED` {part, available}
  - `UPAKOVKA_PART_SHORT` {part, available} — "Ishton yetmaydi: 40 bor".

## 3. Bichuv natijasi qism va rang bo'yicha

Ilovada partiya sahifasidagi "MODEL: … / Kofta · Ko'k · 30 ta + … / JAMI" bloki (`lib/features/batches/presentation/cut_parts_demo.dart`) hozir DEMO.

```
GET    /batches/{id}/cut-pieces
  -> [{id, part_id, part_name, color, qty, date, worker_id}]
POST   /batches/{id}/cut-pieces
  body {part_id, color, qty, date, worker_id?}
DELETE /cut-pieces/{id}
```

- Rang ixtiyoriy. Standart — xomashyo lotining rangi.
- Reja (`cut_qty`) dan oshsa ham saqlanadi, javobda `warning: "OVER_PLAN"` keladi.

## 4. Brak: Yaroqsiz yoki Tuzatishga

`POST /production/defect`:

```
{stage, worker_id, model_id, part_id?, qty, date,
 kind: "scrap" | "repair",
 repair_worker_id?, repair_stage?}
```

- `repair` turi tanlangan hodimga to'lovsiz ish kartasi bo'lib tushadi.
- Formula: Jarayonda = berildi − bajarildi − brak − tuzatishga.

## 5. Ombor: model × rang

```
GET /stock
  -> [{model_id, model_name, photo_url, total, by_color: [{color, qty}]}]
POST /stock/handovers
  items[] ga color: string? qo'shiladi
```

- Upakovka "done" da bir nechta rang bo'lsa, so'rovga `colors: [{color, qty}]` yuboriladi. Yig'indi `qty` ga teng bo'lishi shart, aks holda `COLOR_SUM_MISMATCH`.
- Rang kiritilmagan mahsulot "Rangsiz" bo'lib tushadi.

## 6. Xarajat turlari va kategoriyalar

Hozir ilovada DEMO (`lib/features/reference/reference_data.dart`).

```
GET/POST/PATCH/DELETE /expense-categories
  {id, kind: "market" | "other", name, is_active}
```

`POST /expenses` ga qo'shiladigan maydonlar:

```
kind, category_id,
qty?, unit?    // dona|kg|metr|pachka|g'altak
unit_price_uzs?
```

## 7. Bo'limlar sozlamasi (14-ekran)

```
GET   /departments
  -> [{stage, name, is_active, sort}]
PATCH /departments/{stage}
  {name?, is_active?, sort?}
```

## 8. Boshliq paneli va analitika

Ilovadagi "Asosiy" paneli hozir `/stats/overview` (bugun), `/production/stages` (har filial), `/payroll` va `/stock` dan yig'ib olinadi. Ishni tezlashtirish uchun bitta endpoint tavsiya qilinadi:

```
GET /stats/dashboard?filial_id&from&to -> {
  revenue_uzs, sold_qty, revenue_change_pct,
  done_by_stage: [{stage, qty}],
  by_filial: [{filial_id, name, manager_name, done_qty}],
  payroll: {earned_uzs, paid_uzs, closing_uzs},
  stock_qty, in_process_qty,
  cards: [8 ta kartochka, TZ 6-band],
  charts: {...}
}
```

"Tafsilot" (drill-down) uchun har kartochka ochilganda shu kartochka bo'yicha qatorlar keladi:

```
GET /stats/detail?metric=...&from&to&filial_id
```

## Managerlar uchun ruxsatlar (mijoz so'rovi 16.12)

Mijoz Bosh manager va Yordamchi manager Ombor bilan ishlay olsin va Statistikani ko'rsin deydi. Hozirgi server rad etadi (telefonda sinalgan, Bosh manager):

- `POST /raw-materials` (xomashyo kirimi) va `POST /expenses` -> "Bu amalga ruxsatingiz yo'q";
- `GET /stats/*` -> hech bir tab ochilmaydi.

Kerak: `head_manager` o'z filiali (1) uchun xomashyo, xarajat, ombor yozuvlari va `GET /stats/*` (profit va batch-costs bundan mustasno, ular faqat boshliq); 2- va 3-filialda faqat o'qish. `assistant_manager` ham o'z filiali uchun `GET /stats/*`.

Ruxsat berilgach ilovada `lib/core/auth/permissions.dart` ichidagi `kManagersWideAccess` ni `true` qilish yetadi.

## 10. Sotuv va sotuvchidagi tovar

`POST /sales` tovarni filial omboridan ayiradi, sotuvchiga berilgan (handover) tovardan emas. Sotuvchiga berib, keyin sotilsa, bir mahsulot ikki marta ayiriladi. Sotuv sotuvchi zaxirasidan ayirilishi kerak.

---

Savollar bo'lsa, ilova tomonidagi kod joylari yuqorida ko'rsatilgan fayllarda.
