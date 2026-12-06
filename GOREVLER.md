# Görevler — Kulüp Sohbet Odası

Uygulama açılıyor ama parçalar bilerek boş bırakıldı. Her boş parça bir görev.
Herkes bir görev alır; aynı görevi iki kişi almasın. **S0 ortak görevdir.** S8, 14. haftanın görevidir.

## 3 adımda başla

1. Projeyi demo modda çalıştırın ([README → Nasıl çalıştırılır?](README.md#nasıl-çalıştırılır)) ve `flutter test` ile testlerin geçtiğini görün.
2. Aşağıdaki tablodan bir görev seçin. Issues sekmesinde o görevin issue'su varsa kendinize atayın; yoksa başlığı görev kodu ve adı olan bir issue açın (ör. `S5: Mesaj balonu`).
3. Kodda görevin etiketini arayın (Android Studio: `Ctrl+Shift+F` → `TODO(S5)`). Yorumdaki adımları izleyin.

Görevin testleri hazırdır ama testteki `skip:` satırıyla kapalıdır. Görevi bitirince o satırı silin; testler geçiyorsa görev tamamdır. S7 ve S8'in testi yoktur; ekran görüntüsüyle gösterilir.

S0'ı beklemeden başlayabilirsiniz: testler Firebase'e bağlanmaz, demo mod da Firebase istemez.

## Görev tablosu

| Kod | Zorluk | Görev | Dosya |
|---|---|---|---|
| S0 | Ortak | Firebase projesini bağlamak | Firebase Console, `flutterfire configure` |
| S1 | Orta | Firebase ile kayıt, giriş ve çıkış | `lib/auth/firebase_auth_repository.dart` |
| S2 | Orta | Giriş ve kayıt ekranı (`Form`, `BlocListener`) | `lib/auth/login_page.dart` |
| S3 | Orta | Firestore'a yazmak ve canlı dinlemek | `lib/chat/firestore_chat_repository.dart` |
| S4 | Orta | ChatBloc (`emit.forEach`) | `lib/chat/chat_bloc.dart` |
| S5 | Kolay | Mesaj balonu | `lib/chat/widgets/message_bubble.dart` |
| S6 | Kolay | Mesaj listesi | `lib/chat/widgets/message_list.dart` |
| S7 | Orta | Güvenlik kuralları | `firestore.rules` |
| S8 | Kolay · 14. hafta | Crashlytics | `lib/main.dart`, `lib/chat/chat_page.dart` |
| S9 | ⭐ Ekstra | Kendi mesajını silmek | birkaç dosya |

## S0 · Firebase'i bağlamak (ortak)

**Grup sorumlusu** (bir kez):

1. [Firebase Console](https://console.firebase.google.com)'da **Proje ekle** → ad: `hsd-sohbet-<grup>`. Google Analytics'i kapatabilirsiniz.
2. **Authentication** → Başlayın → Oturum açma yöntemi → **E-posta/Şifre** → Etkinleştir → Kaydet.
3. **Firestore Database** → Veritabanı oluştur → konum: `eur3 (europe-west)` → **üretim modunda başlat**.
4. Firestore → **Kurallar** sekmesine bu repodaki `firestore.rules` dosyasının içeriğini yapıştırıp **Yayınla**'ya basın. Böylece yalnızca giriş yapanlar okuyup yazabilir. S7 bu kuralları sıkılaştıracak.
5. Proje ayarları (⚙️) → **Kullanıcılar ve izinler** → grup üyelerini **Düzenleyici** olarak ekleyin.

**Herkes** (kendi bilgisayarında bir kez):

1. Firebase CLI'ı kurun ve giriş yapın: `npm install -g firebase-tools`, ardından `firebase login`.
2. FlutterFire CLI'ı kurun: `dart pub global activate flutterfire_cli`. Windows'ta `%LOCALAPPDATA%\Pub\Cache\bin` klasörünü PATH'e ekleyin.
3. Proje klasöründe: `flutterfire configure --project=<proje-id> --platforms=android,web`
   Bu komut `lib/firebase_options.dart`'ı (demo dosyasının yerine) ve `android/app/google-services.json`'ı yazar, gerekirse `android/` altındaki Gradle dosyalarını düzenler.
4. `flutter run` → DEMO şeridi kayboldu mu? Artık Firebase'desiniz.

**S0 PR'ı:** İlk `flutterfire configure` çalıştıran kişi, değişen `android/` dosyalarını ve `firebase.json`'u commit'leyip PR açar. `lib/firebase_options.dart` ve `google-services.json` `.gitignore`'dadır; commit'e girmez, girmemeli.

**CI:** CI, Firebase ayarı yoksa demo ayarlarıyla çalışır; bir şey yapmanız gerekmez. İsterseniz repo yöneticisi `lib/firebase_options.dart`'ın içeriğini Settings → Secrets and variables → Actions'ta `FIREBASE_OPTIONS_DART` adıyla ekler.

S1 bitene kadar Firebase modunda giriş yapılamaz. O arada kendi parçanızı denemek için `flutter run --dart-define=DEMO=true` kullanın ya da kullanıcıları Firebase Console → Authentication → **Kullanıcı ekle** ile açın.

## Görev kartları

### S1 · Firebase ile kayıt, giriş ve çıkış
- **Ne?** `FirebaseAuthRepository`'nin dört metodunu Firebase Auth ile yazmak; Firebase'in hata kodlarını Türkçe mesaja çevirmek.
- **Nerede?** `lib/auth/firebase_auth_repository.dart` → `TODO(S1)`
- **Bitti mi?** `test/firebase_auth_repository_test.dart` → S1 testleri skip'siz geçer. Uygulamadan kayıt olunca Firebase Console → Authentication'da kullanıcınız görünür.
- **İpucu:** `userChanges()` bir Stream'dir; `map` ile her `User?`'ı `AppUser?`'a çevirin. Hata mesajları için `messageOf` hazır.

### S2 · Giriş ve kayıt ekranı
- **Ne?** Formu doğrulamak, kayıt moduna geçebilmek, giriş sürerken butonu kapatmak, hatayı SnackBar ile göstermek.
- **Nerede?** `lib/auth/login_page.dart` → `TODO(S2)`
- **Bitti mi?** `test/login_page_test.dart` → S2 testleri skip'siz geçer.
- **İpucu:** SnackBar gibi bir kez olacak işler `BlocListener`'da yapılır, `build`'in içinde değil. Etiketleri (`'E-posta'`, `'Şifre'`, `'Giriş yap'`) değiştirmeyin; testler bunlarla arar.

### S3 · Firestore'a yazmak ve canlı dinlemek
- **Ne?** Mesajı `messages` koleksiyonuna eklemek; koleksiyonu en yenisi başta, en fazla 50 mesaj olacak şekilde canlı dinlemek.
- **Nerede?** `lib/chat/firestore_chat_repository.dart` → `TODO(S3)`
- **Bitti mi?** `test/firestore_chat_repository_test.dart` → S3 testleri skip'siz geçer. Uygulamadan gönderilen mesaj Firebase Console → Firestore → `messages`'ta görünür.
- **İpucu:** `snapshots()` veritabanı her değiştiğinde yeni bir snapshot verir. Zamanı telefon değil sunucu yazsın: `FieldValue.serverTimestamp()`.

### S4 · ChatBloc
- **Ne?** Mesajları canlı dinleyip `ChatLoaded` state'ine çevirmek; gönderilen mesajı repository'ye iletmek; gönderilemezse listeyi koruyup hata bildirmek.
- **Nerede?** `lib/chat/chat_bloc.dart` → `TODO(S4)`
- **Bitti mi?** `test/chat_bloc_test.dart` → S4 testleri skip'siz geçer. Demo modda gönderdiğiniz mesaj listeye düşer ve 1,5 saniye sonra Mert cevap verir.
- **İpucu:** `lib/auth/auth_bloc.dart`'taki `_onSubscribed` aynı kalıbın hazır bir örneği.

### S5 · Mesaj balonu
- **Ne?** Mesajı sohbet balonu gibi göstermek: benimkiler sağda ve renkli, başkalarınınki solda ve gönderenin adıyla, sağ altta saat.
- **Nerede?** `lib/chat/widgets/message_bubble.dart` → `TODO(S5)`
- **Bitti mi?** `test/message_bubble_test.dart` → S5 testleri skip'siz geçer.
- **İpucu:** Renkleri temadan alın: `Theme.of(context).colorScheme`. Böylece karanlık temada da doğru görünür.

### S6 · Mesaj listesi
- **Ne?** Mesajları balonlarla listelemek; en yeni mesaj en altta, liste boşsa davet yazısı.
- **Nerede?** `lib/chat/widgets/message_list.dart` → `TODO(S6)`
- **Bitti mi?** `test/message_list_test.dart` → S6 testleri skip'siz geçer.
- **İpucu:** `ListView.builder(reverse: true)` listeyi alttan başlatır; ilk eleman en altta görünür.

### S7 · Güvenlik kuralları
- **Ne?** Okumayı giriş yapanlara açmak; yalnızca kendi adına, boş olmayan ve en fazla 500 karakterlik mesaj eklemeye izin vermek; güncellemeyi ve silmeyi kapatmak.
- **Nerede?** `firestore.rules` → `TODO(S7)`. Bitince içeriği Firebase Console → Firestore → Kurallar'a yapıştırıp yayınlayın.
- **Bitti mi?** Kurallar sekmesindeki **Kurallar Oyun Alanı** ile üç deneme yapın ve ekran görüntülerini PR'a ekleyin:
  1. Giriş yapmadan okuma → reddedilir.
  2. Başka birinin uid'iyle mesaj ekleme → reddedilir.
  3. Kendi uid'inizle `"Merhaba"` ekleme → izinli.
- **İpucu:** `request.auth.uid` isteği yapan kişidir, `request.resource.data` yazılmak istenen veridir.

### S8 · Crashlytics (14. hafta)
- **Ne?** Yakalanmayan hataları Firebase Crashlytics'e göndermek ve bir "Test çökmesi" düğmesi eklemek.
- **Nerede?** `lib/main.dart` → `TODO(S8)`, `lib/chat/chat_page.dart` → `TODO(S8)`
- **Bitti mi?** Test çökmesinden sonra uygulamayı yeniden açın; birkaç dakika içinde Firebase Console → Crashlytics'te görünür. Ekran görüntüsünü PR'a ekleyin.
- **İpucu:** Paketi ekledikten sonra `flutterfire configure`'u bir kez daha çalıştırın. Crashlytics web'de çalışmaz; Android emülatöründe deneyin.

### S9 ⭐ · Kendi mesajını silmek
- **Ne?** Kendi mesajınıza uzun basınca onay penceresi açılsın, onaylanınca mesaj herkesten silinsin.
- **Nerede?** Birkaç katman birden:
  - `ChatRepository`'ye `deleteMessage(String id)` ekleyin ve iki sınıfa da yazın. Firestore'da: `firestore.collection('messages').doc(id).delete()`.
  - `ChatBloc`'a bir `ChatMessageDeleted` olayı ekleyin.
  - `MessageBubble`'da yalnızca `isMine` iken `onLongPress` ile onay penceresi açın.
  - Kurallara şunu ekleyin: `allow delete: if resource.data.senderId == request.auth.uid;`
- **Bitti mi?** Testi siz yazın: `FakeChatRepository` ile "silinen mesaj listeden kalkar" diyen bir `blocTest`. `flutter test` yeşil olmalı.

## Birlikte: son adım

Bütün görevler merge edildikten sonra en az iki cihazda (iki emülatör ya da bir emülatör ile Chrome) farklı hesaplarla giriş yapın. Bir cihazdan gönderilen mesaj ötekinde anında görünmeli. Kısa bir ekran videosunu son PR'ın açıklamasına ekleyin.

## PR açarken

```powershell
git switch main
git pull
git switch -c feature/5-s5-mesaj-balonu      # feature/<issue-no>-<kisa-ad>
```

Kodu yazıp testteki `skip:` satırını sildikten sonra:

```powershell
flutter test
flutter analyze
git status                                    # firebase_options.dart listede OLMAMALI
git add lib test
git commit -m "feat(S5): mesaj balonu"
git push -u origin feature/5-s5-mesaj-balonu
```

- PR başlığı görev kodu ve adı olsun: `S5: Mesaj balonu`.
- Açıklamaya `Closes #<issue-no>` yazın; merge edilince issue kendiliğinden kapanır. Ekranla ilgili görevlerde ekran görüntüsü ekleyin.
- Bir grup arkadaşınız onaylayınca **Squash and merge** ile birleştirin.
- Conflict çıkarsa: `git switch main`, `git pull`, `git switch -`, `git merge main`. Çözün, `flutter test` çalıştırın, sonra commit ve push.
