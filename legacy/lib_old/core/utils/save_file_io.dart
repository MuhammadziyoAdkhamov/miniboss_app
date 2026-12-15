import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// Faylni hujjatlar papkasiga yozib ochadi. Ochilmasa (masalan, Excel ochadigan
/// ilova yo'q) — false.
Future<bool> saveAndOpenFile(String fileName, List<int> bytes) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes);
  final r = await OpenFilex.open(file.path);
  return r.type == ResultType.done;
}
