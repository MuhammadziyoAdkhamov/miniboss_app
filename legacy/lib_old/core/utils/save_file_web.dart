import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Brauzer orqali yuklab beradi. URL darhol bekor qilinsa, ba'zi brauzerlar
/// yuklashni boshlab ulgurmaydi — shuning uchun biroz kutib bekor qilinadi.
Future<bool> saveAndOpenFile(String fileName, List<int> bytes) async {
  final blob = web.Blob(
    [Uint8List.fromList(bytes).toJS].toJS,
    web.BlobPropertyBag(
      type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    ),
  );
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName;
  web.document.body?.append(a);
  a.click();
  a.remove();
  Timer(const Duration(milliseconds: 1500), () => web.URL.revokeObjectURL(url));
  return true;
}
