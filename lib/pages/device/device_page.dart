import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../config/keys.dart';
import '../../models/app_device.dart';
import '../../reactive/blocs/app_device/app_device_bloc.dart';
import '../../widgets/title_card.dart';

class DevicePage extends StatefulWidget {
  const DevicePage({super.key});

  @override
  State<DevicePage> createState() => _DevicePageState();
}

class _DevicePageState extends State<DevicePage> {
  @override
  void initState() {
    BlocProvider.of<AppDeviceBloc>(context).add(GetAppDevicesEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return TitleCard(
        title: 'Devices',
        child: BlocBuilder<AppDeviceBloc, AppDeviceState>(builder: (context, state) {
          final devices = <AppDevice>[];
          if (state is AppDevicesRetrievedState) {
            devices.addAll(state.appDevices);
          }
          return ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: devices
                  .map((device) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(device.name),
                        subtitle: Text('Last used on ${DateFormat(Keys.ddMMMMyHma).format(device.lastActiveAt.toLocal())}'),
                        trailing: TextButton(
                          onPressed: () {},
                          child: const Text('Log Out'),
                        ),
                      ))
                  .toList());
        }));
  }
}
