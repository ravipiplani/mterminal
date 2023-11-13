part of 'team_bloc.dart';

abstract class TeamState {
  TeamState();
}

class UninitializedState extends TeamState {}

//Retrieve Team
class RetrievingTeamState extends TeamState {}

class TeamRetrievedState extends TeamState {
  TeamRetrievedState({required this.team});

  final Team team;

  List<Object> get props => [team];
}

class RetrievingTeamErrorState extends TeamState {
  RetrievingTeamErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

//Update Team
class UpdatingTeamState extends TeamState {}

class TeamUpdatedState extends TeamState {
  TeamUpdatedState({required this.team});

  final Team team;

  List<Object> get props => [team];
}

class UpdatingTeamErrorState extends TeamState {
  UpdatingTeamErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}
