import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage([FlutterSecureStorage? s])
    : _s = s ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  static const _access = 'access', _refresh = 'refresh';
  static const _pinHash = 'pin_hash',
      _pinSalt = 'pin_salt',
      _pinFails = 'pin_fails';

  Future<String?> access() => _s.read(key: _access);
  Future<String?> refresh() => _s.read(key: _refresh);

  Future<void> write(String access, String refresh) async {
    await _s.write(key: _access, value: access);
    await _s.write(key: _refresh, value: refresh);
  }

  Future<void> clearTokens() async {
    await _s.delete(key: _access);
    await _s.delete(key: _refresh);
  }

  Future<({String hash, String salt})?> pin() async {
    final h = await _s.read(key: _pinHash);
    final s = await _s.read(key: _pinSalt);
    return h == null || s == null ? null : (hash: h, salt: s);
  }

  Future<void> writePin(String hash, String salt) async {
    await _s.write(key: _pinHash, value: hash);
    await _s.write(key: _pinSalt, value: salt);
    await _s.write(key: _pinFails, value: '0');
  }

  Future<int> pinFails() async =>
      int.tryParse(await _s.read(key: _pinFails) ?? '') ?? 0;
  Future<void> setPinFails(int n) => _s.write(key: _pinFails, value: '$n');

  Future<void> clearPin() async {
    await _s.delete(key: _pinHash);
    await _s.delete(key: _pinSalt);
    await _s.delete(key: _pinFails);
  }
}
