import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth/app_user.dart';
import 'chat_repository.dart';
import 'message.dart';

// ---------------------------------------------------------------- Olaylar

sealed class ChatEvent {
  const ChatEvent();
}

/// Sohbet ekranı açılınca bir kez gönderilir: mesajları dinlemeye başla.
final class ChatSubscribed extends ChatEvent {
  const ChatSubscribed();
}

/// Kullanıcı bir mesaj gönderdi.
final class ChatMessageSent extends ChatEvent {
  const ChatMessageSent(this.text);

  final String text;
}

// ---------------------------------------------------------------- Durumlar

sealed class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

final class ChatLoading extends ChatState {
  const ChatLoading();
}

/// Mesajlar geldi. Son mesaj gönderilemediyse [error] dolu (ekranda SnackBar olur).
final class ChatLoaded extends ChatState {
  const ChatLoaded(this.messages, {this.error});

  /// En yenisi başta.
  final List<Message> messages;
  final String? error;

  @override
  List<Object?> get props => [messages, error];
}

/// Mesajlar yüklenemedi.
final class ChatFailure extends ChatState {
  const ChatFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

// ---------------------------------------------------------------- Bloc

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({required this.repository, required this.user})
    : super(const ChatLoading()) {
    on<ChatSubscribed>(_onSubscribed);
    on<ChatMessageSent>(_onMessageSent);
  }

  final ChatRepository repository;

  /// Mesajları gönderen kişi: giriş yapmış kullanıcı.
  final AppUser user;

  // TODO(S4) · Orta: ChatBloc
  // Ne yapacaksınız: Mesajları canlı dinleyin ve gönderilen mesajı repository'ye iletin.
  //   auth/auth_bloc.dart'taki AuthBloc'u örnek alın; aynı kalıp.
  // Adımlar:
  //   1) _onSubscribed: repository.watchMessages() stream'ini emit.forEach ile dinleyin:
  //        await emit.forEach(
  //          repository.watchMessages(),
  //          onData: (messages) => ChatLoaded(messages),
  //          onError: (_, _) => const ChatFailure('Mesajlar yüklenemedi'),
  //        );
  //   2) _onMessageSent: metni trim() ile kırpın; boşsa hiçbir şey yapmayın (return).
  //      Değilse: await repository.sendMessage(text: text, sender: user);
  //   3) Gönderme hata verirse (try / catch) listeyi koruyup hatayı bildirin:
  //        final current = state;
  //        if (current is ChatLoaded) {
  //          emit(ChatLoaded(current.messages, error: 'Mesaj gönderilemedi'));
  //        }
  //   4) Eski satırı (emit(const ChatFailure(...S4 görevi bekliyor...))) silin.
  // Bitti mi?: test/chat_bloc_test.dart → S4 testleri skip'siz geçer; demo modda
  //   gönderdiğiniz mesaj listede görünür ve Mert cevap verir.

  Future<void> _onSubscribed(
    ChatSubscribed event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatFailure('Mesajlar henüz bağlanmadı — (S4 görevi bekliyor)'));
  }

  Future<void> _onMessageSent(
    ChatMessageSent event,
    Emitter<ChatState> emit,
  ) async {}
}
