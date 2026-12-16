import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../data/repositories.dart';
import '../../workers/domain/worker.dart';
import '../data/payroll_providers.dart';
import '../domain/payroll.dart';
import '../payroll_strings.dart';
import 'widgets/payroll_widgets.dart';

String? _positive(String? v) {
  if (v == null || v.trim().isEmpty) return null;
  final n = parseIntInput(v);
  return (n == null || n <= 0) ? PayrollStrings.amountPositive : null;
}

/// Hodim tanlash (faol hodimlar, tanlangan filial).
class _WorkerField extends ConsumerWidget {
  const _WorkerField({
    required this.value,
    required this.onChanged,
    required this.fixed,
    this.serverError,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final bool fixed;
  final String? serverError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filial = ref.watch(selectedFilialProvider);
    final workers =
        ref.watch(activeWorkersProvider(filial)).value ?? const <Worker>[];
    final byId = {for (final w in workers) w.id: w};
    return AppDropdown<int>(
      label: PayrollStrings.worker,
      required: !fixed,
      enabled: !fixed,
      value: value,
      items: [for (final w in workers) w.id],
      itemLabel: (id) {
        final w = byId[id]!;
        return '${w.fullName} · ${w.stage.position}';
      },
      serverError: serverError,
      onChanged: onChanged,
    );
  }
}

/// "Avans berish" / avansni tahrirlash.
class AdvanceFormScreen extends ConsumerStatefulWidget {
  const AdvanceFormScreen({super.key, this.advance, this.workerId});

  final Advance? advance;
  final int? workerId;

  @override
  ConsumerState<AdvanceFormScreen> createState() => _AdvanceFormScreenState();
}

class _AdvanceFormScreenState extends ConsumerState<AdvanceFormScreen>
    with SaveFormMixin {
  late int? _worker = widget.advance?.workerId ?? widget.workerId;
  late final _amount = TextEditingController(
    text: widget.advance == null ? '' : '${widget.advance!.amountUzs}',
  );
  late final _note = TextEditingController(text: widget.advance?.note);
  late DateTime _date = parseApiDate(widget.advance?.date) ?? today();

  bool get _fixed => widget.advance != null || widget.workerId != null;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(payrollRepositoryProvider).advances;
    final note = _note.text.trim();
    final body = {
      'amount_uzs': parseIntInput(_amount.text),
      'date': apiDate(_date),
      'note': note.isEmpty ? null : note,
    };
    Advance? saved;
    final ok = await runSave((key) async {
      if (widget.advance == null) {
        saved = await repo.create({...body, 'worker_id': _worker}, key);
      } else {
        saved = await repo.update(widget.advance!.id, body);
      }
    });
    if (!ok || !mounted) return;
    if (saved?.warning == 'NEGATIVE_BALANCE') {
      showSnack(context, PayrollStrings.negative);
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: widget.advance == null
          ? PayrollStrings.giveAdvance
          : PayrollStrings.editAdvance,
      formKey: formKey,
      saving: saving,
      onSave: _save,
      children: [
        _WorkerField(
          value: _worker,
          fixed: _fixed,
          serverError: err('worker_id'),
          onChanged: (v) => setState(() => _worker = v),
        ),
        AppTextField(
          controller: _amount,
          label: PayrollStrings.amount,
          required: true,
          keyboardType: TextInputType.number,
          inputFormatters: [digitsOnly],
          validator: _positive,
          serverError: err('amount_uzs'),
        ),
        DateField(
          label: PayrollStrings.date,
          value: _date,
          serverError: err('date'),
          onChanged: (d) => setState(() => _date = d),
        ),
        AppTextField(
          controller: _note,
          label: PayrollStrings.note,
          maxLines: 2,
          serverError: err('note'),
        ),
      ],
    );
  }
}

/// "Oylik berish": summa standart — hodimning shu oy qoldig'i.
class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({super.key, required this.month, this.workerId});

  final DateTime month;
  final int? workerId;

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen>
    with SaveFormMixin {
  late int? _worker = widget.workerId;
  late DateTime _month = DateTime(widget.month.year, widget.month.month);
  DateTime _date = today();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  int _loadToken = 0;

  /// Tanlangan hodim va oy uchun qoldiq (yuklanmagan bo'lsa null).
  int? _closing;

  @override
  void initState() {
    super.initState();
    _loadDefault();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Hodim yoki oy o'zgarsa summani qoldiq bilan to'ldirish.
  Future<void> _loadDefault() async {
    final id = _worker;
    if (id == null) return;
    final token = ++_loadToken;
    try {
      final w = await ref
          .read(payrollRepositoryProvider)
          .worker(id, apiMonth(_month));
      if (!mounted || token != _loadToken) return;
      final c = w.summary.closingUzs;
      setState(() {
        _closing = c;
        _amount.text = c > 0 ? '$c' : '';
      });
    } catch (_) {
      // Standart summa shart emas: foydalanuvchi o'zi kiritadi.
    }
  }

  Future<void> _save() async {
    final repo = ref.read(payrollRepositoryProvider).payments;
    final note = _note.text.trim();
    // Qoldiqdan ko'p berilsa — xato bosilgan bo'lishi mumkin, so'raymiz.
    final amount = parseIntInput(_amount.text) ?? 0;
    final closing = _closing;
    if (closing != null && amount > closing && amount > 0) {
      final go = await confirmAction(
        context,
        title: "Qoldiqdan ko'p",
        body:
            'Qoldiq: ${formatSum(closing)}.\n'
            'Berilmoqda: ${formatSum(amount)}.\n'
            'Ortig\'i qarz bo\'lib qoladi. Davom etilsinmi?',
        confirmLabel: 'Berish',
        destructive: true,
      );
      if (!go || !mounted) return;
    }
    SalaryPayment? saved;
    final ok = await runSave(
      (key) async => saved = await repo.create({
        'worker_id': _worker,
        'period': apiMonth(_month),
        'amount_uzs': parseIntInput(_amount.text),
        'date': apiDate(_date),
        'note': note.isEmpty ? null : note,
      }, key),
    );
    if (!ok || !mounted) return;
    if (saved?.warning == 'NEGATIVE_BALANCE') {
      showSnack(context, PayrollStrings.negative);
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: PayrollStrings.giveSalary,
      formKey: formKey,
      saving: saving,
      onSave: _save,
      children: [
        _WorkerField(
          value: _worker,
          fixed: widget.workerId != null,
          serverError: err('worker_id'),
          onChanged: (v) {
            setState(() {
              _worker = v;
              _closing = null;
            });
            _loadDefault();
          },
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: req(PayrollStrings.month),
              errorText: err('period'),
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
            ),
            child: MonthSwitcher(
              month: _month,
              card: false,
              onChanged: (m) {
                setState(() {
                  _month = m;
                  _closing = null;
                });
                _loadDefault();
              },
            ),
          ),
        ),
        AppTextField(
          controller: _amount,
          label: PayrollStrings.amount,
          required: true,
          keyboardType: TextInputType.number,
          inputFormatters: [digitsOnly],
          validator: _positive,
          serverError: err('amount_uzs'),
        ),
        DateField(
          label: PayrollStrings.date,
          value: _date,
          serverError: err('date'),
          onChanged: (d) => setState(() => _date = d),
        ),
        AppTextField(
          controller: _note,
          label: PayrollStrings.note,
          maxLines: 2,
          serverError: err('note'),
        ),
      ],
    );
  }
}
