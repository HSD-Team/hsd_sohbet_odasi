import 'package:firebase_auth/firebase_auth.dart';

import 'app_user.dart';
import 'auth_repository.dart';

const _waiting = 'Firebase girişi henüz yazılmadı — (S1 görevi bekliyor)';

/// Firebase Authentication ile giriş sistemi.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth})
    : auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth auth;

  // TODO(S1) · Orta: Firebase ile kayıt, giriş ve çıkış
  // Ne yapacaksınız: Aşağıdaki dört metodu Firebase Auth ile yazın. Firebase'in hatalarını
  //   kullanıcının anlayacağı Türkçe mesajlara çevirin (en alttaki messageOf hazır).
  // Adımlar:
  //   1) watchUser: auth.userChanges() her oturum ve profil değişiminde bir User? verir.
  //      Onu AppUser'a çevirin:
  //        return auth.userChanges().map((user) => user == null ? null : toAppUser(user));
  //   2) signIn: await auth.signInWithEmailAndPassword(email: email, password: password);
  //      Bunu try / on FirebaseAuthException catch (e) ile sarın; hatada:
  //        throw AuthFailure(messageOf(e));
  //   3) register: önce hesabı açın, sonra adı kaydedin:
  //        final credential = await auth.createUserWithEmailAndPassword(...);
  //        await credential.user!.updateDisplayName(name);
  //      Hataları 2. adımdaki gibi çevirin.
  //   4) signOut: await auth.signOut();
  //   5) Metotlardaki eski satırları (Stream.value(null) ve throw AuthFailure(_waiting))
  //      ve en üstteki _waiting sabitini silin.
  // Bitti mi?: test/firebase_auth_repository_test.dart → S1 testleri skip'siz geçer.
  //   Uygulamada kayıt olun: Firebase Console → Authentication'da kullanıcınız görünür.

  @override
  Stream<AppUser?> watchUser() => Stream.value(null);

  @override
  Future<void> signIn({required String email, required String password}) =>
      throw const AuthFailure(_waiting);

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => throw const AuthFailure(_waiting);

  @override
  Future<void> signOut() => throw const AuthFailure(_waiting);
}

/// Firebase'in User'ını uygulamanın AppUser'ına çevirir. Hazır.
///
/// Kullanıcının adı yoksa e-postasının @ öncesi kullanılır.
AppUser toAppUser(User user) {
  final name = user.displayName;
  return AppUser(
    id: user.uid,
    name: name != null && name.isNotEmpty
        ? name
        : (user.email ?? 'isimsiz').split('@').first,
  );
}

/// Firebase'in hata kodunu kullanıcıya gösterilecek mesaja çevirir. Hazır.
String messageOf(FirebaseAuthException e) => switch (e.code) {
  'invalid-email' => 'Geçerli bir e-posta yazın',
  'user-not-found' ||
  'wrong-password' ||
  'invalid-credential' => 'E-posta ya da şifre hatalı',
  'email-already-in-use' => 'Bu e-postayla açılmış bir hesap zaten var',
  'weak-password' => 'Şifre en az 6 karakter olmalı',
  'too-many-requests' => 'Çok fazla deneme yapıldı, biraz bekleyin',
  'network-request-failed' => 'İnternet bağlantınızı kontrol edin',
  _ => 'Giriş yapılamadı (${e.code})',
};
