// AuthBloc testleri. Baştan beri açıktır ve geçer; blocTest yazarken örnek alın.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sohbet_odasi/auth/app_user.dart';
import 'package:sohbet_odasi/auth/auth_bloc.dart';
import 'package:sohbet_odasi/auth/fake_auth_repository.dart';

void main() {
  blocTest<AuthBloc, AuthState>(
    'açılışta kimse giriş yapmamışsa giriş ekranı',
    build: () => AuthBloc(FakeAuthRepository()),
    act: (bloc) => bloc.add(const AuthSubscribed()),
    expect: () => [const AuthSignedOut()],
  );

  blocTest<AuthBloc, AuthState>(
    'giriş yapınca önce "gönderiliyor", sonra kullanıcı gelir',
    build: () => AuthBloc(FakeAuthRepository()),
    act: (bloc) async {
      bloc.add(const AuthSubscribed());
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const AuthSignInRequested(email: 'ayse@hsd.dev', password: 'gizli123'),
      );
    },
    expect: () => [
      const AuthSignedOut(),
      const AuthSignedOut(isSubmitting: true),
      const AuthSignedIn(AppUser(id: 'ayse@hsd.dev', name: 'ayse')),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'kısa şifrede hata mesajı gelir',
    build: () => AuthBloc(FakeAuthRepository()),
    act: (bloc) async {
      bloc.add(const AuthSubscribed());
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const AuthSignInRequested(email: 'ayse@hsd.dev', password: '123'),
      );
    },
    expect: () => [
      const AuthSignedOut(),
      const AuthSignedOut(isSubmitting: true),
      const AuthSignedOut(error: 'Şifre en az 6 karakter olmalı'),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'çıkış yapınca giriş ekranına dönülür',
    build: () => AuthBloc(
      FakeAuthRepository(
        signedIn: const AppUser(id: 'u1', name: 'Ayşe'),
      ),
    ),
    act: (bloc) async {
      bloc.add(const AuthSubscribed());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthSignOutRequested());
    },
    expect: () => [
      const AuthSignedIn(AppUser(id: 'u1', name: 'Ayşe')),
      const AuthSignedOut(),
    ],
  );
}
