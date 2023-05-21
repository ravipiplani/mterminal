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