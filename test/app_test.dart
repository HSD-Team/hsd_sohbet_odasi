// Uygulamanın baştan sona açıldığını kontrol eder. Baştan beri açıktır ve geçer.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sohbet_odasi/app.dart';
import 'package:sohbet_odasi/auth/fake_auth_repository.dart';
import 'package:sohbet_odasi/auth/login_page.dart';
import 'package:sohbet_odasi/chat/chat_page.dart';
import 'package:sohbet_odasi/chat/fake_chat_repository.dart';

void main() {
  testWidgets('giriş ekranı açılır, giriş yapınca sohbet ekranı gelir', (
    tester,
  ) async {
    await tester.pumpWidget(
      SohbetApp(
        authRepository: FakeAuthRepository(),
        chatRepository: FakeChatRepository(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'E-posta'),
      'ayse@hsd.dev',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Şifre'), 'gizli123');
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
  });
}
