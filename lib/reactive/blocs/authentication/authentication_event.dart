part of 'authentication_bloc.dart';

abstract class AuthenticationEvent {}

class SignUpEvent extends AuthenticationEvent {
  SignUpEvent({required this.data});

  final Map<String, dynamic> data;

  List<Object> get props => [data];
}

class LogInEvent extends AuthenticationEvent {
  LogInEvent({required this.email, required this.password});

  final String email;
  final String password;

  List<Object> get props => [email];
}

class LogOutEvent extends AuthenticationEvent {}

class RefreshTokenEvent extends AuthenticationEvent {
  RefreshTokenEvent({required this.refresh});

  final String refresh;

  List<Object> get props => [refresh];
}

class VerifyEmailEvent extends AuthenticationEvent {
  VerifyEmailEvent({required this.uid, required this.token});

  final String uid;
  final String token;

  List<Object> get props => [uid, token];
}