import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../config/keys.dart';
import '../../../services/authentication_service.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc() : super(UninitializedState()) {
    on<SignUpEvent>(_onSignUpEvent);
    on<LogInEvent>(_onLogInEvent);
    on<GetUserEvent>(_onGetUserEvent);
    on<AuthenticateUserEvent>(_onAuthenticateUserEvent);
    on<VerifySessionEvent>(_onVerifySessionEvent);
  }

  final _authService = AuthenticationService();

  AuthenticationState get initialState => UninitializedState();

  Future<void> _onSignUpEvent(
      SignUpEvent event, Emitter<AuthenticationState> emit) async {
    emit(SigningUpState());
    try {
      await _authService.signUp(email: event.email, password: event.password);
      emit(SignedUpState());
    } on Exception catch (e) {
      emit(SigningUpErrorState(message: e.toString()));
    }
  }

  Future<void> _onLogInEvent(
      LogInEvent event, Emitter<AuthenticationState> emit) async {
    emit(LoggingInState());
    try {
      await _authService.logIn(email: event.email, password: event.password);
      emit(LoggedInState());
    } on Exception catch (e) {
      emit(LoggingInErrorState(message: e.toString()));
    }
  }

  Future<void> _onGetUserEvent(
      GetUserEvent event, Emitter<AuthenticationState> emit) async {
    emit(RetrievingUserState());
    try {
      final response = await _authService.getUser(email: event.email);
      emit(UserRetrievedState(salt: response[Keys.salt], verifier: response[Keys.verifier]));
    } on Exception catch (e) {
      emit(RetrievingUserErrorState(message: e.toString()));
    }
  }

  Future<void> _onAuthenticateUserEvent(
      AuthenticateUserEvent event, Emitter<AuthenticationState> emit) async {
    emit(AuthenticatingUserState());
    try {
      final response =
          await _authService.authenticate(email: event.email, A: event.A);
      emit(UserAuthenticatedState(s: response[Keys.s], B: response[Keys.B]));
    } on Exception catch (e) {
      emit(AuthenticatingUserErrorState(message: e.toString()));
    }
  }

  Future<void> _onVerifySessionEvent(
      VerifySessionEvent event, Emitter<AuthenticationState> emit) async {
    emit(VerifyingSessionState());
    try {
      final response =
          await _authService.verify(email: event.email, A: event.A, M: event.M);
      emit(SessionVerifiedState());
    } on Exception catch (e) {
      emit(VerifyingSessionErrorState(message: e.toString()));
    }
  }
}
