import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sync/offline_writer.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../domain/work_models.dart';
import 'work_repository.dart';

/// Bichuv yozuvi o'chirilganda unda olingan mato omborga qaytadi
/// ([WorkEntry.fabricUse]). Internetsiz — navbatga tushadi.
Future<void> returnFabric(WidgetRef ref, WorkEntry e) async {
  final use = e.fabricUse;
  if (use == null) return;
  final dept = (ref.read(departmentsProvider).value ?? const <Department>[])
      .where((d) => d.id == e.departmentId)
      .firstOrNull;
  try {
    await ref
        .read(fabricRepositoryProvider)
        .submit(
          FabricAction.returned,
          use.fabricId,
          use.kg,
          branchId: dept?.branchId,
          note: 'Бичув ёзуви ўчирилди #${e.id}',
        );
  } on QueuedWrite {
    // Navbatda: internet kelganda yuboriladi.
  }
}
