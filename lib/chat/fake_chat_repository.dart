import 'dart:async';

import '../auth/app_user.dart';
import 'chat_repository.dart';
import 'message.dart';

/// Firebase'siz sohbet: mesajlar yalnızca telefonda tutulur. Demo modda ve testlerde
/// kullanılır. Hazır.
class FakeChatRepository implements ChatRepository {
  /// [messages] en yenisi başta olacak şekilde verilir.
  FakeChatRepository({
    List<Message> messages = const [],
    this.botReplies = false,
  }) : _messages = [...messages];

  /// Demo mod: birkaç hazır mesaj ve yazdığınız her mesaja cevap veren Mert.
  factory FakeChatRepository.demo() {
    final now = DateTime.now();
    return FakeChatRepository(
      botReplies: true,
      messages: [
        Message(
          id: 'demo-2',
          text: 'Harika! İlk toplantı perşembe 18.00 💬',
          senderId: 'demo-ayse',
          senderName: 'Ayşe',
          createdAt: now.subtract(const Duration(minutes: 3)),
        ),
        Message(
          id: 'demo-1',
          text: 'Selam! Sohbet odası açıldı 🎉',
          senderId: _bot.id,
          senderName: _bot.name,
          createdAt: now.subtract(const Duration(minutes: 5)),
        ),
      ],
    );
  }

  static const _bot = AppUser(id: 'demo-mert', name: 'Mert');
  static const _replies = [
    'Katılıyorum! 👍',
    'Güzel fikir, toplantıda konuşalım.',
    'Bunu Ayşe\'ye de soralım.',
    'Tamamdır 🙌',
  ];

  final List<Message> _messages;

  /// true ise Mert her mesaja 1,5 saniye sonra cevap verir.
  final bool botReplies;
  final _changes = StreamController<List<Message>>.broadcast();
  int _nextId = 0;
  int _nextReply = 0;

  @override
  Stream<List<Message>> watchMessages() async* {
    yield List.unmodifiable(_messages);
    yield* _changes.stream;
  }

  @override
  Future<void> sendMessage({
    required String text,
    required AppUser sender,
  }) async {
    _add(text, sender);
    if (botReplies && sender.id != _bot.id) {
      final reply = _replies[_nextReply++ % _replies.length];
      Timer(const Duration(milliseconds: 1500), () => _add(reply, _bot));
    }
  }

  void _add(String text, AppUser sender) {
    final message = Message(
      id: 'fake-${_nextId++}',
      text: text,
      senderId: sender.id,
      senderName: sender.name,
      createdAt: DateTime.now(),
    );
    _messages.insert(0, message);
    if (_messages.length > 50) _messages.removeLast();
    _changes.add(List.unmodifiable(_messages));
  }
}
