import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'auth/fake_auth_repository.dart';
import 'auth/firebase_auth_repository.dart';
import 'chat/fake_chat_repository.dart';
import 'chat/firestore_chat_repository.dart';
import 'firebase_options.dart';

/// `flutter run --dart-define=DEMO=true` ile Firebase kurulu olsa bile demo modda açılır.
const forceDemo = bool.fromEnvironment('DEMO');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final options = DefaultFirebaseOptions.currentPlatform;

  // Demo mod: Firebase yok; giriş ve mesajlar telefonda, sahte. S0'da `flutterfire configure`
  // lib/firebase_options.dart'ı gerçek ayarlarla yazınca uygulama Firebase'e bağlanır.
  if (forceDemo || options.projectId.startsWith('demo-')) {
    runApp(
      SohbetApp(
        authRepository: FakeAuthRepository(),
        chatRepository: FakeChatRepository.demo(),
        isDemo: true,
      ),
    );
    return;
  }

  await Firebase.initializeApp(options: options);

  // TODO(S8) · Kolay · 14. hafta: Crashlytics
  // Ne yapacaksınız: Uygulama çökünce hata raporu Firebase'e gitsin.
  // Adımlar:
  //   1) Paketi ekleyin: flutter pub add firebase_crashlytics
  //      Sonra `flutterfire configure`'u bir kez daha çalıştırın; Android ayarını ekler.
  //   2) Burada yakalanmayan bütün hataları Crashlytics'e yönlendirin:
  //        FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  //        PlatformDispatcher.instance.onError = (error, stack) {
  //          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  //          return true;
  //        };
  //      (PlatformDispatcher için: import 'dart:ui';)
  //   3) chat/chat_page.dart'taki AppBar'a bir "Test çökmesi" düğmesi ya da menüsü ekleyin:
  //        FirebaseCrashlytics.instance.crash();
  //      Demo modda Firebase yoktur; düğmeyi yalnızca Firebase.apps.isNotEmpty iken gösterin.
  // Bitti mi?: Test çökmesinden sonra uygulamayı yeniden açın; birkaç dakika içinde Firebase
  //   Console → Crashlytics'te görünür. Ekran görüntüsünü PR'a ekleyin.

  runApp(
    SohbetApp(
      authRepository: FirebaseAuthRepository(),
      chatRepository: FirestoreChatRepository(),
    ),
  );
}
