import 'package:material_ui/material_ui.dart';

import '../message.dart';

/// Mesaj listesi. [messages] en yenisi başta gelir.
class MessageList extends StatelessWidget {
  const MessageList({
    super.key,
    required this.messages,
    required this.currentUserId,
  });

  final List<Message> messages;

  /// Giriş yapan kullanıcının id'si: hangi mesajların "benim" olduğunu bulmak için.
  final String currentUserId;

  // TODO(S6) · Kolay: Mesaj listesi
  // Ne yapacaksınız: Mesajları balonlarla gösterin; en yeni mesaj en altta dursun.
  // Adımlar:
  //   0) Dosyanın başına balonu ekleyin: import 'message_bubble.dart';
  //   1) Liste boşsa ortada şu yazı görünsün: 'Henüz mesaj yok. İlk mesajı sen yaz!'
  //   2) Değilse ListView.builder kullanın:
  //        reverse: true  → liste alttan başlar; messages[0] (en yeni) en altta görünür.
  //        itemCount: messages.length
  //        itemBuilder: her mesaj için MessageBubble(message: m, isMine: ...)
  //      Mesaj benim mi? m.senderId == currentUserId
  //   3) Alttaki eski return satırını silin.
  // Bitti mi?: test/message_list_test.dart → S6 testleri skip'siz geçer.
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [for (final m in messages) Text('${m.senderName}: ${m.text}')],
    );
  }
}
