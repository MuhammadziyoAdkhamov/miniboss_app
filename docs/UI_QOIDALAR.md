# UI ishlari: umumiy qoidalar (har bir UI promptida o'qiladi)

Flutter ilovasi "mini BOSS": bolalar kiyimi tikuv sexi. Kod izohlari o'zbekcha (lotin yozuvida).
Vazifa: ekranlarni tushunarli, sifatli va tartibli qilish. **Faqat UI/UX o'zgaradi.** Biznes logika, API chaqiruvlari, provider, repository, domain modellar, hisob-kitoblar va state'ga tegilmaydi.

## Ish tartibi
- To'g'ridan-to'g'ri asosiy repoda, `main` branchida ishlang. Worktree va yangi branch ochmang.
- Faqat o'z bo'limingizdagi fayllarni o'zgartiring.
- Tugagach bitta commit qiling, oxiri `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` qatori bilan.
- Push qilmang.

## Uslub
- Mijoz tasdiqlagan iOS uslubi saqlanadi: #F2F2F7 fon, oq guruhlangan ro'yxatlar, tizim ko'k rangi, Cupertino ikonkalar. Boshqa uslubga o'tkazilmaydi.
- **Tayyor komponentlardan foydalaning:**
  - `lib/core/widgets/kit.dart`: GroupSection, GroupRow, IconBadge, PageList, AsyncValueView, EmptyState(message:, actionLabel:, onAction:), ErrorState, LoadingState, Pill, SectionCard, ChoiceGroup, AppTile, BigAction, Avatar, confirmDialog.
  - `lib/core/widgets/ui.dart`: AppButton(label:, onPressed:, icon:, busy:, kind: AppButtonKind.primary/secondary/text/danger), AppCard(onTap:, onLongPress:), `context.toast(msg)`, `context.toastError(e)`, `context.l10n`, `context.tr()`.
  - `lib/core/widgets/adaptive_scaffold.dart`: AppShell har bir ichki sahifada sarlavha va orqaga strelkani beradi.
- **Ranglar:** `context.appPalette` (bg, surface, surface2, fill, outline, accent, text, muted, chevron, danger, success, onAccent). Statik `AppColors.*` faqat ikonka kvadrati foni yoki kategoriya rangi uchun.
- **O'lchamlar:** faqat `lib/core/theme/tokens.dart` dagi tokenlar ishlatiladi. Kodda raqamli fontSize, padding yoki radius bo'lmaydi.
  - **AppFont:** caption 15, label 16, body 17, bodyLarge 18, title 20, titleLarge 22, headline 26, headlineLarge 28, display 36, hero 40.
  - **AppSpace:** xxs 2, xs 4, sm 8, md 12, lg 16, xl 24, xxl 32.
  - **AppRadius:** xs 4, sm 8, md 12, lg 16, xl 20, round 22, pill 26.
  - **AppIcon:** sm 18, md 22, lg 26, xl 32, empty 48.
  - **kMinTap:** 48.
  - Eng kichik matn AppFont.caption (15). Mijoz kichik matnni yoqtirmaydi, hamma narsa bir qarashda o'qilishi kerak.
- **Mahsulot qoidalari:**
  - kam element, takror boshqaruv yo'q, mayda izohlar yo'q;
  - long-press bilan tahrirlash ishlashda davom etadi;
  - har o'chirish `confirmDialog` dan o'tadi;
  - yangi funksiya, menyu yoki ekran qo'shilmaydi (rollar ro'yxati muzlatilgan);
  - oxirgi foydalanuvchi ilovalarni kam ishlatadi, shuning uchun kamroq va aniqroq boshqaruv kerak.
- **Har bir ekranda:**
  - aniq ierarxiya (eng muhimi tepada);
  - bitta asosiy harakat, pastda, barmoq yetadigan joyda;
  - bir xil oraliqlar;
  - loading, bo'sh va xato holatlari (AsyncValueView, EmptyState);
  - bosiladigan joy ≥48×48;
  - kichik telefonda va katta matnda overflow yo'q (Expanded/Flexible, maxLines + ellipsis);
  - klaviatura forma maydonini yopmaydi;
  - bosilganda vizual javob, saqlanganda toast.
- **Texnik cheklovlar:**
  - Riverpod 3, StateProvider yo'q. Pul Decimal bilan.
  - Public klass nomlari va konstruktorlari o'zgarmaydi, chunki router va testlar ularga bog'langan.
  - Katta faylni faqat o'z feature papkasi ichida bo'lish mumkin.
  - `lib/core/**`, router va `test/**` fayllariga tegilmaydi (vaqtincha skrinshot uchun bundan mustasno, pastga qarang).
- **Matnlar (l10n).** Yangi matn kerak bo'lsa:
  - kalitni qo'lda avval `lib/l10n/app_uz_Cyrl.arb` (kirill), keyin `lib/l10n/app_uz.arb` (lotin) ga qo'shing;
  - so'ng `flutter gen-l10n` ishlating;
  - `tool/gen_latin_arb.dart` ni **ishlatmang**, u faylni buzadi;
  - `test/` dagi testlar qidiradigan matnlarni (masalan, SaleScreen'dagi 'Сақлаш') o'zgartirmang.

## Tekshiruv (foydalanuvchi ruxsat bergan)
1. `flutter analyze` "No issues found!" chiqarishi kerak. 2 daqiqagacha olishi mumkin, timeoutni uzun qo'ying.
2. **Skrinshot testi.** CLAUDE.md `flutter test` ni taqiqlaydi, lekin foydalanuvchi **faqat shu skrinshot testiga** ruxsat bergan:
   - `test/zz_shots_test.dart` ekranlarni PNG qilib chizadi: telefon 390×844, kichik telefon 360×640 va ikki planshet o'lchami, overflow tekshiruvi bilan.
   - Ekraningiz `screens` xaritasida bo'lmasa, uni vaqtincha qo'shing, masalan `'21_x': (Role.bos, const SomeScreen())`.
   - `flutter test test/zz_shots_test.dart --update-goldens --plain-name "<kalit>"` ishlating.
   - Keyin `test/shots/<kalit>.png` rasmini Read bilan ochib ko'ring: ierarxiya, sig'ish, o'qilishi.
   - Hech qaysi o'lchamda overflow xatosi bo'lmasligi shart.
3. Commitdan oldin `git checkout -- test` va `git clean -fd test/shots` qiling. Test va PNG o'zgarishlari commitga kirmaydi, goldenlar oxirgi promptda yangilanadi.
4. To'liq `flutter test` to'plamini ishlatmang.
5. `code-review` skilli mavjud bo'lsa, commitdan oldin ishga tushirib, topilganlarni tuzating.

## Yakuniy hisobot (qisqa)
- Nima o'zgardi (fayl bo'yicha).
- Qo'shilgan l10n kalitlari.
- Commit sha.
