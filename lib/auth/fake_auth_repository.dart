import 'dart:async';

import 'app_user.dart';
import 'auth_repository.dart';

/// Firebase'siz giriş sistemi: demo modda ve testlerde kullanılır. Hazır.
///
/// Her e-posta kabul edilir; şifre en az 6 karakter olmalıdır.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? signedIn}) : _user = signedIn;

  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  Stream<AppUser?> watchUser() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    _checkPassword(password);
    _setUser(AppUser(id: email, name: email.split('@').first));
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _checkPassword(password);
    _setUser(AppUser(id: email, name: name));
  }

  @override
  Future<void> signOut() async => _setUser(null);

  void _checkPassword(String password) {
    if (password.length < 6) {
      throw const AuthFailure('Şifre en az 6 karakter olmalı');
    }
  }

  void _setUser(AppUser? user) {
    _user = user;
    _changes.add(user);
  }
}
