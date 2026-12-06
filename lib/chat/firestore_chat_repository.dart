import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/app_user.dart';
import 'chat_repository.dart';
import 'message.dart';

/// Mesajları Firestore'daki `messages` koleksiyonunda tutar.
///
/// Bir mesaj dokümanı: { text, senderId, senderName, createdAt }
class FirestoreChatRepository implements ChatRepository {
  FirestoreChatRepository({FirebaseFirestore? firestore})
    : firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore firestore;

  // TODO(S3) · Orta: Firestore'a yazmak ve canlı dinlemek
  // Ne yapacaksınız: Mesaj göndermeyi ve mesajları canlı dinlemeyi Firestore ile yazın.
  // Adımlar:
  //   1) sendMessage: messages koleksiyonuna yeni bir doküman ekleyin:
  //        await firestore.collection('messages').add({
  //          'text': text,
  //          'senderId': sender.id,
  //          'senderName': sender.name,
  //          'createdAt': FieldValue.serverTimestamp(),
  //        });
  //      Zamanı telefon değil sunucu yazar; böylece herkesin sırası aynı olur.
  //   2) watchMessages: koleksiyonu en yenisi başta olacak şekilde sıralayın, 50 ile sınırlayın
  //      ve snapshots() ile canlı dinleyin. Her snapshot'ı Message listesine çevirin:
  //        return firestore
  //            .collection('messages')
  //            .orderBy('createdAt', descending: true)
  //            .limit(50)
  //            .snapshots()
  //            .map((snap) => snap.docs.map((d) => Message.fromMap(d.id, d.data())).toList());
  //   3) Eski satırları (Stream.value(const []) ve throw UnimplementedError) silin.
  // Bitti mi?: test/firestore_chat_repository_test.dart → S3 testleri skip'siz geçer.
  //   Uygulamadan mesaj gönderin: Firebase Console → Firestore → messages'ta görünür.

  @override
  Stream<List<Message>> watchMessages() => Stream.value(const []);

  @override
  Future<void> sendMessage({required String text, required AppUser sender}) =>
      throw UnimplementedError('S3 görevi bekliyor');
}
