import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';

import '../../layout/device.dart';
import '../../models/role_type.dart';
import '../../models/team_invite.dart';
import '../../models/team_user.dart';
import '../../reactive/blocs/team/team_bloc.dart';
import '../../utilities/get_mterminal.dart';
import '../../widgets/dialogs/team_change_dialog.dart';
import '../../widgets/title_card.dart';
import 'invite_user.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  final _selectedTeam = GetMterminal.selectedTeam();
  late bool _canDeleteAdminUser;
  final _cancelInviteTeamBloc = TeamBloc();

  @override
  void initState() {
    BlocProvider.of<TeamBloc>(context).add(GetTeamEvent(teamId: _selectedTeam.id));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return _body;
  }

  Widget get _body {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalSideSheet(
              context: context,
              width: Device.isMobile(context) ? Device.width(context) : null,
              barrierDismissible: true,
              withCloseControll: false,
              body: InviteUser(
                validate: (email) {},
              ));
        },
        label: const Text('Invite User'),
        icon: const Icon(Icons.person_add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(Device.margin(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Chip(
                    label: Text(_selectedTeam.name),
                  ),
                  IconButton(
                    onPressed: () {
                      showTeamChangeDialog(context);
                    },
                    icon: const Icon(Icons.change_circle_outlined),
                    tooltip: 'Change Team',
                  ),
                  const Spacer(),
                  TextButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Create Team'))
                ],
              ),
              SizedBox(height: Device.margin(context)),
              TitleCard(
                  title: 'Team',
                  child: BlocBuilder<TeamBloc, TeamState>(builder: (context, state) {
                    final teamUsers = <TeamUser>[];
                    if (state is TeamRetrievedState) {
                      teamUsers.addAll(state.team.teamUsers);
                      final loggedInUser = teamUsers.firstWhere((teamUser) => teamUser.user.id == GetMterminal.user().id);
                      _canDeleteAdminUser = loggedInUser.role == RoleType.admin && teamUsers.where((teamUser) => teamUser.role == RoleType.admin).length > 1;
                    }
                    return ListView(
                        shrinkWrap: true,
                        padding: EdgeInsets.all(Device.margin(context)),
                        children: teamUsers.map((teamUser) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text("${teamUser.user.fullName.capitalize ?? 'Name'} (${teamUser.roleLabel})"),
                            subtitle: Text(teamUser.user.email),
                            trailing: _canDeleteAdminUser ? IconButton(icon: const Icon(Icons.delete), onPressed: () {}) : null,
                          );
                        }).toList());
                  })),
              SizedBox(height: Device.margin(context)),
              BlocBuilder<TeamBloc, TeamState>(builder: (context, state) {
                final teamInvites = <TeamInvite>[];
                if (state is TeamRetrievedState) {
                  if (state.team.teamInvites.isEmpty) {
                    return const SizedBox();
                  }
                  teamInvites.addAll(state.team.teamInvites);
                }
                return TitleCard(
                    title: 'Invited Users',
                    child: ListView(
                        shrinkWrap: true,
                        padding: EdgeInsets.all(Device.margin(context)),
                        children: teamInvites.map((teamInvite) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(teamInvite.user.email),
                            subtitle: Text(teamInvite.roleLabel),
                            trailing: BlocConsumer<TeamBloc, TeamState>(
                                bloc: _cancelInviteTeamBloc,
                                listener: (context, state) {
                                  if (state is CancellingInviteErrorState) {
                                    GetMterminal.snackBar(context, content: state.message);
                                  }
                                  if (state is InviteCancelledState) {
                                    BlocProvider.of<TeamBloc>(context).add(GetTeamEvent(teamId: _selectedTeam.id));
                                    GetMterminal.snackBar(context, content: state.message);
                                  }
                                },
                                builder: (context, state) {
                                  return OutlinedButton(
                                      onPressed: state is CancellingInviteState
                                          ? null
                                          : () {
                                              _cancelInvite(teamInvite);
                                            },
                                      child: const Text('Cancel Invite'));
                                }),
                          );
                        }).toList()));
              }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cancelInvite(TeamInvite invite) async {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            icon: const Icon(Icons.cancel),
            title: Text(invite.user.email),
            content: const Text('Are you sure you want to cancel this invite?'),
            actions: [
              TextButton(
                  onPressed: () {
                    Get.back();
                  },
                  child: const Text('Go Back')),
              ElevatedButton(
                  onPressed: () async {
                    _cancelInviteTeamBloc.add(CancelInviteEvent(teamId: _selectedTeam.id, teamInviteId: invite.id));
                    Get.back();
                  },
                  child: const Text('Yes'))
            ],
          );
        });
  }
}
