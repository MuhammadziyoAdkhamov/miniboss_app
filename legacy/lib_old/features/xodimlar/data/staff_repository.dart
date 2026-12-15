import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../auth/domain/user.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../../../data/demo/demo_deps.dart';
import '../domain/staff_models.dart';

abstract class StaffRepository {
  Future<List<StaffMember>> list();
  Future<void> save(StaffMember member, {String? password});
  Future<void> delete(int id);
  Future<void> resetPassword(int id, String password);
  Future<void> forceLogout(int id);
}

class DemoStaffRepository implements StaffRepository {
  DemoStaffRepository(this._d);
  final DemoDeps _d;

  @override
  Future<List<StaffMember>> list() async => _d.store.staff.toList();

  @override
  Future<void> save(StaffMember m, {String? password}) async {
    final i = _d.store.staff.indexWhere((e) => e.id == m.id);
    if (i < 0) {
      _d.store.staff.add(
        StaffMember(
          id: _d.store.nextId(),
          fio: m.fio,
          phone: m.phone,
          role: m.role,
          departmentId: m.departmentId,
          monthlySalary: m.monthlySalary,
          active: m.active,
          branch: m.branch,
        ),
      );
    } else {
      _d.store.staff[i] = m;
    }
    _d.notify();
  }

  @override
  Future<void> delete(int id) async {
    if (_d.store.entries.any((e) => e.workerId == id || e.writerId == id) ||
        _d.store.salaryRows.values.any((l) => l.any((r) => r.workerId == id))) {
      throw const ApiException(
        status: 400,
        detail: 'Бу ходимнинг иши ёки ойлиги ёзилган — ўчириш ўрнига блокланг',
      );
    }
    _d.store.staff.removeWhere((m) => m.id == id);
    _d.notify();
  }

  @override
  Future<void> resetPassword(int id, String password) async {}

  @override
  Future<void> forceLogout(int id) async {}
}

/// Server: /foydalanuvchilar. O'chirish endpointi yo'q — xodim bloklanadi (tarix saqlanadi).
class ApiStaffRepository implements StaffRepository {
  ApiStaffRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  void _refresh() {
    _ref.invalidate(staffProvider);
    _ref.invalidate(workersProvider);
    _ref.invalidate(allWorkersProvider);
    _ref.invalidate(branchStaffProvider);
  }

  @override
  Future<List<StaffMember>> list() => apiCall(
    () async => [
      for (final j in asRows(
        (await _dio.get(
          '/foydalanuvchilar',
          queryParameters: {'faqat_faol': false},
        )).data,
      ))
        StaffMember(
          id: asInt(j['id']) ?? 0,
          fio: j['fio']?.toString() ?? '',
          phone: j['telefon']?.toString() ?? '',
          role: Role.parse(j['rol']?.toString() ?? ''),
          departmentId: asInt(j['bolim_id']),
          monthlySalary: j['belgilangan_oylik']?.toString(),
          active: j['faol'] as bool? ?? true,
          branch: asInt(j['filial_id']),
        ),
    ],
  );

  @override
  Future<void> save(StaffMember m, {String? password}) => apiCall(() async {
    final phone = m.phone.trim();
    final body = {
      'fio': m.fio,
      'telefon': phone.length > 4 ? phone : null,
      'rol': m.role.name,
      'bolim_id': m.departmentId,
      'belgilangan_oylik': m.monthlySalary,
    };
    // null — hamma filialda ishlaydi. Yangi xodimda null yuborilmaydi (server
    // maydonni tanimasa ham ishlashi uchun); tahrirda null filialni olib tashlaydi.
    final branch = m.role == Role.bos ? null : m.branch;
    if (m.id == 0) {
      await _dio.post(
        '/foydalanuvchilar',
        data: {...body, 'filial_id': ?branch, 'parol': ?password},
      );
    } else {
      final old = (await list()).where((e) => e.id == m.id).firstOrNull;
      // Boshqaruvchi /foydalanuvchilar ro'yxatini olmaydi (old == null) va
      // ishchining telefoni/oyligini bilmaydi: ularni yubormaymiz, aks holda
      // serverda o'chib ketadi.
      if (old == null) {
        body
          ..remove('telefon')
          ..remove('belgilangan_oylik');
      }
      await _dio.put(
        '/foydalanuvchilar/${m.id}',
        data: {...body, if (m.role != Role.bos) 'filial_id': branch},
      );
      if (old != null && old.active != m.active) {
        await _dio.patch(
          '/foydalanuvchilar/${m.id}/holat',
          data: {'faol': m.active},
        );
      }
      if (password != null && password.isNotEmpty) {
        await _dio.put(
          '/foydalanuvchilar/${m.id}/parol',
          data: {'yangi_parol': password},
        );
      }
    }
    _refresh();
  });

  @override
  Future<void> delete(int id) => apiCall(() async {
    await _dio.patch('/foydalanuvchilar/$id/holat', data: {'faol': false});
    _refresh();
  });

  @override
  Future<void> resetPassword(int id, String password) => apiCall(
    () => _dio.put(
      '/foydalanuvchilar/$id/parol',
      data: {'yangi_parol': password},
    ),
  );

  @override
  Future<void> forceLogout(int id) =>
      apiCall(() => _dio.put('/foydalanuvchilar/$id/chiqarish'));
}

final staffRepositoryProvider = Provider<StaffRepository>(
  (ref) => ref.watch(apiModeProvider)
      ? ApiStaffRepository(ref)
      : DemoStaffRepository(demoDeps(ref)),
);
final staffProvider = FutureProvider<List<StaffMember>>(
  (ref) => ref.watch(staffRepositoryProvider).list(),
);

/// Boshqaruvchi (filial akkaunti) faqat o'z ishchilarini ko'radi: demo'da o'z
/// filiali, serverda o'ziga biriktirilgan bo'limlar ishchilari.
final branchStaffProvider = FutureProvider<List<StaffMember>>((ref) async {
  final repo = ref.watch(workRepositoryProvider);
  final List<Worker> workers;
  if (ref.watch(apiModeProvider)) {
    final depts = await ref.watch(departmentsProvider.future);
    workers = [for (final d in depts) ...await repo.workers(d.id)];
  } else {
    workers = await repo.allWorkers();
  }
  final seen = <int>{};
  return [
    for (final w in workers)
      if (seen.add(w.id))
        StaffMember(
          id: w.id,
          fio: w.fio,
          phone: '',
          role: Role.tikuvchi,
          departmentId: w.departmentId,
          branch: w.branch,
          active: w.active,
        ),
  ];
});
