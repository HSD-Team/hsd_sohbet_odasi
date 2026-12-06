// S5 testleri: mesaj balonu. Görevi bitirince group'taki skip: satırını silin.

import 'package:flutter_test/flutter_test.dart';
import 'package:sohbet_odasi/chat/widgets/message_bubble.dart';

import 'helpers.dart';

void main() {
  group(
    'S5 · Mesaj balonu',
    skip: 'S5 görevi',
    () {
      testWidgets('benim mesajım sağda, adım yazmaz', (tester) async {
        await tester.pumpWidget(
          wrap(MessageBubble(message: hello, isMine: true)),
        );

        expect(find.text('Selam!'), findsOneWidget);
        expect(find.text('14:05'), findsOneWidget);
        expect(find.text('Mert'), findsNothing);

        final screenWidth =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        expect(
          tester.getCenter(find.text('Selam!')).dx,
          greaterThan(screenWidth / 2),
        );
      });

      testWidgets('başkasının mesajı solda, gönderenin adıyla', (tester) async {
        await tester.pumpWidget(
          wrap(MessageBubble(message: hello, isMine: false)),
        );

        expect(find.text('Selam!'), findsOneWidget);
        expect(find.text('Mert'), findsOneWidget);
        expect(find.text('14:05'), findsOneWidget);

        final screenWidth =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        expect(
          tester.getCenter(find.text('Selam!')).dx,
          lessThan(screenWidth / 2),
        );
      });
    },
  );
}
