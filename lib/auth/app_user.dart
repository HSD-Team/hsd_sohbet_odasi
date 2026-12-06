import 'package:equatable/equatable.dart';

/// Giriş yapmış kullanıcı. Uygulama Firebase'in User sınıfını değil, bunu tanır.
class AppUser extends Equatable {
  const AppUser({required this.id, required this.name});

  /// Firebase'de kullanıcının uid'i; demo modda e-postası.
  final String id;

  /// Sohbette görünen ad.
  final String name;

  @override
  List<Object?> get props => [id, name];
}
