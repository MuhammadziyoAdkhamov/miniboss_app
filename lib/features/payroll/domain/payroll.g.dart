// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollRow _$PayrollRowFromJson(Map<String, dynamic> json) => _PayrollRow(
  workerId: (json['worker_id'] as num).toInt(),
  fullName: json['full_name'] as String,
  filialId: (json['filial_id'] as num).toInt(),
  position: json['position'] as String,
  isActive: json['is_active'] as bool,
  openingUzs: (json['opening_uzs'] as num).toInt(),
  qty: (json['qty'] as num).toInt(),
  earnedUzs: (json['earned_uzs'] as num).toInt(),
  advancesUzs: (json['advances_uzs'] as num).toInt(),
  paidUzs: (json['paid_uzs'] as num).toInt(),
  closingUzs: (json['closing_uzs'] as num).toInt(),
);

Map<String, dynamic> _$PayrollRowToJson(_PayrollRow instance) =>
    <String, dynamic>{
      'worker_id': instance.workerId,
      'full_name': instance.fullName,
      'filial_id': instance.filialId,
      'position': instance.position,
      'is_active': instance.isActive,
      'opening_uzs': instance.openingUzs,
      'qty': instance.qty,
      'earned_uzs': instance.earnedUzs,
      'advances_uzs': instance.advancesUzs,
      'paid_uzs': instance.paidUzs,
      'closing_uzs': instance.closingUzs,
    };

_Payroll _$PayrollFromJson(Map<String, dynamic> json) => _Payroll(
  month: json['month'] as String,
  filialId: (json['filial_id'] as num?)?.toInt(),
  rows:
      (json['rows'] as List<dynamic>?)
          ?.map((e) => PayrollRow.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  totals: json['totals'] as Map<String, dynamic>? ?? const {},
);

Map<String, dynamic> _$PayrollToJson(_Payroll instance) => <String, dynamic>{
  'month': instance.month,
  'filial_id': instance.filialId,
  'rows': instance.rows.map((e) => e.toJson()).toList(),
  'totals': instance.totals,
};

_WorkLine _$WorkLineFromJson(Map<String, dynamic> json) => _WorkLine(
  id: (json['id'] as num).toInt(),
  date: json['date'] as String,
  batchId: (json['batch_id'] as num).toInt(),
  batchCode: json['batch_code'] as String,
  modelName: json['model_name'] as String?,
  stage: json['stage'] as String,
  stageName: json['stage_name'] as String,
  qty: (json['qty'] as num).toInt(),
  rateUzs: (json['rate_uzs'] as num).toInt(),
  amountUzs: (json['amount_uzs'] as num).toInt(),
);

Map<String, dynamic> _$WorkLineToJson(_WorkLine instance) => <String, dynamic>{
  'id': instance.id,
  'date': instance.date,
  'batch_id': instance.batchId,
  'batch_code': instance.batchCode,
  'model_name': instance.modelName,
  'stage': instance.stage,
  'stage_name': instance.stageName,
  'qty': instance.qty,
  'rate_uzs': instance.rateUzs,
  'amount_uzs': instance.amountUzs,
};

_Advance _$AdvanceFromJson(Map<String, dynamic> json) => _Advance(
  id: (json['id'] as num).toInt(),
  workerId: (json['worker_id'] as num).toInt(),
  workerName: json['worker_name'] as String?,
  amountUzs: (json['amount_uzs'] as num).toInt(),
  date: json['date'] as String,
  note: json['note'] as String?,
  balanceUzs: (json['balance_uzs'] as num?)?.toInt(),
  warning: json['warning'] as String?,
);

Map<String, dynamic> _$AdvanceToJson(_Advance instance) => <String, dynamic>{
  'id': instance.id,
  'worker_id': instance.workerId,
  'worker_name': instance.workerName,
  'amount_uzs': instance.amountUzs,
  'date': instance.date,
  'note': instance.note,
  'balance_uzs': instance.balanceUzs,
  'warning': instance.warning,
};

_SalaryPayment _$SalaryPaymentFromJson(Map<String, dynamic> json) =>
    _SalaryPayment(
      id: (json['id'] as num).toInt(),
      workerId: (json['worker_id'] as num).toInt(),
      workerName: json['worker_name'] as String?,
      period: json['period'] as String,
      amountUzs: (json['amount_uzs'] as num).toInt(),
      date: json['date'] as String,
      note: json['note'] as String?,
      balanceUzs: (json['balance_uzs'] as num?)?.toInt(),
      warning: json['warning'] as String?,
    );

Map<String, dynamic> _$SalaryPaymentToJson(_SalaryPayment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'worker_id': instance.workerId,
      'worker_name': instance.workerName,
      'period': instance.period,
      'amount_uzs': instance.amountUzs,
      'date': instance.date,
      'note': instance.note,
      'balance_uzs': instance.balanceUzs,
      'warning': instance.warning,
    };

_WorkerPayroll _$WorkerPayrollFromJson(Map<String, dynamic> json) =>
    _WorkerPayroll(
      month: json['month'] as String,
      summary: PayrollRow.fromJson(json['summary'] as Map<String, dynamic>),
      works:
          (json['works'] as List<dynamic>?)
              ?.map((e) => WorkLine.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      advances:
          (json['advances'] as List<dynamic>?)
              ?.map((e) => Advance.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      payments:
          (json['payments'] as List<dynamic>?)
              ?.map((e) => SalaryPayment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$WorkerPayrollToJson(_WorkerPayroll instance) =>
    <String, dynamic>{
      'month': instance.month,
      'summary': instance.summary.toJson(),
      'works': instance.works.map((e) => e.toJson()).toList(),
      'advances': instance.advances.map((e) => e.toJson()).toList(),
      'payments': instance.payments.map((e) => e.toJson()).toList(),
    };
