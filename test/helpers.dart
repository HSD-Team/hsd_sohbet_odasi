// Testlerde kullanılan ortak örnekler. Test dosyası değildir (adı _test ile bitmiyor).

import 'package:material_ui/material_ui.dart';
import 'package:sohbet_odasi/auth/app_user.dart';
import 'package:sohbet_odasi/chat/message.dart';

const ayse = AppUser(id: 'u-ayse', name: 'Ayşe');
const mert = AppUser(id: 'u-mert', name: 'Mert');

final hello = Message(
  id: 'm1',
  text: 'Selam!',
  senderId: mert.id,
  senderName: mert.name,
  createdAt: DateTime(2026, 12, 1, 14, 5),
);

/// Bir widget'ı test için MaterialApp ve Scaffold içine koyar.
Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));
