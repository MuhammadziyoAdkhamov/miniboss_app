import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/utils/format.dart';
import 'package:miniboss/features/catalog/domain/model_prices.dart';
import 'package:miniboss/features/catalog/presentation/model_prices_editor.dart';
import 'package:miniboss/features/ish_yozish/domain/stock_chain.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';
import 'package:miniboss/l10n/app_localizations.dart';

Decimal d(String v) => Decimal.parse(v);

void main() {
  final l = lookupAppL10n(kLatn);

  group('hisob', () {
    final p = ModelPrices(
      base: {'bichuv': d('2000'), 'averlok': d('500'), 'tikuv': d('3000')},
      extraName: 'Tugma',
      extra: d('800'),
      dtf: [
        DtfLine(stage: 'tikuv', place: 'Koʻkrak', price: d('200')),
        DtfLine(stage: 'tikuv', place: 'Orqa', price: d('140')),
      ],
    );

    test('qoʻshimcha xizmat har bosqichga qoʻshiladi', () {
      expect(p.effective('bichuv'), d('2800'));
      expect(p.effective('averlok'), d('1300'));
      expect(p.effective('tikuv'), d('3800'));
      expect(p.effective('dazmol'), isNull);
      expect(p.wageTotal, d('7900'));
    });

    test('DTF tannarxga qoʻshiladi, ish haqiga emas', () {
      expect(p.dtfTotal, d('340'));
      expect(p.wageTotal, d('7900'));
      expect(p.costPrice(d('10000')), d('18240'));
      expect(p.costPrice(null), isNull);
    });
  });

  group('PUT tanasi', () {
    test('asosiy narx, xizmat, DTF; faqat bo\'limi bor bosqichlar', () {
      final p = ModelPrices(
        base: {'bichuv': d('2000'), 'tikuv': d('3000'), 'piston': d('300')},
        extraName: ' Tugma ',
        extra: d('800'),
        dtf: [
          DtfLine(stage: 'tikuv', place: 'Koʻkrak', price: d('200')),
          DtfLine(stage: 'tikuv', place: '  ', price: d('5')),
        ],
      );
      final body = p.toPutJson(
        date: DateTime(2026, 12, 12),
        allowed: {'bichuv', 'tikuv', 'dazmol'},
      )!;
      expect(body['amal_boshi'], '2026-12-12');
      // Tartib: priceStages bo'yicha; piston bo'limi yo'q — ketmaydi.
      expect(body['bosqichlar'], [
        {'bosqich': 'bichuv', 'narx': '2000'},
        {'bosqich': 'tikuv', 'narx': '3000'},
      ]);
      expect(body['qoshimcha_xizmat_nomi'], 'Tugma');
      expect(body['qoshimcha_xizmat_narxi'], '800');
      expect(body['dtf_qatorlar'], [
        {'bosqich': 'tikuv', 'joy': 'Koʻkrak', 'narx': '200'},
      ]);
    });

    test('xizmatsiz — nomi null, narxi 0; DTF yoʻq — [] (tozalaydi)', () {
      final body = ModelPrices(
        base: {'bichuv': d('2000')},
      ).toPutJson(date: DateTime(2026, 12, 12), allowed: priceStages.toSet())!;
      expect(body['qoshimcha_xizmat_nomi'], isNull);
      expect(body['qoshimcha_xizmat_narxi'], '0');
      expect(body['dtf_qatorlar'], isEmpty);
    });

    test('yuboriladigan bosqich yoʻq — null', () {
      expect(
        ModelPrices(base: {'piston': d('1')})
            .toPutJson(date: DateTime(2026, 12, 12), allowed: {'bichuv'}),
        isNull,
      );
    });

    test('server javobi oʻqiladi, eski dtf bosqichi tashlanadi', () {
      final p = ModelPrices.fromJson({
        'model_id': 5,
        'bosqichlar': [
          {'bosqich': 'bichuv', 'narx': '2000.00'},
          {'bosqich': 'dtf', 'narx': '100'},
        ],
        'qoshimcha_xizmat_nomi': 'Tugma',
        'qoshimcha_xizmat_narxi': '800.00',
        'dtf_qatorlar': [
          {'bosqich': 'tikuv', 'joy': 'Orqa', 'narx': '140'},
        ],
      });
      expect(p.base, {'bichuv': d('2000')});
      expect(p.extra, d('800'));
      expect(p.dtf.single.place, 'Orqa');
      expect(p.sameAs(p), isTrue);
      expect(p.sameAs(ModelPrices(base: {'bichuv': d('2000')})), isFalse);
    });

    test('filial boʻlimlari: nomidan yoki server bosqichidan', () {
      const deps = [
        Department(1, 'Бичув', branchId: 1),
        Department(2, 'Тикув', branchId: 1),
        Department(3, 'Пистон', branchId: 2),
        Department(4, 'Бошқа ном', branchId: 1, stage: 'dazmol'),
        Department(5, 'Омбор', branchId: 1),
      ];
      expect(stagesWithDepartments(deps, 1), {'bichuv', 'tikuv', 'dazmol'});
      expect(stagesWithDepartments(deps, 2), {'piston'});
      expect(stagesWithDepartments(deps, null), {
        'bichuv',
        'tikuv',
        'piston',
        'dazmol',
      });
    });
  });

  group('Piston zanjirda', () {
    test('Chistka va Dazmol oraligʻida, ixtiyoriy', () {
      const chistka = Department(1, 'Чистка', branchId: 1);
      const piston = Department(2, 'Пистон', branchId: 1);
      const dazmol = Department(3, 'Дазмол', branchId: 1);
      const upakovka = Department(4, 'Упаковка', isFinal: true, branchId: 1);
      expect(chainStepOf(piston), ChainStep.piston);
      expect(
        chainStepOf(const Department(9, 'Boshqa', stage: 'piston')),
        ChainStep.piston,
      );
      expect(
        ChainStep.values.indexOf(ChainStep.piston),
        ChainStep.values.indexOf(ChainStep.cleaning) + 1,
      );
      final day = DateTime(2026, 12, 12);
      WorkEntry e(int id, Department dep, int q) => WorkEntry(
        id: id,
        date: day,
        workerId: 1,
        departmentId: dep.id,
        modelId: 7,
        typeId: 1,
        quantity: q,
      );
      final c = StockChain.from(
        const [chistka, piston, dazmol, upakovka],
        [e(1, chistka, 100), e(2, piston, 60), e(3, dazmol, 40)],
        day,
      );
      expect(
        [for (final s in c.steps) s.step],
        [ChainStep.cleaning, ChainStep.piston, ChainStep.ironing],
      );
      expect(c.steps[0].balance, 40);
      expect(c.steps[1].balance, 20);
      // Dazmol oldingi bosqichi — Piston.
      expect(c.availableFor(dazmol, 7)!.from, piston);
      // Piston bo'limi yo'q — kulrang "+" karta chiqmaydi.
      final noPiston = StockChain.from(const [chistka, dazmol], const [], day);
      expect(noPiston.missing, isNot(contains(ChainStep.piston)));
    });
  });

  group('forma', () {
    Future<ModelPricesDraft> pump(WidgetTester tester) async {
      final draft = ModelPricesDraft();
      addTearDown(draft.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: kLatn,
          localizationsDelegates: const [
            AppL10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppL10n.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                ModelPricesEditor(
                  draft: draft,
                  stages: const ['bichuv', 'averlok', 'tikuv'],
                ),
                ModelPriceSummary(
                  draft: draft,
                  material: d('10000'),
                  stages: const ['bichuv', 'averlok', 'tikuv'],
                ),
              ],
            ),
          ),
        ),
      );
      return draft;
    }

    Finder field(String label) => find.widgetWithText(TextField, label);

    testWidgets('jami avtomatik, xizmat bilan narx koʻrinadi', (t) async {
      final draft = await pump(t);
      await t.enterText(field(l.stageBichuv), '2 000');
      await t.enterText(field(l.stageAverlok), '500');
      await t.enterText(field(l.stageTikuvChok), '3,000');
      await t.enterText(field(l.extraServicePrice), '800');
      await t.pump();
      for (final v in ['2 800', '1 300', '3 800']) {
        expect(find.text(l.stageEffective('$v ${l.som}')), findsOneWidget);
      }
      expect(draft.value().wageTotal, d('7900'));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sum_wage')),
          matching: find.text('7 900 ${l.som}'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sum_cost')),
          matching: find.text('17 900 ${l.som}'),
        ),
        findsOneWidget,
      );
      // Noto'g'ri yozuv — xato matni.
      await t.enterText(field(l.stageBichuv), '12a');
      await t.pump();
      expect(find.text(l.invalidAmount), findsOneWidget);
      expect(draft.hasInvalid, isTrue);
    });

    testWidgets('DTF qoʻshish va oʻchirish (tasdiq bilan)', (t) async {
      final draft = await pump(t);
      await t.enterText(field(l.stageTikuvChok), '3000');
      await t.tap(find.byKey(const ValueKey('more_tikuv')));
      await t.pumpAndSettle();
      await t.tap(find.text(l.addDtf));
      await t.pumpAndSettle();
      await t.enterText(field(l.dtfPlace), 'Koʻkrak');
      await t.enterText(field(l.dtfPrice), '200');
      await t.tap(find.byKey(const ValueKey('more_tikuv')));
      await t.pumpAndSettle();
      await t.tap(find.text(l.addDtf));
      await t.pumpAndSettle();
      await t.enterText(field(l.dtfPlace).last, 'Orqa');
      await t.enterText(field(l.dtfPrice).last, '140');
      await t.pump();
      final v = draft.value();
      expect(v.dtfTotal, d('340'));
      expect(v.wageTotal, d('3000'));
      expect(v.dtf.map((x) => x.stage), ['tikuv', 'tikuv']);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sum_dtf')),
          matching: find.text('340 ${l.som}'),
        ),
        findsOneWidget,
      );
      // 10 000 + 3 000 + 340.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sum_cost')),
          matching: find.text('13 340 ${l.som}'),
        ),
        findsOneWidget,
      );

      // O'chirish: bekor qilinsa qoladi, tasdiqlansa o'chadi.
      await t.tap(find.byTooltip(l.delete).first);
      await t.pumpAndSettle();
      await t.tap(find.text(l.cancel));
      await t.pumpAndSettle();
      expect(draft.dtf, hasLength(2));
      await t.tap(find.byTooltip(l.delete).first);
      await t.pumpAndSettle();
      await t.tap(find.text(l.delete).last);
      await t.pumpAndSettle();
      expect(draft.dtf.single.place.text, 'Orqa');
      expect(draft.value().dtfTotal, d('140'));
    });
  });

  test('pul matni: boʻsh joy va vergul', () {
    expect(parseMoney('2 000'), d('2000'));
    expect(parseMoney('3,000'), d('3000'));
  });
}
