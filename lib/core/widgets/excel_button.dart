import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../network/api_exception.dart';
import '../network/api_mode.dart';
import '../network/dio_provider.dart';
import 'ui.dart';

/// Serverdan Excel faylini yuklab, telefonda saqlaydi va ochadi. Demo rejimda server yo'qligini aytadi.
class ExcelButton extends ConsumerStatefulWidget {
  const ExcelButton({super.key, required this.path, required this.fileName});
  final String path;
  final String fileName;

  @override
  ConsumerState<ExcelButton> createState() => _ExcelButtonState();
}

class _ExcelButtonState extends ConsumerState<ExcelButton> {
  bool _busy = false;

  Future<void> _download() async {
    final l = context.l10n;
    if (!ref.read(apiModeProvider)) {
      context.toast(l.serverNotConnected);
      return;
    }
    setState(() => _busy = true);
    try {
      final r = await apiCall(
        () => ref
            .read(dioProvider)
            .get<List<int>>(
              widget.path,
              options: Options(responseType: ResponseType.bytes),
            ),
      );
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/${widget.fileName}');
      await file.writeAsBytes(r.data ?? const []);
      if (!mounted) return;
      context.toast(l.excelDone);
      await OpenFilex.open(file.path);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => GoldButton(
    label: context.l10n.excelDownload,
    icon: CupertinoIcons.table,
    busy: _busy,
    onPressed: _download,
  );
}
