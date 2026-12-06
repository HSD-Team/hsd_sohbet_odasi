// S3 testleri: gerçek Firestore yerine sahte bir Firestore (fake_cloud_firestore)
// kullanılır. Görevi bitirince group'taki skip: satırını silin.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sohbet_odasi/chat/firestore_chat_repository.dart';

import 'helpers.dart';

void main() {
  group(
    'S3 · FirestoreChatRepository',
    skip: 'S3 görevi',
    () {
      test('gönderilen mesaj messages koleksiyonuna yazılır', () async {
        final firestore = FakeFirebaseFirestore();
        final repository = FirestoreChatRepository(firestore: firestore);

        await repository.sendMessage(text: 'Merhaba', sender: ayse);

        final docs = (await firestore.collection('messages').get()).docs;
        expect(docs, hasLength(1));
        final data = docs.single.data();
        expect(data['text'], 'Merhaba');
        expect(data['senderId'], ayse.id);
        expect(data['senderName'], ayse.name);
        expect(data['createdAt'], isA<Timestamp>());
      });

      test('mesajlar en yenisi başta gelir', () async {
        final firestore = FakeFirebaseFirestore();
        for (final (text, hour) in [
          ('ilk', 10),
          ('üçüncü', 12),
          ('ikinci', 11),
        ]) {
          await firestore.collection('messages').add({
            'text': text,
            'senderId': mert.id,
            'senderName': mert.name,
            'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1, hour)),
          });
        }
        final repository = FirestoreChatRepository(firestore: firestore);

        final messages = await repository.watchMessages().first;

        expect(messages.map((m) => m.text), ['üçüncü', 'ikinci', 'ilk']);
      });

      test('yeni mesaj gelince liste kendiliğinden güncellenir', () async {
        final firestore = FakeFirebaseFirestore();
        final repository = FirestoreChatRepository(firestore: firestore);

        final lengths = repository.watchMessages().map((list) => list.length);
        expect(lengths, emitsInOrder([0, 1]));

        await repository.sendMessage(text: 'Merhaba', sender: ayse);
      });

      test('en fazla 50 mesaj gelir', () async {
        final firestore = FakeFirebaseFirestore();
        for (var i = 0; i < 55; i++) {
          await firestore.collection('messages').add({
            'text': 'mesaj $i',
            'senderId': mert.id,
            'senderName': mert.name,
            'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1, 10, i)),
          });
        }
        final repository = FirestoreChatRepository(firestore: firestore);

        final messages = await repository.watchMessages().first;

        expect(messages, hasLength(50));
        expect(messages.first.text, 'mesaj 54');
      });
    },
  );
}
