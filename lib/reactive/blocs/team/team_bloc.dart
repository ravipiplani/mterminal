import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../models/team.dart';
import '../../../services/team_service.dart';

part 'team_event.dart';
part 'team_state.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc() : super(UninitializedState()) {
    on<GetTeamEvent>(_onGetTeamEvent);
    on<UpdateTeamEvent>(_onUpdateTeamEvent);
  }

  final _teamService = TeamService();

  TeamState get initialState => UninitializedState();

  Future<void> _onGetTeamEvent(GetTeamEvent event, Emitter<TeamState> emit) async {
    emit(RetrievingTeamState());
    try {
      final team = await _teamService.getById(id: event.teamId);
      emit(TeamRetrievedState(team: team));
    } on Exception catch (e) {
      emit(RetrievingTeamErrorState(message: e.toString()));
    }
  }

  Future<void> _onUpdateTeamEvent(UpdateTeamEvent event, Emitter<TeamState> emit) async {
    emit(UpdatingTeamState());
    try {
      final team = await _teamService.update(id: event.teamId, data: event.data);
      emit(TeamUpdatedState(team: team));
    } on Exception catch (e) {
      emit(UpdatingTeamErrorState(message: e.toString()));
    }
  }
}
