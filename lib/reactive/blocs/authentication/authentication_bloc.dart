import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../config/keys.dart';
import '../../../services/authentication_service.dart';

part 'authentication_event.dart';

part 'authentication_state.dart';

class AuthenticationBloc extends Bloc<AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc() : super(UninitializedState()) {
    on<SignUpEvent>(_onSignUpEvent);
    on<LogInEvent>(_onLogInEvent);
    on<GetUserEvent>(_onGetUserEvent);
  }

  final _authService = AuthenticationService();

  AuthenticationState get initialState => UninitializedState();

  Future<void> _onSignUpEvent(SignUpEvent event, Emitter<AuthenticationState> emit) async {
    emit(SigningUpState());
    try {
      await _authService.signUp(email: event.email, password: event.password);
      emit(SignedUpState());
    } on Exception catch (e) {
      emit(SigningUpErrorState(message: e.toString()));
    }
  }

  Future<void> _onLogInEvent(LogInEvent event, Emitter<AuthenticationState> emit) async {
    emit(LoggingInState());
    try {
      await _authService.logIn(email: event.email, password: event.password);
      emit(LoggedInState());
    } on Exception catch (e) {
      emit(LoggingInErrorState(message: e.toString()));
    }
  }

  Future<void> _onGetUserEvent(GetUserEvent event, Emitter<AuthenticationState> emit) async {
    emit(RetrievingUserState());
    try {
      final response = await _authService.getUser(email: event.email);
      emit(UserRetrievedState(salt: response[Keys.salt], verifier: response[Keys.verifier]));
    } on Exception catch (e) {
      emit(RetrievingUserErrorState(message: e.toString()));
    }
  }
}
