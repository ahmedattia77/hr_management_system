part of 'auth_cubit.dart';

@immutable
sealed class AuthState {}

final class AuthInitial extends AuthState {
  AuthInitial();
}

final class AuthLoading extends AuthState {
  AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  final UserEntity user;
  AuthAuthenticated(this.user);
}

final class AuthUnauthenticated extends AuthState {
  AuthUnauthenticated();
}

final class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}
