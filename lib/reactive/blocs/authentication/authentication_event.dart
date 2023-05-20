part of 'authentication_bloc.dart';

abstract class AuthenticationEvent {}

class SignUpEvent extends AuthenticationEvent {
  SignUpEvent({required this.email, required this.password});

  final String email;
  final String password;

  List<Object> get props => [email];
}

class LogInEvent extends AuthenticationEvent {
  LogInEvent({required this.email, required this.password});

  final String email;
  final String password;

  List<Object> get props => [email];
}

class GetUserEvent extends AuthenticationEvent {
  GetUserEvent({required this.email});

  final String email;

  List<Object> get props => [email];
}

class AuthenticateUserEvent extends AuthenticationEvent {
  AuthenticateUserEvent({required this.email, required this.A});

  final String email;
  final String A;

  List<Object> get props => [email, A];
}

class VerifySessionEvent extends AuthenticationEvent {
  VerifySessionEvent({required this.email, required this.A, required this.M});

  final String email;
  final String A;
  final String M;

  List<Object> get props => [email, A, M];
}
