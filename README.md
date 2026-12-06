# mini BOSS

Tikuv sexi uchun ilova: ish yozish, sotuv, mato ombori, oylik, buyurtmalar, xodimlar va hisobotlar.
Rollar: boshliq, boshqaruvchi, sotuvchi, tikuvchi. Til: oʻzbekcha (kirill / lotin).

## Ishga tushirish

```
flutter pub get
flutter run
```

Server boʻlmasa — kirish ekranidagi «Namoyish rejimi» (debug yoki DEMO yigʻmada).

## Release APK

```
flutter build apk --release                         # ish uchun: demo kirish yoʻq
flutter build apk --release --dart-define=DEMO=true # sinov uchun: demo kirish bor
```

Tayyor fayllar: `release/miniboss-<versiya>.apk` va `release/miniboss-<versiya>-DEMO.apk`.
Hozircha debug kalit bilan imzolanadi: yangilanishlarni shu kompyuterdan yigʻing (boshqa kalit bilan imzolangan APK eski ilova ustiga oʻrnatilmaydi).

## Tekshiruv

```
flutter analyze
flutter test
```

`test/shots/` — har bir ekranning surati (`flutter test test/zz_shots_test.dart --update-goldens`).

## Tarjima

Manba — `lib/l10n/app_uz_Cyrl.arb`. Lotin varianti avtomatik:

```
dart run tool/gen_latin_arb.dart
flutter gen-l10n
```

Batafsil reja va qoidalar — `AI_TOPSHIRIQ.md`.
