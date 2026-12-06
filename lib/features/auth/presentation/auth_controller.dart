import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/storage/settings.dart';
import '../../../core/storage/token_storage.dart';
import '../../../data/local/database_provider.dart';
import '../data/auth_repository.dart';
import '../domain/user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

class AuthLoggedIn extends AuthState {
  const AuthLoggedIn(
    this.user, {
    this.locked = false,
    this.needsPinSetup = false,
    this.demo = false,
  });
  final AuthUser user;
  final bool locked;
  final bool needsPinSetup;
  final bool demo;
}

const kMaxPinFails = 5;

class AuthController extends Notifier<AuthState> {
  static const _kUser = 'cached_user';

  TokenStorage get _tokens => ref.read(tokenStorageProvider);
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    ref.listen(sessionExpiredProvider, (_, _) => _expire());
    Future.microtask(_init);
    return const AuthLoading();
  }

  AuthUser? get user => switch (state) {
    AuthLoggedIn(:final user) => user,
    _ => null,
  };

  Future<void> _init() async {
    if (await _tokens.refresh() == null) {
      state = const AuthLoggedOut();
      return;
    }
    final cached = _readCached();
    if (cached == null) {
      try {
        final u = await _repo.me();
        _cache(u);
        state = AuthLoggedIn(u, locked: await _tokens.pin() != null);
      } on ApiException {
        state = const AuthLoggedOut();
      }
      return;
    }
    state = AuthLoggedIn(cached, locked: await _tokens.pin() != null);
    refreshProfile();
  }

  void enterDemo(AuthUser user) => state = AuthLoggedIn(user, demo: true);

  void updateUser(AuthUser u) {
    final s = state;
    if (s is AuthLoggedIn) {
      _cache(u);
      state = AuthLoggedIn(
        u,
        locked: s.locked,
        needsPinSetup: s.needsPinSetup,
        demo: s.demo,
      );
    }
  }

  Future<void> refreshProfile() async {
    if (state case AuthLoggedIn(demo: true)) return;
    try {
      final u = await _repo.me();
      _cache(u);
      final s = state;
      if (s is AuthLoggedIn) {
        state = AuthLoggedIn(
          u,
          locked: s.locked,
          needsPinSetup: s.needsPinSetup,
        );
      }
    } on ApiException catch (_) {}
  }

  Future<void> login(String phone, String password) async {
    final t = await _repo.login(phone, password);
    await _tokens.write(t.access, t.refresh);
    final AuthUser u;
    try {
      u = await _repo.me();
    } on ApiException {
      await _tokens.clearTokens();
      rethrow;
    }
    final prev = _readCached();
    if (prev != null && prev.id != u.id) {
      await ref.read(databaseProvider).wipe();
      await _tokens.clearPin();
    }
    _cache(u);
    state = AuthLoggedIn(u, needsPinSetup: await _tokens.pin() == null);
  }

  Future<void> logout() async {
    if (state case AuthLoggedIn(demo: true)) {
      state = const AuthLoggedOut();
      return;
    }
    try {
      await _repo.logout().timeout(const Duration(seconds: 3));
    } catch (_) {}
    await _clear();
  }

  Future<void> _expire() async {
    await _tokens.clearTokens();
    state = const AuthLoggedOut();
  }

  Future<void> _clear() async {
    try {
      await _tokens.clearTokens();
      await _tokens.clearPin();
      await ref.read(sharedPrefsProvider).remove(_kUser);
      await ref.read(databaseProvider).wipe();
    } finally {
      state = const AuthLoggedOut();
    }
  }

  // ---- PIN ----
  static String _hash(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  Future<void> setPin(String pin) async {
    final salt = base64Url.encode(
      List.generate(16, (_) => Random.secure().nextInt(256)),
    );
    await _tokens.writePin(_hash(pin, salt), salt);
    final s = state;
    if (s is AuthLoggedIn) state = AuthLoggedIn(s.user);
  }

  void skipPinSetup() {
    final s = state;
    if (s is AuthLoggedIn) state = AuthLoggedIn(s.user);
  }

  void lock() async {
    final s = state;
    if (s is AuthLoggedIn &&
        !s.demo &&
        !s.locked &&
        await _tokens.pin() != null) {
      state = AuthLoggedIn(s.user, locked: true);
    }
  }

  /// To'g'ri bo'lsa `null`; xato bo'lsa qolgan urinishlar soni (0 → chiqarib yuborildi).
  Future<int?> unlock(String pin) async {
    final p = await _tokens.pin();
    final s = state;
    if (p == null || s is! AuthLoggedIn) return null;
    if (_hash(pin, p.salt) == p.hash) {
      await _tokens.setPinFails(0);
      state = AuthLoggedIn(s.user);
      return null;
    }
    final fails = await _tokens.pinFails() + 1;
    if (fails >= kMaxPinFails) {
      await logout();
      return 0;
    }
    await _tokens.setPinFails(fails);
    return kMaxPinFails - fails;
  }

  // ---- kesh ----
  AuthUser? _readCached() {
    final raw = ref.read(sharedPrefsProvider).getString(_kUser);
    if (raw == null) return null;
    try {
      return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  void _cache(AuthUser u) => ref
      .read(sharedPrefsProvider)
      .setString(
        _kUser,
        jsonEncode({
          'id': u.id,
          'fio': u.fio,
          'rol': u.role.name,
          'telefon': u.phone,
          'bolim_id': u.departmentId,
          'rasm_url': u.photoUrl,
          'rasm_kichik_url': u.photoSmallUrl,
          'belgilangan_oylik': u.monthlySalary,
          'ism': u.firstName,
          'familiya': u.lastName,
          'tugilgan_sana': u.birthDate,
          'manzil': u.address,
          'qoshimcha_telefon': u.extraPhone,
          'filial_id': u.branch,
        }),
      );
}

final authProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
