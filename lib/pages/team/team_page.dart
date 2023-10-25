import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/app_device.dart';
import '../../reactive/blocs/app_device/app_device_bloc.dart';
import '../../utilities/get_mterminal.dart';
import '../../widgets/dialogs/team_change_dialog.dart';
import '../../widgets/title_card.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  @override
  void initState() {
    BlocProvider.of<AppDeviceBloc>(context).add(GetAppDevicesEvent());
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
                    label: Text(GetMterminal.selectedTeam().name),
                  ),
                  IconButton(
                    onPressed: () {
                      showTeamChangeDialog(context);
                    },
                    icon: const Icon(Icons.change_circle_outlined),
                    tooltip: 'Change Team',
                  )
                ],
              ),
              SizedBox(height: Device.margin(context)),
              TitleCard(
                  title: 'Team',
                  child: BlocBuilder<AppDeviceBloc, AppDeviceState>(builder: (context, state) {
                    final devices = <AppDevice>[];
                    if (state is AppDevicesRetrievedState) {
                      devices.addAll(state.appDevices);
                    }
                    return ListView(
                        shrinkWrap: true,
                        padding: EdgeInsets.all(Device.margin(context)),
                        children: devices
                            .map((device) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(device.name),
                                  subtitle: Text('Last used on ${DateFormat(Keys.ddMMMMyHma).format(device.lastActiveAt.toLocal())}'),
                                ))
                            .toList());
                  })),
            ],
          ),
        ),
      ),
    );
  }
}
