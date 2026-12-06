// S6 testleri: mesaj listesi. Görevi bitirince group'taki skip: satırını silin.

import 'package:flutter_test/flutter_test.dart';
import 'package:sohbet_odasi/chat/message.dart';
import 'package:sohbet_odasi/chat/widgets/message_bubble.dart';
import 'package:sohbet_odasi/chat/widgets/message_list.dart';

import 'helpers.dart';

Message _message(String id, String text, String senderId, int minute) =>
    Message(
      id: id,
      text: text,
      senderId: senderId,
      senderName: senderId == ayse.id ? ayse.name : mert.name,
      createdAt: DateTime(2026, 12, 1, 14, minute),
    );

/// Belirli bir mesajın balonunu bulur.
Finder _bubbleOf(String id) => find.byWidgetPredicate(
  (widget) => widget is MessageBubble && widget.message.id == id,
);

void main() {
  group(
    'S6 · Mesaj listesi',
    skip: 'S6 görevi',
    () {
      testWidgets('mesaj yoksa davet yazısı görünür', (tester) async {
        await tester.pumpWidget(
          wrap(MessageList(messages: const [], currentUserId: ayse.id)),
        );

        expect(
          find.text('Henüz mesaj yok. İlk mesajı sen yaz!'),
          findsOneWidget,
        );
      });

      testWidgets('her mesaj bir balon; benimkiler isMine', (tester) async {
        final messages = [
          _message('m3', 'Görüşürüz', ayse.id, 7),
          _message('m2', 'Selam Mert', ayse.id, 6),
          _message('m1', 'Selam!', mert.id, 5),
        ];

        await tester.pumpWidget(
          wrap(MessageList(messages: messages, currentUserId: ayse.id)),
        );

        expect(find.byType(MessageBubble), findsNWidgets(3));
        expect(
          find.byWidgetPredicate((w) => w is MessageBubble && w.isMine),
          findsNWidgets(2),
        );
      });

      testWidgets('en yeni mesaj en altta', (tester) async {
        final messages = [
          _message('m3', 'Görüşürüz', ayse.id, 7),
          _message('m1', 'Selam!', mert.id, 5),
        ];

        await tester.pumpWidget(
          wrap(MessageList(messages: messages, currentUserId: ayse.id)),
        );

        expect(
          tester.getCenter(_bubbleOf('m3')).dy,
          greaterThan(tester.getCenter(_bubbleOf('m1')).dy),
        );
      });
    },
  );
}
