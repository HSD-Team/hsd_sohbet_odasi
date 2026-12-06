import '../auth/app_user.dart';
import 'message.dart';

/// Sohbet verisi. ChatBloc yalnızca bu arayüzü tanır; arkasında Firestore mu yoksa
/// sahte sınıf mı olduğunu bilmez.
abstract class ChatRepository {
  /// Son 50 mesaj, en yenisi başta. Veritabanı her değiştiğinde yeni bir liste gelir.
  Stream<List<Message>> watchMessages();

  /// [sender] adına yeni bir mesaj gönderir.
  Future<void> sendMessage({required String text, required AppUser sender});
}
