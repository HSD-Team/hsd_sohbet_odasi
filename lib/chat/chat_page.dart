import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/app_user.dart';
import '../auth/auth_bloc.dart';
import 'chat_bloc.dart';
import 'chat_repository.dart';
import 'widgets/message_input.dart';
import 'widgets/message_list.dart';

/// Sohbet ekranı. Hazır: parçaları (balon, liste, Bloc) görevlerde dolduruyorsunuz.
class ChatPage extends StatelessWidget {
  const ChatPage({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ChatBloc(repository: context.read<ChatRepository>(), user: user)
            ..add(const ChatSubscribed()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kulüp Sohbet Odası'),
          actions: [
            // TODO(S8) · 14. hafta: buraya "Test çökmesi" menüsü gelecek (main.dart → S8).
            IconButton(
              tooltip: 'Çıkış',
              icon: const Icon(Icons.logout),
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
          ],
        ),
        body: BlocListener<ChatBloc, ChatState>(
          // Mesaj gönderilemezse bir kez SnackBar göster.
          listenWhen: (previous, current) =>
              current is ChatLoaded && current.error != null,
          listener: (context, state) {
            final error = (state as ChatLoaded).error!;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error)));
          },
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) => switch (state) {
                    ChatLoading() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    ChatLoaded(:final messages) => MessageList(
                      messages: messages,
                      currentUserId: user.id,
                    ),
                    ChatFailure(:final message) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(message, textAlign: TextAlign.center),
                      ),
                    ),
                  },
                ),
              ),
              const MessageInput(),
            ],
          ),
        ),
      ),
    );
  }
}
