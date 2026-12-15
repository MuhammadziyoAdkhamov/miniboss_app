import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/auth/role.dart';
import 'package:miniboss/core/auth/user.dart';
import 'package:miniboss/core/domain/stage.dart';
import 'package:miniboss/features/batches/domain/batch.dart';
import 'package:miniboss/features/models/domain/garment_model.dart';
import 'package:miniboss/features/payroll/domain/payroll.dart';
import 'package:miniboss/features/sales/domain/sale.dart';

/// Swagger (openapi.json) sxemalari bo'yicha namunaviy javoblar.
void main() {
  test('TokensOut / UserOut', () {
    final t = Tokens.fromJson({
      'access': 'a',
      'refresh': 'r',
      'token_type': 'bearer',
      'expires_in': 900,
      'user': {
        'id': 2,
        'full_name': 'Bosh manager',
        'phone': '900000001',
        'role': 'head_manager',
        'filial_id': 1,
        'filial_name': '1-filial',
        'is_active': true,
      },
    });
    expect(t.user.role, Role.headManager);
    expect(t.user.filialId, 1);
  });

  test('BatchDetail: bosqichlar, yozuvlar, brak, tannarx null', () {
    final b = BatchDetail.fromJson({
      'id': 5,
      'code': 'P-0005',
      'filial_id': 1,
      'model_id': 3,
      'model_name': 'Kofta qizil',
      'cut_qty': 100,
      'status': 'open',
      'note': null,
      'total_kg': '30.000',
      'materials': [
        {'raw_material_id': 5, 'name': 'Paxta', 'color': 'qora', 'kg': '30.000'},
      ],
      'created_by': 2,
      'created_at': '2026-12-14T10:00:00+05:00',
      'stages': [
        {'stage': 'bichuv', 'name': 'Bichuv', 'done': 100, 'brak': 0, 'waiting': null},
        {'stage': 'overlok', 'name': 'Overlok', 'done': 60, 'brak': 2, 'waiting': 38},
      ],
      'works': [
        {
          'id': 1, 'batch_id': 5, 'stage': 'bichuv', 'worker_id': 7,
          'worker_name': 'Bichuvchi', 'qty': 100, 'rate_uzs': 2300,
          'amount_uzs': 230000, 'date': '2026-12-14', 'created_by': 2,
          'created_at': '2026-12-14T10:00:00+05:00',
        },
      ],
      'defects': [
        {
          'id': 1, 'batch_id': 5, 'stage': 'overlok', 'qty': 2,
          'note': 'Chok qiyshiq', 'date': '2026-12-14', 'created_by': 2,
          'created_at': '2026-12-14T10:00:00+05:00',
        },
      ],
      'cost': null,
    });
    expect(b.stateOf(Stage.overlok)?.waiting, 38);
    expect(b.stateOf(Stage.bichuv)?.waiting, isNull);
    expect(b.stateOf(Stage.piston), isNull);
    expect(b.works.single.amountUzs, 230000);
    expect(b.cost, isNull);
  });

  test('ModelOut: rate_uzs va jami ish haqi', () {
    final m = GarmentModel.fromJson({
      'id': 1,
      'name': 'Futbolka',
      'color': 'oq',
      'photo_url': null,
      'thumb_url': null,
      'dtf_price_uzs': 1500,
      'is_active': true,
      'parts': [
        {'id': 1, 'name': 'old', 'sort': 1},
      ],
      'stages': [
        {'stage': 'bichuv', 'enabled': true, 'price_uzs': 800, 'extra_uzs': 0, 'rate_uzs': 2300},
        {'stage': 'tikuv', 'enabled': true, 'price_uzs': 2000, 'extra_uzs': 300, 'rate_uzs': 2300},
        {'stage': 'piston', 'enabled': false, 'price_uzs': 0, 'extra_uzs': 0, 'rate_uzs': 0},
      ],
      'created_at': '2026-12-14T10:00:00+05:00',
    });
    expect(m.unitWage, 4600);
    expect(m.stageOf(Stage.piston)?.enabled, isFalse);
  });

  test('PayrollOut va WorkerPayrollOut', () {
    final row = {
      'worker_id': 7, 'full_name': 'Tikuvchi', 'filial_id': 1,
      'position': 'tikuv', 'is_active': true, 'opening_uzs': 0, 'qty': 50,
      'earned_uzs': 115000, 'advances_uzs': 300000, 'paid_uzs': 0,
      'closing_uzs': -185000,
    };
    final p = Payroll.fromJson({
      'month': '2026-12', 'filial_id': null, 'rows': [row],
      'totals': {'earned_uzs': 115000},
    });
    expect(p.rows.single.closingUzs, -185000);
    expect(p.rows.single.stage, Stage.tikuv);
    final w = WorkerPayroll.fromJson({
      'month': '2026-12', 'summary': row,
      'works': [
        {
          'id': 1, 'date': '2026-12-14', 'batch_id': 5, 'batch_code': 'P-5',
          'model_id': 3, 'model_name': 'Kofta', 'stage': 'tikuv',
          'stage_name': 'Tikuv', 'qty': 50, 'rate_uzs': 2300, 'amount_uzs': 115000,
        },
      ],
      'advances': [], 'payments': [],
    });
    expect(w.works.single.amountUzs, 115000);
  });

  test('SellerStockRow va SaleOut', () {
    final s = SellerStockRow.fromJson({
      'model_id': 3, 'model_name': 'Kofta', 'thumb_url': null, 'qty': 12,
      'by_filial': [
        {'filial_id': 1, 'qty': 10},
        {'filial_id': 2, 'qty': 2},
      ],
      'price': null, 'currency': null,
    });
    expect(s.byFilial.length, 2);
    final sale = Sale.fromJson({
      'id': 1, 'client_id': 4, 'client_name': 'Ali', 'date': '2026-12-14',
      'total_uzs': 3000000, 'status': 'active', 'note': null,
      'items': [
        {
          'id': 1, 'model_id': 3, 'model_name': 'Kofta', 'filial_id': 2,
          'qty': 10, 'price': '300000', 'currency': 'UZS', 'rate': null,
          'rate_is_fallback': false, 'price_uzs': 300000, 'amount_uzs': 3000000,
        },
      ],
      'created_by': 5, 'created_at': '2026-12-14T10:00:00+05:00',
      'cancelled_at': null,
    });
    expect(sale.totalQty, 10);
    expect(sale.isCancelled, isFalse);
  });
}
