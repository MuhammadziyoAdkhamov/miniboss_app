import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/xarajat/data/expense_repository.dart';
import '../../features/buyurtma/data/order_repository.dart';
import '../../features/ish_yozish/data/work_repository.dart';
import '../../features/moliya/data/cost_repository.dart';
import '../../features/moliya/data/finance_repository.dart';
import '../../features/moliya/data/profit_provider.dart';
import '../../features/ombor/data/fabric_repository.dart';
import '../../features/oylik/data/salary_repository.dart';
import '../../features/sotuv/data/sale_repository.dart';

import '../../data/local/database_provider.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../storage/settings.dart';
import 'sync_service.dart';
import 'ws_client.dart';

class SyncState {
  const SyncState({
    this.online = true,
    this.pendingCount = 0,
    this.rejectedCount = 0,
  });
  final bool online;
  final int pendingCount;

  /// Server rad etgan yozuvlar: ular yuborilmagan, e'tibor talab qiladi.
  final int rejectedCount;

  SyncState copyWith({bool? online, int? pendingCount, int? rejectedCount}) =>
      SyncState(
        online: online ?? this.online,
        pendingCount: pendingCount ?? this.pendingCount,
        rejectedCount: rejectedCount ?? this.rejectedCount,
      );
}

class SyncController extends Notifier<SyncState> {
  late final SyncService _service = SyncService(ref);
  WsClient? _ws;
  StreamSubscription<Object?>? _outbox;

  /// Navbatda yozuv bo'lsa har daqiqada yuborishga urinadi: Wi-Fi ulanib
  /// turib internet qaytsa telefon ulanish o'zgarishini bildirmaydi.
  Timer? _retry;

  /// Qaysi foydalanuvchi uchun ishga tushgan: qulflash/ochish, profil
  /// yangilanishi kabi holat o'zgarishlarida qayta ishga tushirmaymiz.
  int? _startedFor;

  @override
  SyncState build() {
    ref.listen(authProvider, (prev, next) {
      final id = next is AuthLoggedIn && !next.demo ? next.user.id : null;
      if (id == _startedFor) return;
      if (id == null) {
        stop();
      } else {
        stop();
        _startedFor = id;
        start();
      }
    });
    ref.listen(connectivityProvider, (_, next) {
      if (next.value case final results?) _onConnectivity(results);
    });
    ref.onDispose(stop);
    return const SyncState();
  }

  void _onConnectivity(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    final wasOffline = !state.online;
    state = state.copyWith(online: online);
    if (online && wasOffline) {
      syncAll();
      _ws?.stop();
      _ws?.start();
    }
  }

  /// Navbatdagi ish yozuvlari o'zgarsa (qo'shildi, yuborildi, rad etildi,
  /// o'chirildi) — ro'yxatlar qayta o'qiladi: "yuborilmagan" belgisi
  /// yo'qoladi, o'rniga server yozuvi chiqadi. Faqat server sessiyasida.
  void _watchOutbox() {
    _outbox?.cancel();
    String? workOps;
    String? saleOps;
    String? expenseOps;
    _outbox = ref.read(databaseProvider).watchOutbox().listen((rows) {
      state = state.copyWith(
        pendingCount: rows.where((r) => r.status == 'kutmoqda').length,
        rejectedCount: rows.where((r) => r.status == 'rad_etildi').length,
      );
      final ops = [
        for (final r in rows)
          if (isPendingWorkOp(r)) r.opId,
      ].join(',');
      if (workOps != null && ops != workOps) refreshWorkLists(ref);
      workOps = ops;
      // Navbatdagi sotuvlar o'zgarsa qoldiq va sotuvlar qayta o'qiladi.
      final sales = [
        for (final r in rows)
          if (r.status == 'kutmoqda' && r.path == '/sotuvlar') r.opId,
      ].join(',');
      if (saleOps != null && sales != saleOps) {
        ref.invalidate(stockProvider);
        ref.invalidate(salesProvider);
      }
      saleOps = sales;
      final expenses = [
        for (final r in rows)
          if (r.status == 'kutmoqda' && r.path == '/xarajatlar') r.opId,
      ].join(',');
      if (expenseOps != null && expenses != expenseOps) {
        ref.invalidate(expensesProvider);
      }
      expenseOps = expenses;
    });
  }

  Future<void> start() async {
    _watchOutbox();
    _retry?.cancel();
    _retry = Timer.periodic(const Duration(seconds: 60), (_) {
      if (state.pendingCount > 0) syncAll();
    });
    await loadReference();
    final token = await ref.read(tokenStorageProvider).access();
    if (token == null) return;
    final baseUrl = ref.read(settingsProvider).wsUrl;
    _ws?.stop();
    _ws = WsClient(
      url: '$baseUrl/ws?token=$token',
      onChanged: syncAll,
      onExpired: _refreshAndReconnect,
    )..start();
    await syncAll();
  }

  Future<void> _refreshAndReconnect() async {
    _ws?.stop();
    await start();
  }

  void stop() {
    _startedFor = null;
    _retry?.cancel();
    _retry = null;
    _ws?.stop();
    _ws = null;
    _outbox?.cancel();
    _outbox = null;
  }

  Future<void> loadReference() => _service.loadReference();

  /// Serverdan "o'zgarish" xabari kelganda: navbatni yuborib, ekranlardagi
  /// ma'lumotni qayta o'qiydi — bos boshqaruvchi yozganini darrov ko'radi.
  Future<void> syncAll() async {
    await _service.syncAll();
    if (!ref.mounted) return;
    refreshWorkLists(ref);
    ref.invalidate(stockProvider);
    ref.invalidate(salesProvider);
    ref.invalidate(ordersProvider);
    ref.invalidate(orderProvider);
    ref.invalidate(fabricsProvider);
    ref.invalidate(periodsProvider);
    ref.invalidate(salaryReportProvider);
    ref.invalidate(mySalaryProvider);
    // Bos raqamlari (foyda, tushum, xarajat, tannarx) ham darrov yangilanadi.
    ref.invalidate(expensesProvider);
    ref.invalidate(modelCostsProvider);
    ref.invalidate(profitReportProvider);
    ref.invalidate(stockValueProvider);
    ref.invalidate(processProvider);
    ref.invalidate(financeProvider);
    ref.invalidate(previousSalesProvider);
  }

  Future<void> requestSync() => _service.syncAll();
}

final connectivityProvider = StreamProvider<List<ConnectivityResult>>(
  (ref) => Connectivity().onConnectivityChanged,
);

final syncProvider = NotifierProvider<SyncController, SyncState>(
  SyncController.new,
);
