import 'package:material_ui/material_ui.dart';

import '../message.dart';

/// Tek bir mesajın balonu.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, required this.isMine});

  final Message message;

  /// Mesajı giriş yapan kullanıcı mı gönderdi?
  final bool isMine;

  // TODO(S5) · Kolay: Mesaj balonu
  // Ne yapacaksınız: Mesajı bir sohbet balonu gibi gösterin. Benim mesajlarım sağda, diğerleri
  //   solda dursun; başkasının mesajında gönderenin adı görünsün.
  // Adımlar:
  //   1) En dışa Align koyun: isMine ise Alignment.centerRight, değilse Alignment.centerLeft.
  //   2) İçine renkli ve köşeleri yuvarlak bir Container koyun (padding ve margin de verin):
  //        decoration: BoxDecoration(
  //          color: isMine ? colors.primaryContainer : colors.surfaceContainerHighest,
  //          borderRadius: BorderRadius.circular(16),
  //        ),
  //      Renkler temadan gelir: final colors = Theme.of(context).colorScheme;
  //      Balon ekranın en fazla %75'i kadar genişlesin:
  //        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75)
  //   3) Container'ın içinde bir Column:
  //        - isMine değilse gönderenin adı (message.senderName), kalın yazıyla
  //        - mesajın metni (message.text) ayrı bir Text olarak
  //        - sağ altta saat "14:05" biçiminde: formatTime(message.createdAt)
  //   4) Alttaki eski return satırını silin.
  // Bitti mi?: test/message_bubble_test.dart → S5 testleri skip'siz geçer.
  @override
  Widget build(BuildContext context) {
    return Text('${message.senderName}: ${message.text}');
  }
}

/// Saati "14:05" biçiminde yazar. Hazır.
String formatTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
