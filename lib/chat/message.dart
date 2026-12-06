import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Sohbetteki bir mesaj. Hazır.
class Message extends Equatable {
  const Message({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.createdAt,
  });

  /// Firestore dokümanından Message oluşturur: Message.fromMap(doc.id, doc.data())
  factory Message.fromMap(String id, Map<String, dynamic> map) => Message(
    id: id,
    text: map['text'] as String? ?? '',
    senderId: map['senderId'] as String? ?? '',
    senderName: map['senderName'] as String? ?? '?',
    // Mesaj yeni gönderildiyse sunucu saati henüz yazılmamış olabilir (null).
    // O kısa arada telefonun saatini kullanırız.
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, text, senderId, senderName, createdAt];
}
