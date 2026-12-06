// S4 testleri: ChatBloc. Görevi bitirince group'taki skip: satırını silin.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sohbet_odasi/auth/app_user.dart';
import 'package:sohbet_odasi/chat/chat_bloc.dart';
import 'package:sohbet_odasi/chat/chat_repository.dart';
import 'package:sohbet_odasi/chat/fake_chat_repository.dart';
import 'package:sohbet_odasi/chat/message.dart';

import 'helpers.dart';

/// Bağlantısı kopuk bir repository: dinlemek de göndermek de hata verir.
class _BrokenChatRepository implements ChatRepository {
  @override
  Stream<List<Message>> watchMessages() =>
      Stream.error(Exception('bağlantı yok'));

  @override
  Future<void> sendMessage({required String text, required AppUser sender}) =>
      Future.error(Exception('bağlantı yok'));
}

/// Dinlemek çalışır ama mesaj gönderilemez.
class _ReadOnlyChatRepository extends FakeChatRepository {
  _ReadOnlyChatRepository() : super(messages: [hello]);

  @override
  Future<void> sendMessage({required String text, required AppUser sender}) =>
      Future.error(Exception('izin yok'));
}

void main() {
  group(
    'S4 · ChatBloc',
    skip: 'S4 görevi',
    () {
      blocTest<ChatBloc, ChatState>(
        'abone olunca mesajlar gelir',
        build: () => ChatBloc(
          repository: FakeChatRepository(messages: [hello]),
          user: ayse,
        ),
        act: (bloc) => bloc.add(const ChatSubscribed()),
        expect: () => [
          ChatLoaded([hello]),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'gönderilen mesaj listenin başına gelir',
        build: () => ChatBloc(
          repository: FakeChatRepository(messages: [hello]),
          user: ayse,
        ),
        act: (bloc) async {
          bloc.add(const ChatSubscribed());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ChatMessageSent('  Merhaba  '));
        },
        expect: () => [
          ChatLoaded([hello]),
          isA<ChatLoaded>()
              .having(
                (state) => state.messages.map((m) => m.text).toList(),
                'metinler',
                ['Merhaba', 'Selam!'],
              )
              .having(
                (state) => state.messages.first.senderName,
                'gönderen',
                'Ayşe',
              ),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'boş mesaj gönderilmez',
        build: () => ChatBloc(
          repository: FakeChatRepository(messages: [hello]),
          user: ayse,
        ),
        act: (bloc) async {
          bloc.add(const ChatSubscribed());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ChatMessageSent('   '));
        },
        expect: () => [
          ChatLoaded([hello]),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'mesajlar yüklenemezse ChatFailure',
        build: () => ChatBloc(repository: _BrokenChatRepository(), user: ayse),
        act: (bloc) => bloc.add(const ChatSubscribed()),
        expect: () => [const ChatFailure('Mesajlar yüklenemedi')],
      );

      blocTest<ChatBloc, ChatState>(
        'gönderilemeyen mesajda liste korunur, hata bildirilir',
        build: () =>
            ChatBloc(repository: _ReadOnlyChatRepository(), user: ayse),
        act: (bloc) async {
          bloc.add(const ChatSubscribed());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ChatMessageSent('Merhaba'));
        },
        expect: () => [
          ChatLoaded([hello]),
          ChatLoaded([hello], error: 'Mesaj gönderilemedi'),
        ],
      );
    },
  );
}
