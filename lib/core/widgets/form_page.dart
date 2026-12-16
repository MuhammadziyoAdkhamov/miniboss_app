import 'package:flutter/material.dart';

import '../api/api_error.dart';
import '../api/idempotency.dart';
import 'banners.dart';
import 'dialogs.dart';
import 'failure_text.dart';
import 'save_button.dart';

/// Forma sahifasi: sarlavha, maydonlar, pastda "Saqlash".
/// Keng ekranda forma 640 px kenglikda markazda turadi.
///
/// Biror maydon o'zgargan bo'lsa, "orqaga" bosilganda so'raydi.
class FormPage extends StatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.onSave,
    required this.saving,
    this.saveLabel,
    this.actions = const [],
    this.dirty = false,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  /// `null` — tugma o'chiq (masalan, qoldiqdan oshdi).
  final VoidCallback? onSave;
  final bool saving;
  final String? saveLabel;
  final List<Widget> actions;

  /// Forma maydoni bo'lmagan o'zgarishlar (rasm, kalit) uchun.
  final bool dirty;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  /// Maydonni dastur emas, foydalanuvchi o'zgartirganini ajratish uchun.
  bool _touched = false;
  bool _changed = false;

  void _onChanged() {
    if (_touched && !_changed) setState(() => _changed = true);
  }

  Future<void> _askExit() async {
    final leave = await confirmAction(
      context,
      title: 'Saqlamasdan chiqilsinmi?',
      body: "Kiritilgan ma'lumotlar yo'qoladi.",
      confirmLabel: 'Chiqish',
      destructive: true,
    );
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !(_changed || widget.dirty),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askExit();
      },
      child: Listener(
        onPointerDown: (_) => _touched = true,
        child: Scaffold(
          appBar: AppBar(
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(widget.title),
            ),
            actions: widget.actions,
          ),
          body: Column(
            children: [
              const OfflineBanner(),
              Expanded(
                child: Form(
                  key: widget.formKey,
                  onChanged: _onChanged,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        children: [
                          // iOS "inset grouped": maydonlar bitta oq kartada.
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 18, 14, 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: widget.children,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SaveButton(
                onPressed: widget.onSave,
                saving: widget.saving,
                label: widget.saveLabel,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Forma saqlash mantig'i: idempotency kaliti, saqlanmoqda holati,
/// server xatosini maydonlarga tarqatish.
mixin SaveFormMixin<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  final saveKey = SaveKey();
  bool saving = false;
  Map<String, String> fieldErrors = const {};

  /// Maydon xatosi (server nomi bo'yicha).
  String? err(String field) => fieldErrors[field];

  /// [op] ga idempotency kaliti beriladi. Muvaffaqiyatda `true`.
  /// 422/409 xatolar maydon ostida, qolganlari snackbar orqali.
  Future<bool> runSave(
    Future<void> Function(String key) op, {
    bool validate = true,
    Map<String, String> codeToField = const {},
  }) async {
    if (saving) return false;
    if (validate && !(formKey.currentState?.validate() ?? true)) return false;
    setState(() {
      saving = true;
      fieldErrors = const {};
    });
    try {
      await op(saveKey.current);
      saveKey.onSuccess();
      return true;
    } on ApiFailure catch (e) {
      if (!e.isNetwork) saveKey.onServerRejected();
      if (!mounted) return false;
      final fields = {...e.fieldErrors};
      final mapped = e.code == null ? null : codeToField[e.code];
      if (mapped != null && e.message != null) {
        fields.putIfAbsent(mapped, () => e.message!);
      }
      if (e.isFieldLevel && fields.isNotEmpty) {
        setState(() => fieldErrors = fields);
      } else {
        showFailure(context, e);
      }
      return false;
    } catch (e) {
      if (mounted) showFailure(context, e);
      return false;
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
