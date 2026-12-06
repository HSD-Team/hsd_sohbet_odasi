// Message modeli testleri. Baştan beri açıktır ve geçer.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sohbet_odasi/chat/message.dart';

void main() {
  test('Firestore dokümanından mesaj oluşturulur', () {
    final message = Message.fromMap('abc', {
      'text': 'Merhaba',
      'senderId': 'u1',
      'senderName': 'Ayşe',
      'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1, 14, 5)),
    });

    expect(message.id, 'abc');
    expect(message.text, 'Merhaba');
    expect(message.senderName, 'Ayşe');
    expect(message.createdAt, DateTime(2026, 12, 1, 14, 5));
  });

  test('sunucu saati henüz yoksa telefonun saati kullanılır', () {
    final message = Message.fromMap('abc', {
      'text': 'Merhaba',
      'senderId': 'u1',
      'senderName': 'Ayşe',
      'createdAt': null,
    });

    expect(DateTime.now().difference(message.createdAt).inSeconds, lessThan(5));
  });
}
