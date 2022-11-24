import 'package:flutter/material.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:provider/provider.dart';
import 'package:terminal/pages/host/add_host.dart';

import '../../layout/device.dart';
import '../../reactive/providers/app_provider.dart';
import '../../widgets/action_tile.dart';
import '../../widgets/ssh_terminal.dart';

class HostPage extends StatefulWidget {
  const HostPage({super.key});

  @override
  State<HostPage> createState() => _HostPageState();
}

class _HostPageState extends State<HostPage> {
  late AppProvider _readAppProvider;

  @override
  Widget build(BuildContext context) {
    _readAppProvider = context.read<AppProvider>();
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            ActionTile(
                title: 'prod-los',
                subTitle: '#dev',
                leading: CircleAvatar(backgroundColor: Theme.of(context).primaryColor, child: const Text('P')),
                trailingIcon: Icons.arrow_forward,
                onDoubleTap: () {
                  if (_readAppProvider.activeTerminals.containsKey('prod-los')) {
                    return;
                  }
                  _readAppProvider.activeTerminals.putIfAbsent(
                      'prod-los',
                      () => SSHTerminal(
                            id: 'prod-los',
                            key: const ValueKey<String>('prod-los'),
                            host: '10.0.3.91',
                            username: 'ubuntu',
                            keyPath: '/Users/ravipiplani/Downloads/progcap-prod-keypair.pem',
                            onExit: _onTerminalExit,
                          ));
                  _readAppProvider.selectedTerminal = 'prod-los';
                  _readAppProvider.selectedNavigationRailIndex = null;
                })
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalSideSheet(context: context, withCloseControll: false, body: const AddHost());
        },
        label: const Text('Add Host'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  void _onTerminalExit(String id) {
    _readAppProvider.selectedTerminal = null;
    _readAppProvider.selectedNavigationRailIndex = 0;
    _readAppProvider.activeTerminals.remove(id);
  }
}
