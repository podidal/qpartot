import 'package:equatable/equatable.dart';

// Authentication Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthInitialize extends AuthEvent {
  const AuthInitialize();
}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

class GoogleLoginRequested extends AuthEvent {
  const GoogleLoginRequested();
}

class GuestModeRequested extends AuthEvent {
  const GuestModeRequested();
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

class UserProfileUpdateRequested extends AuthEvent {
  final String displayName;
  final String? photoUrl;

  const UserProfileUpdateRequested({
    required this.displayName,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [displayName, photoUrl];
}