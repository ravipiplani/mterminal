import 'package:flutter/material.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:provider/provider.dart';
import 'package:terminal/models/host.dart';
import 'package:terminal/pages/host/add_host.dart';

import '../../layout/device.dart';
import '../../reactive/providers/app_provider.dart';
import '../../services/host_service.dart';
import '../../widgets/action_tile.dart';
import '../../widgets/ssh_terminal.dart';

class HostPage extends StatefulWidget {
  const HostPage({super.key});

  @override
  State<HostPage> createState() => _HostPageState();
}

class _HostPageState extends State<HostPage> {
  late AppProvider _readAppProvider;
  late Future<List<Host>> _futureHosts;

  @override
  void initState() {
    _futureHosts = _getHosts();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _readAppProvider = context.read<AppProvider>();
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: FutureBuilder<List<Host>>(
            future: _futureHosts,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.connectionState == ConnectionState.done && (!snapshot.hasData || snapshot.data!.isEmpty)) {
                return const Center(child: Text('No hosts found.'));
              }
              return Column(
                children: snapshot.data!
                    .map((host) => ActionTile(
                        title: host.name,
                        subTitle: '#${host.tag.name}',
                        leading: CircleAvatar(backgroundColor: Theme.of(context).primaryColor, child: Text(host.name[0].toUpperCase())),
                        actions: [
                          IconButton(onPressed: () {
                            showModalSideSheet(context: context, withCloseControll: false, body: AddHost(host: host, callback: _refresh));
                          }, icon: Icon(Icons.edit, color: Theme.of(context).disabledColor,))
                        ],
                        trailingIcon: Icons.arrow_forward,
                        onIconPressed: () {
                          if (_readAppProvider.activeTerminals.containsKey(host.id)) {
                            return;
                          }
                          _readAppProvider.activeTerminals.putIfAbsent(
                              host.id,
                              () => SSHTerminal(
                                    host: host,
                                    onExit: _onTerminalExit,
                                  ));
                          _readAppProvider.selectedTerminal = host.id;
                          _readAppProvider.selectedNavigationRailIndex = null;
                        }))
                    .toList(),
              );
            }),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalSideSheet(context: context, withCloseControll: false, body: AddHost(callback: _refresh));
        },
        label: const Text('Add Host'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  void _onTerminalExit(int id) {
    _readAppProvider.selectedTerminal = null;
    _readAppProvider.selectedNavigationRailIndex = 0;
    _readAppProvider.activeTerminals.remove(id);
  }

  Future<List<Host>> _getHosts() async {
    final hostService = HostService();
    final hosts = await hostService.get();
    return hosts;
  }

  void _refresh() {
    setState(() {
      _futureHosts = _getHosts();
    });
  }
}
