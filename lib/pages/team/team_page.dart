import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../layout/device.dart';
import '../../models/team.dart';
import '../../models/team_user.dart';
import '../../reactive/blocs/team/team_bloc.dart';
import '../../utilities/get_mterminal.dart';
import '../../widgets/dialogs/team_change_dialog.dart';
import '../../widgets/title_card.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  late Team _selectedTeam;
  late bool _canDeleteAdminUser;

  @override
  void initState() {
    _selectedTeam = GetMterminal.selectedTeam();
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
        onPressed: () {},
        label: const Text('Add User'),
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
                      _canDeleteAdminUser = teamUsers.where((teamUser) => teamUser.role == Role.admin).length > 1;
                    }
                    return ListView(
                        shrinkWrap: true,
                        padding: EdgeInsets.all(Device.margin(context)),
                        children: teamUsers
                            .map((teamUser) {
                              return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(teamUser.user.fullName.capitalize ?? 'Name'),
                                  subtitle: Text(teamUser.roleLabel),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: _canDeleteAdminUser ? () {} : null,
                                    tooltip: _canDeleteAdminUser ? null : 'You cannot delete the only Admin user.',
                                  ),
                                );
                            })
                            .toList());
                  })),
            ],
          ),
        ),
      ),
    );
  }
}
