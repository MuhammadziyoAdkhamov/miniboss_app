import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'dio_client.dart';
import 'page.dart';

/// Oddiy CRUD resurs uchun umumiy repository.
class CrudRepository<T> {
  CrudRepository(this.api, this.path, this.fromJson);

  final ApiClient api;
  final String path;
  final T Function(Map<String, dynamic>) fromJson;

  Future<PageOut<T>> list(Map<String, dynamic> query) async {
    final json = await api.get<Map<String, dynamic>>(path, query: query);
    return PageOut.fromJson(json, fromJson);
  }

  Future<T> get(int id) async =>
      fromJson(await api.get<Map<String, dynamic>>('$path/$id'));

  Future<T> create(Map<String, dynamic> body, String idempotencyKey) async =>
      fromJson(
        await api.post<Map<String, dynamic>>(
          path,
          data: body,
          idempotencyKey: idempotencyKey,
        ),
      );

  Future<T> update(int id, Map<String, dynamic> body) async =>
      fromJson(await api.patch<Map<String, dynamic>>('$path/$id', data: body));

  /// Javob (masalan `{deactivated: true}`) qaytariladi.
  Future<dynamic> delete(int id) => api.delete<dynamic>('$path/$id');
}

/// Rasm yuklash (multipart).
Future<Map<String, dynamic>> uploadImage(
  ApiClient api,
  String path,
  Uint8List bytes,
  String filename,
) {
  final form = FormData.fromMap({
    'file': MultipartFile.fromBytes(
      bytes,
      filename: filename,
      contentType: DioMediaType('image', 'jpeg'),
    ),
  });
  return api.post<Map<String, dynamic>>(path, data: form);
}
