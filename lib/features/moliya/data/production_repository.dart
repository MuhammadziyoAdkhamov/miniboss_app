import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import 'finance_repository.dart';

class DeptTotal {
  const DeptTotal(this.name, this.pieces, this.workers, this.sum, {this.id});
  final int? id;
  final String name;
  final int pieces;
  final int workers;
  final Decimal? sum;
}

class WorkerTotal {
  const WorkerTotal(this.name, this.pieces, this.sum);
  final String name;
  final int pieces;
  final Decimal? sum;
}

class WriterDay {
  const WriterDay(this.name, this.entries, this.pieces);
  final String name;
  final int entries;
  final int pieces;
}

class ProductionReport {
  const ProductionReport({
    this.pieces = 0,
    this.departments = const [],
    this.workers = const [],
    this.daily = const {},
    this.writers = const [],
  });
  final int pieces;
  final List<DeptTotal> departments;
  final List<WorkerTotal> workers;
  final Map<DateTime, int> daily;

  /// Faqat bir kunlik davrda: boshqaruvchilar shu kuni nechta yozuv kiritgani.
  final List<WriterDay> writers;
}

final productionProvider = FutureProvider.autoDispose<ProductionReport>((
  ref,
) async {
  if (!ref.watch(apiModeProvider)) return const ProductionReport();
  final r = financeRange(
    ref.watch(financePeriodProvider),
    selectedDate: ref.watch(financeSelectedDateProvider),
  );
  final dio = ref.watch(dioProvider);
  return apiCall(() async {
    final j =
        (await dio.get(
              '/hisobotlar/ishlab-chiqarish',
              queryParameters: {'dan': apiDate(r.from), 'gacha': apiDate(r.to)},
            )).data
            as Map<String, dynamic>;
    final daily = <DateTime, int>{};
    for (final d in asRows(j['kunlik'])) {
      final day = parseDay(d['sana'].toString());
      daily[day] = (daily[day] ?? 0) + (asInt(d['dona']) ?? 0);
    }
    var writers = <WriterDay>[];
    if (r.from == r.to) {
      try {
        writers = [
          for (final w in asRows(
            (await dio.get(
              '/ish-yozuvlari/yozuvchilar',
              queryParameters: {'sana': apiDate(r.from)},
            )).data,
          ))
            WriterDay(
              w['fio']?.toString() ?? '',
              asInt(w['yozuvlar_soni']) ?? 0,
              asInt(w['jami_dona']) ?? 0,
            ),
        ];
      } on Object {
        writers = [];
      }
    }
    return ProductionReport(
      pieces: asInt(j['jami_dona']) ?? 0,
      departments: [
        for (final d in asRows(j['bolimlar']))
          DeptTotal(
            d['nomi']?.toString() ?? '',
            asInt(d['dona']) ?? 0,
            asInt(d['ishchilar_soni']) ?? 0,
            d['summa'] == null ? null : dec(d['summa']),
            id: asInt(d['bolim_id']),
          ),
      ],
      workers: [
        for (final w in asRows(j['ishchilar']))
          WorkerTotal(
            w['fio']?.toString() ?? '',
            asInt(w['dona']) ?? 0,
            w['summa'] == null ? null : dec(w['summa']),
          ),
      ]..sort((a, b) => b.pieces.compareTo(a.pieces)),
      daily: daily,
      writers: writers,
    );
  });
});
