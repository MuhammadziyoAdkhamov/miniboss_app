import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../data/repositories.dart';
import '../../models/domain/garment_model.dart';
import '../../raw_materials/data/raw_materials_repository.dart';
import '../../raw_materials/domain/raw_material.dart';
import '../../workers/domain/worker.dart';
import '../domain/batch.dart';

/// Ochiq partiyalar bosqich holatlari bilan (bosh ekran plitkalari va
/// ro'yxatdagi 8 katakli progress uchun). Ro'yxat javobida bosqichlar
/// bo'lmasa, har partiya sahifasi parallel yuklanadi.
final openBatchesProvider = FutureProvider.autoDispose<List<BatchDetail>>((
  ref,
) async {
  final filial = ref.watch(selectedFilialProvider);
  final repo = ref.watch(batchesRepositoryProvider);
  final page = await repo.list({
    'status': 'open',
    'filial_id': filial,
    'limit': 200,
  });
  final ids = [for (final b in page.items) b.id];
  final out = <BatchDetail>[];
  for (var i = 0; i < ids.length; i += 8) {
    final chunk = ids.skip(i).take(8);
    out.addAll(await Future.wait(chunk.map(repo.detail)));
  }
  return out;
});

/// Bugun har bosqichda bajarilgan dona.
final todayDoneProvider = FutureProvider.autoDispose<Map<Stage, int>>((
  ref,
) async {
  final filial = ref.watch(selectedFilialProvider);
  final day = apiDate(today());
  final works = await ref.watch(batchesRepositoryProvider).works({
    'from': day,
    'to': day,
    'filial_id': filial,
    'limit': 500,
  });
  final map = <Stage, int>{};
  for (final w in works) {
    map[w.kind] = (map[w.kind] ?? 0) + w.qty;
  }
  return map;
});

/// Bosqichda kutayotgan jami dona (ochiq partiyalar bo'yicha).
/// Bichuv uchun — hali bichilmagan partiyalar soni.
int waitingAt(List<BatchDetail> batches, Stage stage) {
  if (stage == Stage.bichuv) {
    return batches.where((b) => (b.cutQty ?? 0) == 0).length;
  }
  var sum = 0;
  for (final b in batches) {
    sum += b.stateOf(stage)?.waiting ?? 0;
  }
  return sum;
}

/// Partiya shu bosqichda kutyaptimi.
bool batchWaitingAt(BatchDetail b, Stage stage) {
  if (stage == Stage.bichuv) return (b.cutQty ?? 0) == 0;
  return (b.stateOf(stage)?.waiting ?? 0) > 0;
}

final batchDetailProvider = FutureProvider.autoDispose.family<BatchDetail, int>(
  (ref, id) => ref.watch(batchesRepositoryProvider).detail(id),
);

/// Shu filial va lavozimdagi faol hodimlar.
final stageWorkersProvider = FutureProvider.autoDispose
    .family<List<Worker>, (int, Stage)>((ref, key) async {
      final page = await ref.watch(workersRepositoryProvider).list({
        'filial_id': key.$1,
        'position': key.$2.api,
        'is_active': true,
        'limit': 500,
      });
      return page.items;
    });

/// Faol modellar (tanlash uchun).
final activeModelsProvider = FutureProvider.autoDispose<List<GarmentModel>>((
  ref,
) async {
  final page = await ref.watch(modelsRepositoryProvider).list({
    'is_active': true,
    'limit': 500,
  });
  return page.items;
});

/// Qoldig'i bor xomashyo lotlari (partiya ochish uchun).
final rawInStockProvider = FutureProvider.autoDispose
    .family<List<RawMaterial>, int>((ref, filialId) async {
      final page = await ref
          .watch(rawMaterialsRepositoryProvider)
          .list(filialId: filialId, inStock: true, limit: 500);
      return page.items;
    });
