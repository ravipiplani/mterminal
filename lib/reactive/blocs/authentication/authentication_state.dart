part of 'authentication_bloc.dart';

abstract class AuthenticationState {
  const AuthenticationState();
}

class UninitializedState extends AuthenticationState {}

class SigningUpState extends AuthenticationState {}

class SignedUpState extends AuthenticationState {}

class SigningUpErrorState extends AuthenticationState {
  const SigningUpErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class LoggingInState extends AuthenticationState {}

class LoggedInState extends AuthenticationState {}

class LoggingInErrorState extends AuthenticationState {
  const LoggingInErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class RetrievingUserState extends AuthenticationState {}

class UserRetrievedState extends AuthenticationState {
  UserRetrievedState({required this.salt, required this.verifier});

  final String salt;
  final String verifier;

  List<Object> get props => [salt, verifier];
}

class RetrievingUserErrorState extends AuthenticationState {
  const RetrievingUserErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}
