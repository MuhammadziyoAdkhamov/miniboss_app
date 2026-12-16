import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../api/api_config.dart';

/// Rasm manzili: server nisbiy yo'l bersa, server ildiziga qo'shiladi.
String? absoluteUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  final root = Uri.parse(kApiUrl).replace(path: '').toString();
  return '${root.endsWith('/') ? root.substring(0, root.length - 1) : root}'
      '${path.startsWith('/') ? '' : '/'}$path';
}

/// Kamera yoki galereyadan rasm: 1600 px dan katta bo'lsa kichraytiriladi,
/// JPEG (85%) qilib qaytariladi. Bekor qilinsa — `null`.
Future<Uint8List?> pickPhoto(ImageSource source) async {
  final file = await ImagePicker().pickImage(source: source);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return bytes;
  final resized = decoded.width > 1600 || decoded.height > 1600
      ? img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? 1600 : null,
          height: decoded.height > decoded.width ? 1600 : null,
        )
      : decoded;
  return img.encodeJpg(resized, quality: 85);
}

/// Rasmni butun ekranda ochish (barmoq bilan kattalashtiriladi).
Future<void> showPhotoFullscreen(BuildContext context, String url) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              maxScale: 5,
              child: Image.network(absoluteUrl(url) ?? url),
            ),
          ),
        ),
      ),
    );
