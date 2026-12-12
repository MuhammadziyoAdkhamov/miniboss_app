# To'liq tahlil va tuzatish rejasi (2026-12-12)

Bu fayl — davom ettiruvchi AI uchun. Ishni shu yerdan, ketma-ket davom ettiring.
Har punkt tugaganda `[ ]` ni `[x]` qiling va qisqa natija yozing.

## Qoidalar (majburiy)

- Foydalanuvchi o'zbek tilida yozadi — javob o'zbekcha, qisqa. Har qadamdan keyin "% tayyor" yozing.
- `flutter test` va APK — faqat so'ralsa. Kod o'zgargach `flutter analyze` (No issues bo'lishi shart).
- Commit/push — faqat foydalanuvchi aytsa.
- Kamchilik sonini sun'iy to'ldirmang: faqat haqiqiy xato. Har xatoni avval tasdiqlang (kod/bazadan), keyin tuzating.
- Biznes qarori kerak bo'lsa — o'zingiz hal qilmang, "Ochiq savollar"ga yozing.
- Server: `ssh -o BatchMode=yes root@189.74.101.44`. Prod kod `/opt/tizimon` (git YO'Q), staging `/opt/tizimon-test`.
  - Har o'zgarishdan oldin zaxira: `tar czf /root/tizimon-backups/<nom>-$(date +%Y%m%d-%H%M%S).tgz --exclude=.venv --exclude=__pycache__ -C /opt tizimon`
  - Avval stagingda: fayl → `/opt/tizimon-test/app/...`, so'ng testlar:
    `cd /opt/tizimon-test && /opt/tizimon/.venv/bin/python -m unittest tests.test_tannarx tests.test_model_narxlar tests.test_pricing`
  - alembic'ni `.env` ni `source` qilgan shellda ishlatmang (CORS_MANBALAR buziladi).
  - Prodga qo'yish va `systemctl restart tizimon` — FAQAT foydalanuvchi ruxsati bilan.
  - Bazaga qarash: `cd /opt/tizimon && set -a; . ./.env; set +a; mysql -u"$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -e "..."` (parolni chiqarmang).
- Server kodini o'qish uchun mahalliy nusxa: serverda `tar czf /tmp/srv.tgz --exclude=.venv --exclude=__pycache__ --exclude=.env -C /opt/tizimon app alembic tests`, keyin `scp` va `tar xzf` + `chmod -R u+w`.

## 1. Bajarildi

### Ilova (Flutter) — commit qilingan
- [x] Model narxlari alohida "Narxlar" sahifasiga chiqarildi (foydalanuvchi talabi).
  - Yangi: `lib/features/catalog/presentation/model_prices_screen.dart`, route `Routes.modelPrices(id)` = `/modellar/:id/narxlar`.
  - Model formasi (`models_screen.dart`): faqat rasm, kod, nom, filial, komplekt tarkibi. Bos modelni bossa → Narxlar, bosib tursa → forma. Yangi model saqlansa → darhol Narxlar.
  - `ModelDetails` ga `keepCode` / `keepNastel` (PUT da yuborilmaydi → serverda o'zgarmaydi).
  - Tarkib o'zgarsa forma mavjud narxlarni qayta PUT qiladi (server qismlarga qayta bo'lsin).
  - Umumiy vidjetlar `FormHeader`, `FieldsCard`, `FormHint` → `model_prices_editor.dart`.
  - L10n: `modelPrices`, `tarkibFirstHint`, `openModelInfo` (ikkala arb).
- [x] XATO: bosqich narxi o'chirilsa eski narx amalda qolardi (`previous` uzatilmagan). Endi Narxlar sahifasi `toPutJson(previous: loaded)`.
- [x] XATO: sotuv oynasi qoldiqni hamma filiallar jamidan ko'rsatardi, sotuv esa bitta filialdan → "bor" deb ko'rinib, saqlashda rad. Endi `branchStockProvider(filialId)` (`sale_repository.dart`, `sale_screen.dart`).
- [x] `flutter analyze` — No issues (oxirgi o'zgarishlardan keyin qayta tekshiring).

### Server — testlar o'tdi (29/29), PRODda
- [x] `app/routers/malumotnomalar.py` (PUT /modellar/{mid}/narxlar):
  - bosqich 0 bo'lsa → amaldagi ishbay narx yopiladi, asl narx o'chadi, qo'shimcha xizmat qo'shilmaydi (avval 0+800=800 yozilardi);
  - tarkibdan chiqarilgan qismning amaldagi narxi yopiladi (avval eski narx ishchiga hisoblanaverardi).
  - Testlar: `/opt/tizimon-test/tests/test_model_narxlar.py` oxiridagi 2 ta yangi test.
- [x] `app/routers/sotuvlar.py`: 0 narxli sotuv tannarx tekshiruvidan o'tadi (`0 < narx < tannarx`), komplekt sotuvidagi kabi. Avval oddiy sotuv, sotuv tahriri va omborchining "Чиқиш"i (ichkarida narxsiz sotuv) tannarx ma'lum bo'lgach rad etilardi.
- [x] `app/services/hisobot.py`:
  - "narxsiz_sotuvlar" doim 0 edi (`narx IS NULL` sanalardi, narxsiz sotuv esa 0 bilan yoziladi) → endi `NULL yoki 0`.
  - Mato xaridi jami faqat faol matolardan edi: o'chirilgan mato xaridi chiqimdan yo'qolardi (stagingda 34 000 so'm farq tasdiqlandi) → endi hamma kirimdan.
- [x] **PRODga qo'yildi** (2026-12-12 16:05, restart, `active`, /docs 200). Zaxira: `/root/tizimon-backups/tizimon-prod-predeploy-20261212-160529.tgz`.

### Tekshirildi — xato EMAS (qayta tekshirmang)
- uvicorn `--proxy-headers` bor (login limiti IP bo'yicha to'g'ri), `DEBUG=false`, CORS faqat o'z domenlari.
- Ish yozuvlari va sotuvlar ilovada sana bo'yicha sahifalab yuklanadi (2000/1000 cheklovi muammo emas).
- Mato tarixi `mato_ombori` ruxsati bilan ochiq (KAMCHILIKLAR.md dagi 403 punkti eskirgan).
- Sotuvchiga model/ma'lumotnoma yaratish serverda yopiq (`ruxsatlar.bormi`).
- Ish yozuvi tahririda sana o'zgarmaydi (yopiq davrga ko'chirib bo'lmaydi).
- Xodim rolini oshirish (`rol_ruxsati`) to'g'ri cheklangan.
- Oylik: pul faqat to'liq komplekt qabul qilinganda (`_oylikka_eligible`) — mantiq izchil.

### Rollar va hisob zanjiri (2026-12-12 kechki bosqich)
- [x] Ish yozuvi/sotuv o'zgarsa tayyor mahsulot, mato qoldig'i va bos sonlari yangilanadi (`moliya/data/money_refresh.dart`).
- [x] Boshqaruvchi bosh sahifasidan oylik bo'limi olindi (foydalanuvchi: "narx va oylik kerakmas").
- [x] `+10 / +14 / +15` tugmalari (son maydoni ostida).
- [x] Sotuvchi "Tayyor mahsulot": to'plam + juftlashmagan qism alohida (`readyStockLines`).
- [x] Narxlar sahifasi: saqlanmagan o'zgarishda so'raydi; model o'chirilsa ro'yxatga qaytadi.
- [x] Server (PRODda, 16:19): kesishda mato turgan yozuv o'chsa mato qolgan qismga o'tadi (`routers/ish_yozuvlari.py`, `tests/test_kesish.py`, 30/30).

## 2. Ochiq savollar (foydalanuvchidan so'rang, o'zingiz o'zgartirmang)
1. **To'g'irlangan brak uchun pul**: 2026-12-09 qaror — "to'g'irlashga pul yo'q". Prod bazada `summa = soni * narx`, kod izohi "ish haqi tiklanadi" — ya'ni hozir to'g'irlangan donaga pul to'lanadi. Qaysi biri to'g'ri?
2. **Sotuvchi (id 15) akkauntida filial yo'q** → ilova "Akkauntga filial biriktirilmagan" deydi, sota olmaydi. Qaysi filialga biriktirilsin?
4. Admin ish yozuvlarida summani ko'rsinmi? Talab: "kim yozgani va summasi bilan", server esa narx/summani faqat bosga beradi (`NARX_KORADI`).
3. Omborchi "Чиқиш" katalog sotuv narxi bo'lsa shu narx bilan sotuv (tushum) bo'lib yoziladi, bo'lmasa narxsiz. Shunday qolsinmi?

## 3. Qolgan reja (ketma-ket)

### 3a. Server (har faylni o'qing, xatoni tasdiqlang, stagingda tuzating)
- [x] `routers/ombor.py` mato harakatlari: ilova faqat moliya ro'yxati uchun 500 tasini oladi, jami summa serverning yig'ma hisobidan — xato emas.
- [x] `services/hisobot.py` — 2 xato tuzatildi (yuqorida). `tannarx.py` narxsiz sotuvni to'g'ri (`sold_price > 0`) sanaydi.
- [x] `routers/hisobotlar.py` — xato topilmadi.
- [x] `routers/bos_kassa_dashboard.py` — "bugun yakunlangan" UTC sanasi bilan solishtirilardi (00:00–05:00 Toshkent noto'g'ri kun) → Toshkent kun chegarasi. STAGINGda. Ilova bu endpointni ishlatmaydi.
- [x] `routers/oylik.py` — xato topilmadi. Server bo'ylab boshqa UTC/sana xatosi yo'q; javoblardagi vaqtlar `UtcVaqt` (Z bilan).
- Eslatma: ilova ishlatmaydigan endpointlar: `/ish-topshiriqlari*`, `/panel/bos/kassa`, `/asosiy-ombor*`, `/ombor-xarid*` — past ustuvorlik.
- [x] `services/tannarx.py` — xato topilmadi. Prod DB foydalanuvchisida DELETE huquqi bor.
- [x] `services/ish_zanjiri.py` — xato yo'q (READ COMMITTED + bo'lim qatorlari qulflanadi). `ish_topshiriqlari` ni ilova ishlatmaydi.
- [x] `services/buyurtma.py` — XATO: "tayyor/sotildi" qismlar yig'indisi edi (2 qismli model ikki barobar) → komplektda (min). STAGINGda + `tests/test_buyurtma.py`.
- [ ] `routers/asosiy_ombor.py`, `routers/ombor_xarid.py`, `routers/ombor_qoshimcha.py`, `services/ombor_xarid.py`.
- [x] `routers/auth.py` — xato yo'q. `routers/sync.py` — XATO: `/ombor/qaytdi` offline ro'yxatda yo'q edi (mato qaytarish 403) → qo'shildi. STAGINGda + `tests/test_sync_yollar.py`.
- [ ] `routers/bolimlar.py`, `routers/qarzlar.py`, `routers/filiallar.py`, `routers/ish_rasmlari.py`, `routers/rasmlar.py`, `routers/audit.py`.

### 3b-natija (UI, bajarildi)
- [x] XATO: sotuvchi bosh sahifasida "Tayyor mahsulot" qismlar yig'indisi edi → `stockSetsByColor` (`sale_models.dart`, `seller_section.dart`).
- [x] XATO: zakaz tarkibi qatorlarida tanlanmagan tur nomi chiqardi (`order_detail_screen.dart`).
- [x] Tekshirildi, xato emas: o'chirishlarda tasdiq bor; ichki sahifalarda orqaga tugma bor; Tahlil ekrani komplektda sanaydi (`collapseSets`). `Routes.department` ga hech qayerdan o'tilmaydi (o'lik route).

### 3b. Ilova UI (har ekranni o'qing: chalkash oqim, takror tugma, o'chirishda tasdiq yo'q, orqaga tugma yo'q, noto'g'ri son)
- [ ] Bos: `home/presentation/boss_overview.dart` + `boss/*`, `boss_drawer.dart` (Hisobotlar / Tahlil / Filiallar takrorlanmasinmi?).
- [ ] `ish_yozish/presentation/*` (work_screen, color_qty_sheet*, today_entries, worker_history).
- [ ] `sotuv/presentation/*` (sale_screen, sales_screen).
- [ ] `ombor/presentation/fabric_screen.dart`, `xarajat/presentation/expenses_screen.dart`.
- [ ] `buyurtma/presentation/*`, `oylik/presentation/salary_screen.dart`, `moliya/presentation/*`.
- [ ] `xodimlar/presentation/staff_screen.dart`, `brak/*`, `profil/*`, `sync/presentation/outbox_screen.dart`.
- [ ] `catalog/presentation/model_photo.dart`, `hisobot/presentation/analytics_screen.dart`.

### 3c. Ilova ma'lumot qatlami
- [ ] `ish_yozish/data/work_repository.dart` (1304 qator), `moliya/data/*`, `oylik/data/*`, `core/sync/*`, `data/local/database.dart`.

### 3d. Yakun
- [ ] `flutter analyze` → No issues.
- [ ] Topilgan/tuzatilganlar ro'yxatini shu faylga yozing; foydalanuvchiga qisqa hisobot + ochiq savollar + prodga qo'yish ruxsati.
- [ ] Commit — faqat foydalanuvchi aytsa.
