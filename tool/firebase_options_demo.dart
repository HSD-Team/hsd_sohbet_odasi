// Demo ayarları: Firebase kurulmadan uygulamayı çalıştırmak içindir.
//
// Kullanmak için bu dosyayı lib/firebase_options.dart adıyla kopyalayın:
//   Windows:       copy tool\firebase_options_demo.dart lib\firebase_options.dart
//   macOS / Linux: cp tool/firebase_options_demo.dart lib/firebase_options.dart
//
// projectId "demo-" ile başladığı için uygulama Firebase'e bağlanmaz; sahte verilerle açılır.
// S0'da `flutterfire configure` aynı dosyanın yerine gerçek ayarları yazar.
// lib/firebase_options.dart .gitignore'dadır; repoya gönderilmez.

import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => const FirebaseOptions(
    apiKey: 'demo',
    appId: 'demo',
    messagingSenderId: 'demo',
    projectId: 'demo-sohbet-odasi',
  );
}
