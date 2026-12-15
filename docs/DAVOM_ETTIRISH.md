# MiniBoss — davom ettirish uchun (2026-12-15)

Bu faylni yangi akkaunt/sessiyadagi Claude'ga bering: "docs/DAVOM_ETTIRISH.md ni o'qi va davom et".

## Loyiha
- Flutter ilova, branch **`tz-v2`** (yangi ilova 2.x, yangi `/api/v1`). `main` ga tegilmaydi.
- Talablar: `docs/TZ.md`. Tekshiruv ro'yxati: `docs/TEKSHIRUV.md`. Eski ilova kodi faqat namuna uchun: `legacy/`.
- Server (prod): `https://189-74-101-44.sslip.io/api/v1`.
- Egasi o'zbekcha yozadi — javoblar o'zbekcha, qisqa.

## Hozirgi holat
- Oxirgi versiya **2.0.4** (commit 709477e), hammasi push qilingan.
- APK: `release/miniboss-2.0.4.apk` (gitda yo'q, faqat kompyuterda).
- `flutter analyze` toza, 42 test o'tadi.
- Qilingan: iOS ko'rinish (CupertinoTabBar, segment filtrlar, iOS qidiruv, ro'yxatlar `GroupRow` qatorida, formalar oq guruh kartada, iOS sana barabani), yozuvlar kattaroq, › strelkalar olib tashlangan, ish sahifasi (bosqich kartalari) kattaroq, "orqaga" ilovani yopmaydi, sekin internet uchun timeout uzaytirilgan.
- Qo'llanma PDF: `docs/qollanma/MiniBoss_qollanma.pdf`.

## Egasi hali qoniqmagan — keyingi ishlar
Egasi: "eski versiyada oynalar katta, aniq, tushunarli, qulay edi, mayda yozuvlar emasdi". Asosiy maqsad — eski ilova (`legacy/`, GitHub `main`) dagidek katta va qulay iOS ko'rinish.
1. Oylik va hodim tafsiloti ekranlari — katta raqamlar, iOS qatorlar.
2. "Bajarildi" va "Brak" oynalari (`lib/features/batches/presentation/stage_sheets.dart`) — pastdan chiquvchi, katta tugmalar.
3. Model formasi — iOS almashtirgichlar (CupertinoSwitch).
4. Qulaylik: bosh ekrandagi bosqich kartasi bosilsa shu bosqich ishlari ochilsin; oxirgi tanlovlarni eslab qolish.
5. Serverda hali tekshirilmagan: statistika JSON shakli, o'chirilgan bosqichlar, oylik `totals` kalitlari, sotuvda `cancelled` holati.

## Qoidalar (muhim)
- Parollarni hech qayerga yozmang, commit qilmang. Ilovaga egasi o'zi kiradi.
- Prod serverda ma'lumot qo'shish/o'chirishdan oldin so'rang.
- `flutter test` ni har o'zgarishda emas, so'ralganda ishlating; `flutter analyze` yetarli.
- APK ni faqat egasi "APK yig'" desa yig'ing. Aks holda telefonda `flutter run` + hot reload.
- APK buyrug'i: `flutter build apk --release --dart-define=API_URL=https://189-74-101-44.sslip.io/api/v1`, so'ng `build\app\outputs\flutter-apk\app-release.apk` ni `release\miniboss-<versiya>.apk` ga nusxalang. Versiyani `pubspec.yaml` da oshiring.
- Push qilishdan oldin: `git fetch origin tz-v2` va `git rebase origin/tz-v2`. Force-push yo'q.
- Bir vaqtda faqat **bitta** sessiya ishlasin (ikki sessiya parallel ishlaganda konflikt va takror ish bo'ldi).
