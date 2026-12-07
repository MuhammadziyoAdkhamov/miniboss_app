import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_exception.dart';
import '../network/api_mode.dart';
import '../network/dio_provider.dart';
import '../utils/save_file.dart';
import 'ui.dart';

/// Serverdan Excel faylini yuklab, telefonda saqlab ochadi (web'da — yuklab beradi). Demo rejimda server yo'qligini aytadi.
class ExcelButton extends ConsumerStatefulWidget {
  const ExcelButton({
    super.key,
    required this.path,
    required this.fileName,
    this.label,
  });
  final String path;
  final String fileName;

  /// Bir sahifada bir nechta tugma bo'lsa — qaysi fayl ekani.
  final String? label;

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
      final opened = await saveAndOpenFile(widget.fileName, r.data ?? const []);
      if (!mounted) return;
      context.toast(opened ? l.excelDone : l.fileOpenFailed);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => GoldButton(
    label: widget.label ?? context.l10n.excelDownload,
    icon: CupertinoIcons.table,
    busy: _busy,
    onPressed: _download,
  );
}
