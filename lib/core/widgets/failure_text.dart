import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../api/api_error.dart';

/// Xatoni foydalanuvchi matniga aylantiradi (TZ 8-bo'lim).
String failureText(BuildContext context, Object error) {
  final l = AppL10n.of(context);
  final f = ApiFailure.from(error);
  return switch (f.kind) {
    FailureKind.network => l.errorNetwork,
    // Server sababini aytadi: "Bu yozuvni faqat uni kiritgan ...".
    FailureKind.forbidden => f.message ?? l.errorForbidden,
    FailureKind.server => l.errorServer,
    FailureKind.notFound => f.message ?? l.errorNotFound,
    FailureKind.rateLimited => f.message ?? l.loginBlocked,
    _ => f.message ?? l.errorUnknown,
  };
}

/// Pastda qisqa xabar.
void showSnack(
  BuildContext context,
  String text, {
  Duration duration = const Duration(seconds: 2),
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: duration));
}

/// Xatoni snackbar orqali ko'rsatadi.
void showFailure(BuildContext context, Object error) => showSnack(
  context,
  failureText(context, error),
  duration: const Duration(seconds: 4),
);
