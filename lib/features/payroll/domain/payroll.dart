import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/stage.dart';

part 'payroll.freezed.dart';
part 'payroll.g.dart';

/// `PayrollRow`: hodimning oy hisobi.
@freezed
abstract class PayrollRow with _$PayrollRow {
  const PayrollRow._();

  const factory PayrollRow({
    required int workerId,
    required String fullName,
    required int filialId,
    required String position,
    required bool isActive,
    required int openingUzs,
    required int qty,
    required int earnedUzs,
    required int advancesUzs,
    required int paidUzs,
    required int closingUzs,
  }) = _PayrollRow;

  factory PayrollRow.fromJson(Map<String, dynamic> json) =>
      _$PayrollRowFromJson(json);

  Stage get stage => Stage.parse(position);
}

/// `PayrollOut`.
@freezed
abstract class Payroll with _$Payroll {
  const factory Payroll({
    required String month,
    int? filialId,
    @Default([]) List<PayrollRow> rows,
    @Default({}) Map<String, dynamic> totals,
  }) = _Payroll;

  factory Payroll.fromJson(Map<String, dynamic> json) =>
      _$PayrollFromJson(json);
}

/// `WorkLine`: hodim tafsilotidagi ish qatori.
@freezed
abstract class WorkLine with _$WorkLine {
  const factory WorkLine({
    required int id,
    required String date,
    required int batchId,
    required String batchCode,
    String? modelName,
    required String stage,
    required String stageName,
    required int qty,
    required int rateUzs,
    required int amountUzs,
  }) = _WorkLine;

  factory WorkLine.fromJson(Map<String, dynamic> json) =>
      _$WorkLineFromJson(json);
}

/// `AdvanceOut`.
@freezed
abstract class Advance with _$Advance {
  const factory Advance({
    required int id,
    required int workerId,
    String? workerName,
    required int amountUzs,
    required String date,
    String? note,
    int? balanceUzs,
    String? warning,
  }) = _Advance;

  factory Advance.fromJson(Map<String, dynamic> json) =>
      _$AdvanceFromJson(json);
}

/// `PaymentOut`: berilgan oylik.
@freezed
abstract class SalaryPayment with _$SalaryPayment {
  const factory SalaryPayment({
    required int id,
    required int workerId,
    String? workerName,
    required String period,
    required int amountUzs,
    required String date,
    String? note,
    int? balanceUzs,
    String? warning,
  }) = _SalaryPayment;

  factory SalaryPayment.fromJson(Map<String, dynamic> json) =>
      _$SalaryPaymentFromJson(json);
}

/// `WorkerPayrollOut`.
@freezed
abstract class WorkerPayroll with _$WorkerPayroll {
  const factory WorkerPayroll({
    required String month,
    required PayrollRow summary,
    @Default([]) List<WorkLine> works,
    @Default([]) List<Advance> advances,
    @Default([]) List<SalaryPayment> payments,
  }) = _WorkerPayroll;

  factory WorkerPayroll.fromJson(Map<String, dynamic> json) =>
      _$WorkerPayrollFromJson(json);
}
