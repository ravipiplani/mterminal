part of 'team_bloc.dart';

abstract class TeamEvent {}

class UninitializedEvent extends TeamEvent {}

class GetTeamEvent extends TeamEvent {
  GetTeamEvent({required this.teamId});

  final int teamId;

  List<Object> get props => [teamId];
}

class UpdateTeamEvent extends TeamEvent {
  UpdateTeamEvent({required this.teamId, required this.data});

  final int teamId;
  final Map<String, dynamic> data;

  List<Object> get props => [teamId, data];
}
