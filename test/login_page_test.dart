// S2 testleri: giriş ve kayıt ekranı. Görevi bitirince group'taki skip: satırını silin.

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sohbet_odasi/auth/auth_bloc.dart';
import 'package:sohbet_odasi/auth/auth_repository.dart';
import 'package:sohbet_odasi/auth/fake_auth_repository.dart';
import 'package:sohbet_odasi/auth/login_page.dart';

/// Her girişi reddeden sahte repository.
class _RejectingAuthRepository extends FakeAuthRepository {
  @override
  Future<void> signIn({required String email, required String password}) async {
    throw const AuthFailure('E-posta ya da şifre hatalı');
  }
}

Future<void> _pumpLogin(WidgetTester tester, AuthRepository repository) async {
  await tester.pumpWidget(
    BlocProvider(
      create: (_) => AuthBloc(repository)..add(const AuthSubscribed()),
      child: const MaterialApp(home: LoginPage()),
    ),
  );
  await tester.pump();
}

void main() {
  group(
    'S2 · Giriş ekranı',
    skip: 'S2 görevi',
    () {
      testWidgets('boş formda uyarılar görünür', (tester) async {
        await _pumpLogin(tester, FakeAuthRepository());

        await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
        await tester.pump();

        expect(find.text('E-posta gerekli'), findsOneWidget);
        expect(find.text('Şifre en az 6 karakter olmalı'), findsOneWidget);
      });

      testWidgets('kayıt moduna geçince Ad alanı çıkar', (tester) async {
        await _pumpLogin(tester, FakeAuthRepository());

        await tester.tap(find.text('Hesabın yok mu? Kayıt ol'));
        await tester.pump();

        expect(find.widgetWithText(TextField, 'Ad'), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'Kayıt ol'), findsOneWidget);
      });

      testWidgets('giriş hatası SnackBar ile gösterilir', (tester) async {
        await _pumpLogin(tester, _RejectingAuthRepository());

        await tester.enterText(
          find.widgetWithText(TextField, 'E-posta'),
          'ayse@hsd.dev',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Şifre'),
          'gizli123',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text('E-posta ya da şifre hatalı'),
          ),
          findsOneWidget,
        );
      });
    },
  );
}
