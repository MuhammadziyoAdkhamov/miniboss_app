import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/model_prices.dart';

/// Bosqich nomi formada (Tikuv — "Tikuv (chok)").
String priceStageLabel(AppL10n l, String code) => switch (code) {
  'bichuv' => l.stageBichuv,
  'averlok' => l.stageAverlok,
  'tikuv' => l.stageTikuvChok,
  'raspa' => l.stageRaspa,
  'chistka' => l.stageChistka,
  'piston' => l.stagePiston,
  'dazmol' => l.stageDazmol,
  'upakovka' => l.stageUpakovka,
  _ => code,
};

/// DTF qatori formada: bosqich, joy va narx maydonlari.
class DtfDraft {
  DtfDraft(this.stage, {String place = '', String price = ''})
    : place = TextEditingController(text: place),
      price = TextEditingController(text: price);
  final String stage;
  final TextEditingController place;
  final TextEditingController price;
}

/// Model narxlari formasi holati: har bosqich asosiy narxi, qo'shimcha
/// xizmat va DTF qatorlari. Har o'zgarishda jami qayta hisoblanadi.
class ModelPricesDraft extends ChangeNotifier {
  ModelPricesDraft() {
    for (final c in [...base.values, extraName, extraPrice]) {
      c.addListener(notifyListeners);
    }
  }

  final Map<String, TextEditingController> base = {
    for (final s in priceStages) s: TextEditingController(),
  };
  final extraName = TextEditingController();
  final extraPrice = TextEditingController();
  final List<DtfDraft> dtf = [];

  /// Serverdan kelgan narx (o'zgarmagan bo'lsa qayta yozilmaydi).
  ModelPrices? loaded;

  static String _text(Decimal? v) =>
      v == null || v == Decimal.zero ? '' : fmtNum(v);

  void load(ModelPrices p) {
    loaded = p;
    for (final s in priceStages) {
      final v = p.base[s];
      base[s]!.text = v == null ? '' : fmtNum(v);
    }
    extraName.text = p.extraName ?? '';
    extraPrice.text = _text(p.extra);
    // Eski maydonlar hali chizilib turgan bo'lishi mumkin: keyingi kadrda.
    final old = [...dtf];
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => old.forEach(_disposeDtf),
    );
    dtf
      ..clear()
      ..addAll([
        for (final l in p.dtf)
          _listen(DtfDraft(l.stage, place: l.place, price: fmtNum(l.price))),
      ]);
    notifyListeners();
  }

  DtfDraft _listen(DtfDraft d) {
    d.place.addListener(notifyListeners);
    d.price.addListener(notifyListeners);
    return d;
  }

  void _disposeDtf(DtfDraft d) {
    d.place.dispose();
    d.price.dispose();
  }

  DtfDraft addDtf(String stage) {
    final d = _listen(DtfDraft(stage));
    dtf.add(d);
    notifyListeners();
    return d;
  }

  void removeDtf(DtfDraft d) {
    dtf.remove(d);
    notifyListeners();
    // Maydon hali chizilib turgan bo'lishi mumkin: keyingi kadrda yopiladi.
    WidgetsBinding.instance.addPostFrameCallback((_) => _disposeDtf(d));
  }

  /// Maydon noto'g'ri yozilganmi (bo'sh — to'g'ri, narx yo'q).
  static bool invalid(TextEditingController c) =>
      c.text.trim().isNotEmpty && parseMoney(c.text) == null;

  bool get hasInvalid =>
      [...base.values, extraPrice, for (final d in dtf) d.price].any(invalid);

  /// Narxi yozilgan bosqich bormi (tarkib shart bo'ladi).
  bool get hasStagePrice => base.values.any((c) => parseMoney(c.text) != null);

  /// Joyi yozilgan DTF qatori bormi.
  bool get hasDtf => dtf.any((d) => d.place.text.trim().isNotEmpty);

  /// Joriy qiymatlar. Noto'g'ri maydon hisobga olinmaydi ([hasInvalid]).
  /// [defaultExtraName] — xizmat nomi yozilmay narxi yozilsa.
  ModelPrices value({String defaultExtraName = ''}) {
    final extra = parseMoney(extraPrice.text) ?? Decimal.zero;
    final name = extraName.text.trim();
    return ModelPrices(
      base: {
        for (final MapEntry(:key, :value) in base.entries)
          key: ?parseMoney(value.text),
      },
      extraName: name.isEmpty && extra > Decimal.zero ? defaultExtraName : name,
      extra: extra,
      dtf: [
        for (final d in dtf)
          if (parseMoney(d.price.text) case final v?
              when d.place.text.trim().isNotEmpty)
            DtfLine(stage: d.stage, place: d.place.text.trim(), price: v),
      ],
    );
  }

  @override
  void dispose() {
    for (final c in [...base.values, extraName, extraPrice]) {
      c.dispose();
    }
    for (final d in dtf) {
      _disposeDtf(d);
    }
    super.dispose();
  }
}

/// Bosqich narxlari (1 komplekt) va qo'shimcha xizmat. Faqat [stages]
/// (filialda bo'limi bor) bosqichlar chiqadi.
class ModelPricesEditor extends StatelessWidget {
  const ModelPricesEditor({
    super.key,
    required this.draft,
    required this.stages,
  });
  final ModelPricesDraft draft;
  final List<String> stages;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final extra = parseMoney(draft.extraPrice.text) ?? Decimal.zero;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < stages.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpace.md),
                    _StageRow(draft: draft, stage: stages[i], extra: extra),
                  ],
                ],
              ),
            ),
            FormHeader(l.extraService),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: draft.extraName,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: l.whColName),
                  ),
                  const SizedBox(height: AppSpace.md),
                  _MoneyField(
                    controller: draft.extraPrice,
                    label: l.extraServicePrice,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Bitta bosqich: asosiy narx, qo'shimcha xizmat bilan ishchiga tushadigani,
/// "⋯" menyusi (DTF qo'shish) va shu bosqichning DTF qatorlari.
class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.draft,
    required this.stage,
    required this.extra,
  });
  final ModelPricesDraft draft;
  final String stage;
  final Decimal extra;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final c = draft.base[stage]!;
    final v = parseMoney(c.text);
    final lines = [
      for (final d in draft.dtf)
        if (d.stage == stage) d,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MoneyField(
                key: ValueKey('price_$stage'),
                controller: c,
                label: priceStageLabel(l, stage),
                // Qo'shimcha xizmat bilan ishchi oladigani: 2000 + 800 → 2800.
                helper: v != null && extra > Decimal.zero
                    ? l.stageEffective(somText(context, v + extra))
                    : null,
              ),
            ),
            PopupMenuButton<String>(
              key: ValueKey('more_$stage'),
              tooltip: l.more,
              icon: Icon(CupertinoIcons.ellipsis, color: p.accent),
              onSelected: (_) => draft.addDtf(stage),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'dtf',
                  child: Text(
                    l.addDtf,
                    style: const TextStyle(fontSize: AppFont.body),
                  ),
                ),
              ],
            ),
          ],
        ),
        for (final d in lines)
          Padding(
            key: ObjectKey(d),
            padding: const EdgeInsets.only(left: AppSpace.sm, top: AppSpace.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: d.place,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l.dtfPlace,
                      hintText: l.dtfPlaceHint,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  // Tor joy: so'm belgisisiz (nomida "narxi" bor).
                  child: _MoneyField(
                    controller: d.price,
                    label: l.dtfPrice,
                    showSom: false,
                  ),
                ),
                IconButton(
                  tooltip: l.delete,
                  icon: Icon(CupertinoIcons.minus_circle_fill, color: p.danger),
                  onPressed: () async {
                    if (await confirmDialog(
                      context,
                      l.deleteDtfQuestion,
                      confirmLabel: l.delete,
                    )) {
                      draft.removeDtf(d);
                    }
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Pul maydoni: raqam klaviaturasi, so'm, noto'g'ri yozilsa — xato matni.
class _MoneyField extends StatelessWidget {
  const _MoneyField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    this.showSom = true,
  });
  final TextEditingController controller;
  final String label;
  final String? helper;
  final bool showSom;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        suffixText: showSom ? l.som : null,
        helperText: helper,
        helperMaxLines: 2,
        helperStyle: TextStyle(
          fontSize: AppFont.caption,
          fontWeight: FontWeight.w600,
          color: p.accent,
        ),
        errorText: ModelPricesDraft.invalid(controller)
            ? l.invalidAmount
            : null,
        errorMaxLines: 3,
        errorStyle: const TextStyle(fontSize: AppFont.caption),
      ),
    );
  }
}

/// Forma bo'limi sarlavhasi (iOS sozlamalaridagidek, kartaning ustida).
class FormHeader extends StatelessWidget {
  const FormHeader(this.text, {super.key, this.first = false});
  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpace.xs,
      first ? 0 : AppSpace.xl,
      AppSpace.xs,
      AppSpace.sm,
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppFont.bodyLarge,
        fontWeight: FontWeight.w700,
        color: context.appPalette.text,
      ),
    ),
  );
}

/// Oq karta ichida maydonlar ustma-ust (kichik telefonda ham sig'adi).
class FieldsCard extends StatelessWidget {
  const FieldsCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpace.md),
          children[i],
        ],
      ],
    ),
  );
}

/// Maydon ostidagi tushuntirish (o'qiladigan o'lchamda).
class FormHint extends StatelessWidget {
  const FormHint(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(fontSize: AppFont.label, color: context.appPalette.muted),
  );
}

/// Pastki jami karta: ish haqi (komplekt), DTF jami, mato va tannarx.
/// Noma'lum qiymat — "—".
class ModelPriceSummary extends StatelessWidget {
  const ModelPriceSummary({
    super.key,
    required this.draft,
    required this.material,
    required this.stages,
  });
  final ModelPricesDraft draft;

  /// Hisobga olinadigan (saqlanadigan) bosqichlar.
  final List<String> stages;

  /// 1 komplekt mato narxi (tannarx hisobidan); null — noma'lum.
  final Decimal? material;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final v = draft.value().only(stages.toSet());
        final hasWage = v.base.isNotEmpty;
        final cost = hasWage ? v.costPrice(material) : null;
        String som(Decimal? x) => x == null ? '—' : somText(context, x.round());
        return SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SumLine(
                key: const ValueKey('sum_wage'),
                label: l.wagePerSet,
                value: hasWage ? som(v.wageTotal) : '—',
              ),
              _SumLine(
                key: const ValueKey('sum_dtf'),
                label: l.dtfTotal,
                value: v.dtf.isEmpty ? '—' : som(v.dtfTotal),
              ),
              _SumLine(label: l.materialPerSet, value: som(material)),
              Divider(height: AppSpace.xl, color: p.outline),
              _SumLine(
                key: const ValueKey('sum_cost'),
                label: l.costPriceSet,
                value: som(cost),
                big: true,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SumLine extends StatelessWidget {
  const _SumLine({
    super.key,
    required this.label,
    required this.value,
    this.big = false,
  });
  final String label;
  final String value;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: big ? AppFont.bodyLarge : AppFont.body,
                fontWeight: big ? FontWeight.w700 : FontWeight.w400,
                color: p.text,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          // Summa bir qatorda: sig'masa kichrayadi, bo'linmaydi.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  fontSize: big ? AppFont.headline : AppFont.title,
                  fontWeight: FontWeight.w700,
                  color: big ? p.accent : p.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
