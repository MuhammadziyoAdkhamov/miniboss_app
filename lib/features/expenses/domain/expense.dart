import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense.freezed.dart';
part 'expense.g.dart';

/// `ExpenseOut`.
@freezed
abstract class Expense with _$Expense {
  const factory Expense({
    required int id,
    required int filialId,
    required String name,
    required String amount,
    required String currency,
    String? rate,
    @Default(false) bool rateIsFallback,
    required int amountUzs,
    required String date,
    String? note,
  }) = _Expense;

  factory Expense.fromJson(Map<String, dynamic> json) =>
      _$ExpenseFromJson(json);
}
