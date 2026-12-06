// S1 testleri: Firebase yerine sahte bir FirebaseAuth (firebase_auth_mocks) kullanılır.
// Görevi bitirince group'taki skip: satırını silin.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:sohbet_odasi/auth/auth_repository.dart';
import 'package:sohbet_odasi/auth/firebase_auth_repository.dart';

void main() {
  group(
    'S1 · FirebaseAuthRepository',
    skip: 'S1 görevi',
    () {
      test('kayıt olunca adıyla giriş yapılmış olur', () async {
        final auth = MockFirebaseAuth();
        final repository = FirebaseAuthRepository(auth: auth);

        await repository.register(
          name: 'Ayşe',
          email: 'ayse@hsd.dev',
          password: 'gizli123',
        );

        expect(auth.currentUser, isNotNull);
        expect(auth.currentUser!.displayName, 'Ayşe');
      });

      test('giriş yapınca watchUser kullanıcıyı verir', () async {
        final auth = MockFirebaseAuth(
          mockUser: MockUser(
            uid: 'u1',
            email: 'ayse@hsd.dev',
            displayName: 'Ayşe',
          ),
        );
        final repository = FirebaseAuthRepository(auth: auth);

        await repository.signIn(email: 'ayse@hsd.dev', password: 'gizli123');
        final user = await repository.watchUser().firstWhere((u) => u != null);

        expect(user!.id, 'u1');
        expect(user.name, 'Ayşe');
      });

      test('hatalı girişte anlaşılır bir AuthFailure fırlatılır', () async {
        final auth = MockFirebaseAuth();
        whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
            .on(auth)
            .thenThrow(FirebaseAuthException(code: 'invalid-credential'));
        final repository = FirebaseAuthRepository(auth: auth);

        await expectLater(
          repository.signIn(email: 'ayse@hsd.dev', password: 'yanlis1'),
          throwsA(
            isA<AuthFailure>().having(
              (failure) => failure.message,
              'mesaj',
              'E-posta ya da şifre hatalı',
            ),
          ),
        );
      });

      test('çıkış yapınca oturum kapanır', () async {
        final auth = MockFirebaseAuth(signedIn: true);
        final repository = FirebaseAuthRepository(auth: auth);

        await repository.signOut();

        expect(auth.currentUser, isNull);
      });
    },
  );
}
