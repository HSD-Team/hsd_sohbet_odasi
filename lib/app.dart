import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'auth/auth_bloc.dart';
import 'auth/auth_repository.dart';
import 'auth/login_page.dart';
import 'chat/chat_page.dart';
import 'chat/chat_repository.dart';

/// Uygulamanın en üstü. Hazır.
///
/// Repository'ler ve bütün uygulamanın kullandığı AuthBloc en üstte durur. Ekran, oturum
/// durumuna göre seçilir: bilinmiyor → bekleme, çıkış yapılmış → giriş, girilmiş → sohbet.
class SohbetApp extends StatelessWidget {
  const SohbetApp({
    super.key,
    required this.authRepository,
    required this.chatRepository,
    this.isDemo = false,
  });

  final AuthRepository authRepository;
  final ChatRepository chatRepository;

  /// Firebase'siz demo modda sağ üstte "DEMO" şeridi görünür.
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<ChatRepository>.value(value: chatRepository),
      ],
      child: BlocProvider(
        create: (_) => AuthBloc(authRepository)..add(const AuthSubscribed()),
        child: MaterialApp(
          title: 'Kulüp Sohbet Odası',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          ),
          builder: (context, child) => isDemo
              ? Banner(
                  message: 'DEMO',
                  location: BannerLocation.topEnd,
                  child: child!,
                )
              : child!,
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) => switch (state) {
              AuthUnknown() => const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
              AuthSignedOut() => const LoginPage(),
              AuthSignedIn(:final user) => ChatPage(user: user),
            },
          ),
        ),
      ),
    );
  }
}
