# Kulüp Sohbet Odası

HSD Mobil · 13. hafta ekip projesi (14. haftada Crashlytics eklenir). Firebase ile gerçek zamanlı bir grup sohbeti: e-postayla kayıt ve giriş, Firestore'da canlı akan mesajlar.

Bu proje **bilerek eksik**: uygulama açılıyor, giriş yapılıyor, sohbet ekranı geliyor ama parçaların her biri görev olarak boş bırakıldı. Firebase kurulmadan da **demo modda** çalışır; o zaman giriş ve mesajlar telefonda tutulur, sahtedir.

- Görevler: [GOREVLER.md](GOREVLER.md)
- Bu hafta öğrendiklerimiz: Firebase Auth, Firestore (`add`, `snapshots`, `orderBy`, `limit`), Stream'i Bloc'a bağlamak (`emit.forEach`), güvenlik kuralları, `blocTest` ve widget testleri

## Gerekenler

- **Flutter 3.47 ya da üstü.** `flutter --version` ile bakın; eskiyse `flutter upgrade`. Proje Material bileşenlerini yeni `material_ui` paketinden alır.
- Android emülatörü ya da Chrome

## Nasıl çalıştırılır?

Android Studio'da projeyi açın, alttaki **Terminal**'de:

```powershell
flutter pub get
copy tool\firebase_options_demo.dart lib\firebase_options.dart
flutter run
```

- İkinci satır yalnızca ilk sefer içindir: Firebase ayar dosyası yoksa demo ayarlarını koyar. macOS / Linux'ta `cp tool/firebase_options_demo.dart lib/firebase_options.dart`.
- Chrome'da açmak için: `flutter run -d chrome`
- Sağ üstte **DEMO** şeridi görünür. Herhangi bir e-posta ve en az 6 karakterlik bir şifreyle giriş yapabilirsiniz.

S0'dan sonra herkes bir kez `flutterfire configure` çalıştırır ([GOREVLER → S0](GOREVLER.md#s0--firebasei-bağlamak-ortak)). Bu komut `lib/firebase_options.dart`'ın yerine gerçek ayarları yazar; uygulama artık Firebase'e bağlanır ve DEMO şeridi kaybolur. Firebase kuruluyken demo modu isterseniz: `flutter run --dart-define=DEMO=true`.

## Testler

```powershell
flutter test
flutter analyze
```

Görevlerin testleri hazırdır ama `skip:` ile kapalıdır. Görevi bitirince testteki `skip: '...'` satırını silersiniz; testler geçiyorsa görev tamamdır. Testler Firebase'e bağlanmaz: sahte repository'ler ve sahte Firebase paketleri (`firebase_auth_mocks`, `fake_cloud_firestore`) kullanır.

## Nasıl çalışıyor?

```text
SohbetApp (en üst)
├─ RepositoryProvider: AuthRepository, ChatRepository
└─ BlocProvider: AuthBloc
     AuthUnknown  → bekleme ekranı
     AuthSignedOut → LoginPage (S2)
     AuthSignedIn  → ChatPage
                       └─ ChatBloc (S4)
                            ├─ MessageList (S6) ─ MessageBubble (S5)
                            └─ MessageInput (hazır)

AuthRepository  ├─ FirebaseAuthRepository (S1)   → Firebase Auth
                └─ FakeAuthRepository             → demo mod ve testler
ChatRepository  ├─ FirestoreChatRepository (S3)  → Firestore: messages
                └─ FakeChatRepository             → demo mod ve testler
```

Bloc'lar yalnızca arayüzleri (`AuthRepository`, `ChatRepository`) tanır; arkada Firebase mi sahte sınıf mı olduğunu bilmez. Demo mod ile Firebase modu arasındaki fark `lib/main.dart`'taki tek bir `if`'tir.

Firestore'da bir mesaj dokümanı:

```text
messages/{otomatik id}
  text:       "Selam!"
  senderId:   "<kullanıcının uid'i>"
  senderName: "Ayşe"
  createdAt:  <sunucu zamanı>
```

## Şu anki durum ve hedef

**Şu an:** Giriş ekranı açılır. Demo modda giriş yapınca sohbet ekranında "Mesajlar henüz bağlanmadı — (S4 görevi bekliyor)" yazar. Firebase modunda giriş denemesi "Firebase girişi henüz yazılmadı — (S1 görevi bekliyor)" der.

**Hedef:** Kayıt ve giriş Firebase ile yapılır. Mesajlar balonlarla görünür; benimkiler sağda, en yenisi en altta. Bir telefonda yazılan mesaj ötekinde anında belirir. Güvenlik kuralları başkası adına yazmayı engeller, çökmeler Crashlytics'e düşer.

## Dosyalar

```
lib/main.dart                            demo mu Firebase mi seçer; Crashlytics → S8
lib/app.dart                             en üst: repository'ler, AuthBloc, ekran seçimi (hazır)
lib/auth/app_user.dart                   uygulamanın kullanıcı modeli (hazır)
lib/auth/auth_repository.dart            giriş arayüzü ve AuthFailure (hazır)
lib/auth/fake_auth_repository.dart       sahte giriş (hazır)
lib/auth/firebase_auth_repository.dart   Firebase Auth → S1
lib/auth/auth_bloc.dart                  oturum Bloc'u (hazır; ChatBloc için örnek)
lib/auth/login_page.dart                 giriş ve kayıt ekranı → S2
lib/chat/message.dart                    Message modeli (hazır)
lib/chat/chat_repository.dart            sohbet arayüzü (hazır)
lib/chat/fake_chat_repository.dart       sahte sohbet; demo modda Mert cevap verir (hazır)
lib/chat/firestore_chat_repository.dart  Firestore → S3
lib/chat/chat_bloc.dart                  sohbet Bloc'u → S4
lib/chat/chat_page.dart                  sohbet ekranı (hazır)
lib/chat/widgets/message_bubble.dart     mesaj balonu → S5
lib/chat/widgets/message_list.dart       mesaj listesi → S6
lib/chat/widgets/message_input.dart      yazma kutusu (hazır)
firestore.rules                          güvenlik kuralları → S7
tool/firebase_options_demo.dart          Firebase'siz çalışmak için demo ayarları
```

## Kurallar

- Bloc'lar Firebase'i tanımaz, yalnızca repository arayüzlerini kullanır. Bloc'un içinde `BuildContext` ya da widget olmaz.
- `lib/firebase_options.dart`, `google-services.json` ve `GoogleService-Info.plist` repoya gönderilmez; `.gitignore` bunları zaten dışarıda tutar.
- S0 dışında `android/`, `ios/` ve `web/` klasörlerine dokunmayın.
- Kod İngilizce, açıklamalar ve commit mesajları Türkçe.
