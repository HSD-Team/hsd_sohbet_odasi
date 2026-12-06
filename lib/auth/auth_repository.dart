import 'app_user.dart';

/// Giriş sistemi. AuthBloc yalnızca bu arayüzü tanır; arkasında Firebase mi yoksa
/// sahte sınıf mı olduğunu bilmez.
abstract class AuthRepository {
  /// Oturum değiştikçe yeni değer verir: giriş yapan kullanıcı ya da null.
  Stream<AppUser?> watchUser();

  Future<void> signIn({required String email, required String password});

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}

/// Kullanıcıya gösterilecek, anlaşılır bir giriş hatası.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
