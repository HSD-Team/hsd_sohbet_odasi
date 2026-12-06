import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_user.dart';
import 'auth_repository.dart';

// Oturumu yöneten Bloc. Hazır: ChatBloc'u (S4) yazarken bunu örnek alın.
// Altın kural: Bloc'a giren her şey Event, Bloc'tan çıkan her şey State.

// ---------------------------------------------------------------- Olaylar

sealed class AuthEvent {
  const AuthEvent();
}

/// Uygulama açılınca bir kez gönderilir: oturumu dinlemeye başla.
final class AuthSubscribed extends AuthEvent {
  const AuthSubscribed();
}

final class AuthSignInRequested extends AuthEvent {
  const AuthSignInRequested({required this.email, required this.password});

  final String email;
  final String password;
}

final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

// ---------------------------------------------------------------- Durumlar

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Açılışta: oturum henüz bilinmiyor.
final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

/// Kimse giriş yapmamış. Giriş sürerken [isSubmitting] true; hata olursa [error] dolu.
final class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.isSubmitting = false, this.error});

  final bool isSubmitting;
  final String? error;

  @override
  List<Object?> get props => [isSubmitting, error];
}

final class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.user);

  final AppUser user;

  @override
  List<Object?> get props => [user];
}

// ---------------------------------------------------------------- Bloc

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthUnknown()) {
    on<AuthSubscribed>(_onSubscribed);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthSignOutRequested>((event, emit) => _repository.signOut());
  }

  final AuthRepository _repository;

  /// Oturum stream'ini dinler: her yeni değerde yeni bir state yayınlar.
  Future<void> _onSubscribed(AuthSubscribed event, Emitter<AuthState> emit) {
    return emit.forEach(
      _repository.watchUser(),
      onData: (user) =>
          user == null ? const AuthSignedOut() : AuthSignedIn(user),
    );
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) {
    return _submit(
      emit,
      () => _repository.signIn(email: event.email, password: event.password),
    );
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) {
    return _submit(
      emit,
      () => _repository.register(
        name: event.name,
        email: event.email,
        password: event.password,
      ),
    );
  }

  /// Giriş ve kayıt için ortak akış: "gönderiliyor" → başarı ya da hata.
  ///
  /// Başarılı olunca yeni state'i (AuthSignedIn) oturum stream'i getirir.
  Future<void> _submit(
    Emitter<AuthState> emit,
    Future<void> Function() action,
  ) async {
    emit(const AuthSignedOut(isSubmitting: true));
    try {
      await action();
    } on AuthFailure catch (failure) {
      emit(AuthSignedOut(error: failure.message));
    } catch (_) {
      emit(const AuthSignedOut(error: 'Bir şeyler ters gitti, tekrar deneyin'));
    }
  }
}
