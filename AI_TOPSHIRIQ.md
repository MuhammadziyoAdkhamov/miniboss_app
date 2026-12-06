# AI UCHUN TOPSHIRIQ — mini BOSS (Tikuv sexi) Flutter ilovasi

Sen bu loyihaning davomchisisan. Quyidagi hujjatni **boshidan oxirigacha o'qib chiq**, keyin tartib bilan bajar.
Bu hujjatda hamma narsa aniq yozilgan. **O'zingdan taxmin qilma.** Aniq bo'lmagan joyda to'xta va foydalanuvchidan so'ra.

Loyiha papkasi: `c:\Users\TheMillionaire\Downloads\MY_QUESTs\miniboss\miniboss` (Windows, PowerShell; `&&` ishlamaydi, `;` ishlat).
Manba hujjatlar (loyihadan tashqarida, foydalanuvchi bergan): `flutter_qollanma.md` (API qo'llanma), `openapi.json` (115 endpoint), `mini_boss_dizayn.pdf` (24 ekran dizayni). Ularni foydalanuvchidan so'rab ol va loyiha ichidagi `docs/` papkasiga ko'chir. Hamma API maydon nomlari shu fayllarda; **maydon nomini o'ylab topma, `openapi.json` dan ol**.

---

## 0. ENG MUHIM QOIDALAR (buzma)

1. **Har bir ish bo'lagidan keyin** ikkala buyruqni ishga tushir va natijani ko'r:
   `flutter analyze` → "No issues found!" bo'lishi shart. `flutter test` → hammasi o'tishi shart.
   Xato chiqsa: xato matnini o'qi, sababini top, tuzat. `// ignore` yozib yashirma, lint'ni o'chirma.
2. Bir vaqtda **bitta** bosqichni qil. Bosqich tugamaguncha keyingisiga o'tma.
3. **Generatsiya qilingan fayllarni qo'lda tahrirlama:** `lib/data/local/database.g.dart`, `lib/l10n/app_localizations*.dart`, `lib/l10n/app_uz.arb`.
4. **Pul va miqdor — faqat `Decimal`** (`package:decimal`). `double` ishlatma. Serverdan pul **matn** (`"90000.00"`) bo'lib keladi: `dec(json['summa'])` (`core/utils/format.dart`). Ko'rsatish: `fmtNum(...)` + " сўм".
5. **Vaqt** (`yaratilgan`, `yangilangan`...) — UTC: `parseUtc(s)` (toLocal). **Sana** (`sana`, `muddat`, `boshlanish`...) — kalendar kun, **o'girma**: `parseDay(s)`. API'ga sana yuborish: `apiDate(d)`. Bugun: `tashkentToday()`.
6. **Narx va summa maydonlari faqat `bos` rolida keladi**; boshqa rollarda maydon **umuman yo'q** (null emas). Model sinflarida bu maydonlar `nullable` bo'lsin va UI'da `null` bo'lsa ko'rsatilmasin. Admin/sotuvchi/tikuvchiga narx kiritish maydonini **ko'rsatma**.
7. Foydalanuvchiga ko'rinadigan **har bir matn ARB faylidan** olinadi (6-bo'lim). Kodga qattiq yozilgan matn (`Text('Saqlash')`) taqiqlangan. Istisno: "mini BOSS" brend nomi.
8. Serverdan kelgan matnni (xato `detail`, model nomi, rang nomi, xodim ismi) ekranga chiqarishda **`context.tr(matn)`** orqali o't (lotin tanlansa o'giradi).
9. Kodda **izoh (komment) yozma**, ishlatilmaydigan kod va `TODO` qoldirma.
10. Yangi paket qo'shma. Kerakli hammasi `pubspec.yaml` da bor. Kerak bo'lib qolsa, foydalanuvchidan so'ra.
11. Riverpod **3.x** API: `Notifier`, `AsyncNotifier`, `NotifierProvider`, `FutureProvider`, `StreamProvider`, `Provider`. **`StateProvider`, `StateNotifier` ishlatma** (3.x da asosiy importda yo'q). `ref.listen(p, (_, _) {...})` yoki `(prev, next)`.
12. `go_router` 18: `context.go('/yol')`, `context.push('/yol')`, `context.pop()`. Yangi marshrutni `lib/core/router/app_router.dart` ga qo'sh va `Routes` klassiga konstanta yoz.
13. Rangni shaffoflash: `color.withValues(alpha: 0.4)` (`withOpacity` eskirgan).
14. Drift sxemasini (`database.dart` jadvallarini) **o'zgartirma**. Hamma server ma'lumoti `SyncRows` ga JSON ko'rinishida yoziladi. Agar baribir o'zgartirsang: `dart run build_runner build --delete-conflicting-outputs` va `schemaVersion` ni oshir.
15. Biror narsani bajarib bo'lmasa yoki server javobi hujjatga mos kelmasa — **to'xta va foydalanuvchiga ayt**. Yashirin "vaqtinchalik yechim" yozma.

---

## 1. FOYDALANUVCHIDAN SO'RASH KERAK (boshlashdan oldin)

Quyidagilarsiz sinab ko'rib bo'lmaydi. Birinchi xabaringda so'ra:
1. Backend server ishlayaptimi? Manzili qanday (`http://IP:8000`)? (Ilovada kirish ekranidagi "server" tugmasi orqali kiritiladi.)
2. Test hisoblar: har bir rol uchun telefon (`+998XXXXXXXXX`) va parol: **bos, admin, sotuvchi, tikuvchi**.
3. `flutter_qollanma.md`, `openapi.json`, `mini_boss_dizayn.pdf` fayllarining joyi.
4. Qaysi qurilmada sinaymiz: Android emulyator, haqiqiy telefon, Windows?

Server yo'q bo'lsa ham kod yozishni davom ettir, lekin "serverda sinalmadi" deb ochiq ayt.

---

## 2. HOZIRGI HOLAT

**UI qismi to'liq tayyor** va demo ma'lumot bilan ishlaydi (`flutter analyze` toza, 69 ta test o'tadi). Kirish ekranida (debug rejimda) "Намойиш режими" — 4 rol (bos, admin, sotuvchi, tikuvchi) bilan serversiz kirish mumkin. Qolgani — **backend ulash**.

### Arxitektura
- Feature-first: `lib/features/<f>/{data,domain,presentation}`. Ekranlar faqat **provider** orqali o'qiydi/yozadi; hech qayerda `DemoStore`ga to'g'ridan-to'g'ri murojaat yo'q.
- Har bir feature'da `abstract class XRepository` + `DemoXRepository` (xotirada, `lib/data/demo/demo_store.dart`) + `xRepositoryProvider`. **Backend ulash = faqat shu provider'ni API/sync implementatsiyasiga almashtirish**; ekranlar o'zgarmaydi.
- Demo repolar `demoDeps(ref)` orqali `demoVersionProvider`ni kuzatadi: har yozishdan keyin `notify()` — bog'liq provider'lar yangilanadi. API versiyasida buning o'rniga `ref.invalidate(...)` yoki sync oqimi (Stream) ishlatiladi.
- Ekran kiritgan xato `ApiException` bo'lsa `context.toastError(e)` ko'rsatadi (400 `detail` matni `context.tr` bilan lotinlashadi).
- Marshrutlar: `lib/core/router/routes.dart`, rol cheklovlari `app_router.dart` ichidagi `_access` jadvalida (server 403 qaytarishi baribir asosiy himoya).
- Moslashuvchan qobiq: `lib/core/widgets/adaptive_scaffold.dart` (`AppShell`, `destinationsFor`): kenglik ≥ 720 → NavigationRail, aks holda NavigationBar (+ "Яна" menyusi).
- Umumiy vidjetlar: `core/widgets/kit.dart` (ChoiceGroup, SectionCard, QtyStepper, AsyncValueView, Pill, TileGrid, GoldTile, BigGoldAction...), `core/widgets/ui.dart`.

### Repozitoriylar — almashtiriladigan joylar
| Repository (provider) | Fayl | Demo → API |
|---|---|---|
| `catalogRepositoryProvider` | `core/data/catalog_repository.dart` | model/tur/rang/o'lcham → ma'lumotnoma ro'yxatlari |
| `workRepositoryProvider` | `features/ish_yozish/data/work_repository.dart` | bo'limlar, ishchilar, ish yozuvlari (qo'shish / faqat bugunni o'zgartirish va o'chirish), `departmentDay`, `myWork` |
| `saleRepositoryProvider` | `features/sotuv/data/sale_repository.dart` | tayyor mahsulot qoldig'i, mijozlar, sotuv (400: omborda yetarli emas), tahrir/o'chirish (bos) |
| `fabricRepositoryProvider` | `features/ombor/data/fabric_repository.dart` | mato qoldig'i; keldi / bichuvga / brak (narx faqat bos) |
| `salaryRepositoryProvider` | `features/oylik/data/salary_repository.dart` | davrlar, oylik hisoboti, bonus/jarima (yopiq davrda 400), to'lov, davrni yopish/ochish, "mening oylig'im" |
| `orderRepositoryProvider` | `features/buyurtma/data/order_repository.dart` | buyurtmalar, yaratish, holat |
| `staffRepositoryProvider` | `features/xodimlar/data/staff_repository.dart` | xodimlar CRUD (parol, bloklash, "hamma qurilmadan chiqarish" hozir faqat toast — API kerak) |
| (yo'q) profil | `features/profil/presentation/profile_screen.dart` | hozir `authProvider.updateUser(...)` bilan faqat lokal; API `PATCH /me` ga ulanadi. Parol/PIN o'zgartirish tugmalari hozir `serverNotConnected` toast |
| (yo'q) Excel | salary/reports ekranlari | hozir toast `excelDone`; API'dan fayl yuklab saqlash kerak |

Demo rejim `AuthLoggedIn(demo: true)`: serverga hech narsa ketmaydi (`refreshProfile`, `logout` demo'da lokal). Haqiqiy login bilan demo repolar o'rniga API repolar ishlatilishi kerak — `authProvider`ning `demo` bayrog'iga qarab emas, provider'larni **butunlay almashtirib** (demo faqat `kReleaseMode == false` da qoladi yoki olib tashlanadi).

### Ma'lum kamchiliklar
1. Android sozlamalari yo'q (A bosqich).
2. `/sync/pull` jadval nomlari faqat qisman ma'lum (B bosqich) — ishlayotgan serverdan aniqlash kerak.
3. Narx/summa maydonlari demo'da `bos` uchun ko'rsatiladi; API modelida ham nullable bo'lsin.
4. Rasm (avatar yuklash) ekranlari hali yo'q (I bosqich).
5. Audit, narxlar jadvali va bo'limlar boshqaruvi (M bosqich) UI'da yo'q.

---

## 3. BOSQICHLAR (shu tartibda)

Har bir bosqich oxirida: `flutter analyze` + `flutter test` → toza. Keyin 4-bo'limdagi umumiy tekshiruv.

---

### A. Platforma sozlamalari (15 daqiqa)

Android'da bu qadamsiz ilova serverga ulana olmaydi.

1. `android/app/src/main/AndroidManifest.xml` (asosiy, `src/main`):
   - `<manifest>` ichiga (`<application>` dan oldin):
     `<uses-permission android:name="android.permission.INTERNET"/>`
     `<uses-permission android:name="android.permission.CAMERA"/>`
   - `<application ...>` tegiga: `android:usesCleartextTraffic="true"` (hozir server `http://`; HTTPS bo'lgach olib tashlanadi).
2. `android/app/build.gradle.kts`: `minSdk = 23` (agar `flutter.minSdkVersion` 23 dan kichik bo'lsa). `flutter_secure_storage` shuni talab qiladi.
3. iOS ishlatilmaydi (hozircha) — tegma.
4. Windows: `flutter doctor` da "Visual Studio — Desktop development with C++" bo'lishi kerak; Windows sozlamalarida "Developer Mode" yoqilgan bo'lishi kerak (aks holda plaginlar symlink xatosi beradi). Foydalanuvchiga ayt.
5. Tekshiruv: `flutter build apk --debug` xatosiz tugasin (yoki kamida `flutter analyze`).

---

### B. Sync qatlami (eng xavfli qism — ehtiyotkor bo'l) (40 daqiqa)

Maqsad: ma'lumot lokal bazada turadi, ekranlar bazadan o'qiydi, internet kelsa avtomatik yangilanadi, offline yozilganlar navbatdan ketadi.

Yaratiladigan fayllar (`lib/core/sync/`):

#### B1. `sync_tables.dart`
```dart
abstract final class SyncTable {
  static const models = 'modellar';
  static const productTypes = 'mahsulot_turlari';
  static const colors = 'ranglar';
  static const sizes = 'razmerlar';
  static const customers = 'mijozlar';
  static const sales = 'sotuvlar';
  static const workLogs = 'ish_yozuvlari';
}
```
Qo'llanmada faqat `modellar` va `ish_yozuvlari` aniq ko'rsatilgan; qolganlari `openapi.json` dagi nomlardan olingan **taxmin**.
**Server ishga tushgach**: `/sync/pull` javobidagi `jadvallar` kalitlarini chop et (`debugPrint`), haqiqiy nomlarni shu faylga yoz. Boshqa joyda jadval nomini qattiq yozma — faqat shu konstantalar.

#### B2. `sync_service.dart`
`SyncService` (konstruktor: `Ref`). Metodlar:

- `Future<void> syncAll()` — agar allaqachon ishlayotgan bo'lsa qaytadi (`_busy` bayrog'i); aks holda `push()` keyin `pull()`.
- `Future<void> push()`:
  1. `db.pendingOutbox()` (eng ko'pi 200 ta, tartib bilan).
  2. Bo'sh bo'lsa qaytadi.
  3. `POST /sync/push` body: `{"amallar": [{"id": opId, "usul": method, "yol": path, "malumot": jsonDecode(body) yoki null}]}`.
  4. Javobdagi `natijalar` har biri uchun: `holat == 'ok'` → `db.removeOp(id)`; `'rad_etildi'` → `db.rejectOp(id, javob['detail'].toString())`; `'xato'` → tegma (keyin qayta uriniladi).
  5. So'rovning o'zi yiqilsa (`DioException`, internet yo'q/503) — hech narsaga tegma.
- `Future<void> pull()`:
  1. `kursor = await db.getMeta('kursor')`.
  2. Tsikl: `GET /sync/pull` (`kursor` bo'lsa query'ga qo'sh).
  3. Javobdan: `jadvallar` (`Map<String, List>`), `ochirilganlar` (`Map<String, List<int>>`), `keyingi_kursor`, `yana_bor`.
  4. **Bitta tranzaksiyada** (`db.transaction`): har bir jadval uchun — qatorda `ochirilgan != null` bo'lsa `db.deleteRows(jadval, [id])`, aks holda `db.upsertRows(jadval, [(id, jsonEncode(qator))])`; `ochirilganlar` dagi id'larni o'chir; **shu tranzaksiyada** `db.setMeta('kursor', keyingi_kursor)`.
  5. `yana_bor == true` bo'lsa darhol takrorla, aks holda tugat.
  6. `keyingi_kursor` ni **hech o'zgartirma**.
- `Future<void> loadReference()` — `GET /malumotnomalar`; javobning 4 ta kaliti (`modellar`, `mahsulot_turlari`, `ranglar`, `razmerlar`) ni `SyncTable.*` nomlari ostida `db.upsertRows` bilan yoz. Sabab: internet bo'lmasa ham tanlash ro'yxatlari ishlasin. Ilova ochilganda va har pull'dan keyin chaqir.

Hamma metodlar `ApiException` ni ichkarida ushlab, ilovani yiqitmasligi kerak (sync fon jarayoni).

#### B3. `ws_client.dart`
- URL: `'${settings.wsUrl}/ws?token=$accessToken'` (`web_socket_channel`).
- `"ping"` ni har 30 soniyada yubor; `"pong"` ni e'tiborsiz qoldir.
- `{"tur":"ozgarish"}` kelsa — **debounce 1.5 soniya** bilan `syncAll()`.
- Uzilganda: agar `closeCode == 4001` — token eskirgan: oddiy `dio.get('/auth/men')` ni chaqir (interceptor tokenni yangilaydi), keyin qayta ulan. Boshqa sabab — 1, 2, 4, 8... (eng ko'pi 30) soniya kutib qayta ulan.
- `stop()` — taymerlarni to'xtat, kanalni yop.

#### B4. `sync_controller.dart` (provider)
- `syncProvider` — `SyncService` va `WsClient` ni boshqaradi; holat: `online` (bool), `pendingCount` (Outbox soni).
- Ishga tushirish qoidasi: `authProvider` `AuthLoggedIn` bo'lganda (qulf holatida ham) `start()`; boshqa holatda `stop()`.
- `connectivity_plus` o'zgarsa va internet **paydo bo'lsa** → `syncAll()` va WS qayta ulanishi.
- `start()` da darhol `loadReference()` + `syncAll()`.
- `app.dart` ichida `ref.listen(authProvider, ...)` orqali ulanadi (yoki `MiniBossApp.build` ichida `ref.watch(syncProvider)`).

#### B5. `offline_writer.dart` — **hamma yozish amallari shu orqali o'tadi**
```dart
sealed class WriteResult { const WriteResult(); }
class Sent extends WriteResult { const Sent(this.data); final Object? data; }
class Queued extends WriteResult { const Queued(); }

class OfflineWriter {
  OfflineWriter(this._ref);
  final Ref _ref;

  Future<WriteResult> send(String method, String path, Map<String, dynamic>? body) async {
    try {
      final r = await apiCall(() => _ref.read(dioProvider).request(path, data: body, options: Options(method: method)));
      _ref.read(syncProvider.notifier).requestSync();
      return Sent(r.data);
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      await _ref.read(databaseProvider).enqueue(const Uuid().v4(), method, path, body == null ? null : jsonEncode(body));
      return const Queued();
    }
  }
}
final offlineWriterProvider = Provider((ref) => OfflineWriter(ref));
```
**Faqat** quyidagi amallar offline navbatga tushadi (qo'llanma 8-bo'lim): `POST /mijozlar`, `POST/PUT/DELETE /sotuvlar...`, `POST/PUT/DELETE /ish-yozuvlari...`, `POST /ombor/mato-kirim|bichuvga|brak`, `PUT/DELETE /ombor/mato-harakatlari/{id}`. Boshqa yozishlar (xodim, narx, oylik, buyurtma, rasm) uchun `OfflineWriter` ishlatma — to'g'ridan `dioProvider` + `apiCall`; internet yo'q bo'lsa xatoni (`errNetwork`) ko'rsat.

**`uuid` qoidasi (xatosiz bajar):** forma ochilganda `const Uuid().v4()` ni **bir marta** yarat va holatda saqla. Yuborishda shu uuid ketadi. Internet xatosi yoki xato javobdan keyin **yangisini yaratma** (qayta urinsa ikki marta yozilmasligi uchun shu kerak). Faqat muvaffaqiyatdan (`Sent`/`Queued`) keyin yangisini yarat.

Offline qoidalari:
- Offline yaratilgan mijozga sotuv: `mijoz_id` o'rniga `"mijoz_uuid"`.
- Hali yuborilmagan yozuvni tahrirlash/o'chirish: ro'yxatda "Юборилмаган" belgisi bilan ko'rsat, `PUT/DELETE` tugmalarini **yashir** (server id yo'q).
- `sana` ni yubormang (server o'zi qo'yadi; offline'da 3 kungacha orqaga qabul qiladi).

#### B6. "Юборилмаганлар" ekrani
`db.watchOutbox()` dan: `holat == 'kutmoqda'` — kutmoqda belgisi; `'rad_etildi'` — qizil, `error` matni (`context.tr`), tugmalar: "O'chirish" (`removeOp`). Marshrut: `/outbox`. Bosh sahifa va profil ekranidagi "offline / N ta yuborilmagan" belgisidan ochiladi.

#### B7. Ma'lumotnoma repozitoriysi (`lib/core/data/reference.dart`)
Oddiy model sinflari: `ModelItem(id, nomi, faol, rasmUrl, rasmKichikUrl)`, `ProductType(id, nomi, faol)`, `ColorItem(id, nomi, hexKod, faol)`, `SizeItem(id, nomi, tartib, faol)`. `fromJson` — maydon nomlari `openapi.json` dagi `ModelOut`, `MahsulotTuriOut`, `RangOut`, `RazmerOut` dan.
Provayderlar: `StreamProvider` — `db.watchTable(SyncTable.models)` → JSON decode → `faol == true` filtr → nom bo'yicha (razmer — `tartib` bo'yicha) saralash.

**B bosqichi tugaganda tekshiruv:** server bor bo'lsa — kirib, `loadReference()` va `pull()` xatosiz o'tishi, `SyncRows` to'lishi kerak. Server yo'q bo'lsa — kamida `flutter analyze` toza va `SyncService` uchun unit-test (soxta `AppDatabase(NativeDatabase.memory())` bilan Outbox → `rejectOp/removeOp` mantig'i) yoz.

---

### O. Yakuniy sayqal va tekshiruv (30 daqiqa)

1. Hamma ro'yxatda: bo'sh holat (`noData`), yuklanish, xato + qayta urinish.
2. Katta ekran (>= 720): kontent maksimal kengligi, yon panel; telefonda bitta ustun. Planshet va Windows'da yon panel (`NavigationRail`).
3. `flutter analyze` — 0 xato; `flutter test` — o'tadi.
4. Qo'lda tekshiruv ro'yxati (har bir rol uchun kirib, shu ishlarni bajar):
   - [ ] Kirish → PIN o'rnatish → ilovani yopib ochish → PIN so'rashi
   - [ ] 5 marta xato PIN → chiqarib yuborilishi
   - [ ] Boshqa foydalanuvchi bilan kirsa avvalgisining ma'lumoti ko'rinmasligi
   - [ ] Til almashtirish (kirill ↔ lotin): barcha ekran va server xatolari o'zgaradi
   - [ ] Internetni o'chirib sotuv/ish yozish → "navbatga qo'shildi" → internet kelganda avtomatik ketishi → "Юборилмаганлар" bo'sh
   - [ ] Ikki qurilmada: biri yozsa, ikkinchisida (WS signal) 1–3 soniyada ko'rinishi
   - [ ] Narx maydonlari faqat bosda ko'rinishi
   - [ ] 400/403/409/423 xatolarida server `detail` matni ko'rinishi
   - [ ] Rasm yuklash va ro'yxatda kichik rasm
   - [ ] Excel yuklab ochilishi (bos)
5. Natijani foydalanuvchiga: nima tayyor, nima **sinalmadi** (server yo'q bo'lsa), ma'lum kamchiliklar — halol yoz.

---

## 4. HAR BIR EKRAN UCHUN KOD SHABLONI (shunga o'xshatib yoz)

**Model** (`domain/`): oddiy sinf, `fromJson`, pul — `Decimal`:
```dart
class Customer {
  const Customer({required this.id, required this.uuid, required this.name, this.phone});
  final int id; final String uuid; final String name; final String? phone;
  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
      id: j['id'] as int, uuid: j['uuid'] as String, name: j['nomi'] as String, phone: j['telefon'] as String?);
}
```
**Repozitoriy** (`data/`):
```dart
class CustomerRepository {
  CustomerRepository(this._dio);
  final Dio _dio;
  Future<List<Customer>> list({String? query}) => apiCall(() async {
        final r = await _dio.get('/mijozlar', queryParameters: {if (query != null && query.isNotEmpty) 'qidiruv': query});
        return (r.data as List).map((e) => Customer.fromJson(e as Map<String, dynamic>)).toList();
      });
}
final customerRepositoryProvider = Provider((ref) => CustomerRepository(ref.watch(dioProvider)));
```
**Provayder + ekran** (`presentation/`):
```dart
final customersProvider = FutureProvider.autoDispose.family<List<Customer>, String>(
    (ref, q) => ref.watch(customerRepositoryProvider).list(query: q));

class CustomerPicker extends ConsumerWidget {
  const CustomerPicker({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(customersProvider(''));
    return AsyncView(value: async, builder: (items) => ListView(children: [for (final c in items) ListTile(title: Text(context.tr(c.name)))]));
  }
}
```
**Yozish** (forma): `ConsumerStatefulWidget`; `final _uuid = const Uuid().v4()` ni `initState`da; tugma bosilganda:
```dart
setState(() => _busy = true);
try {
  final res = await ref.read(offlineWriterProvider).send('POST', '/sotuvlar', body);
  if (!mounted) return;
  context.toast(res is Queued ? context.l10n.queued : context.l10n.saved);
  _resetForm();
} catch (e) {
  if (mounted) context.toastError(e);
} finally {
  if (mounted) setState(() => _busy = false);
}
```

---

## 5. KO'P UCHRAYDIGAN XATOLAR (oldini ol)

| Xato | To'g'risi |
|---|---|
| `double` bilan pul | `Decimal`; JSON ga yuborganda `.toString()` |
| `DateTime.parse(sana).toLocal()` | Faqat vaqt (`...Z`) uchun `toLocal`; sana uchun emas |
| 422 olish | Taqiqlangan maydon yuborilgan (`narx`, `sana`, `yozgan_id`...) yoki ortiqcha maydon — `additionalProperties: false`. Faqat `openapi.json` dagi maydonlarni yubor; `null` ixtiyoriylarni yubormaslikni afzal ko'r |
| Qayta urinishda ikki marta yozilishi | `uuid` forma hayotida **bitta**; qayta urinishda yangilama |
| Matn kodga yozilgani | ARB'ga ko'chir |
| Server matni kirillcha chiqib qolishi (lotin rejimida) | `context.tr(...)` |
| Generatsiya fayli tahrirlangani | Manbani (`.arb`, `database.dart`) o'zgartirib qayta generatsiya qil |
| `ref.read` ni `build` ichida ishlatish | `build` ichida `ref.watch`, hodisada (`onPressed`) `ref.read` |
| `context` dan async'dan keyin foydalanish | `if (!mounted) return;` (yoki `context.mounted`) |
| Android'da internet yo'q | A bosqich (INTERNET + cleartext) |
| `StateProvider` topilmasa | Riverpod 3.x: `NotifierProvider` yoz |
| 401 da cheksiz tsikl | Interceptor `/auth/` yo'llarini va `extra['retried']` ni o'tkazib yuboradi — o'zgartirma |

---

## 6. TUGATISH MEZONI

Hammasi tayyor deyish uchun:
1. `flutter analyze` → `No issues found!`
2. `flutter test` → hammasi o'tdi
3. 3-bo'lim A–O bosqichlari bajarilgan
4. 3.O dagi qo'lda tekshiruv ro'yxati kamida bitta haqiqiy serverda o'tkazilgan (o'tkazilmagan bandlar ochiq yozilgan)
5. `AI_TOPSHIRIQ.md` dagi "Ma'lum kamchiliklar" bo'limi yangilangan (nima qoldi)
