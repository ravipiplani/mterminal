import 'package:connect/models/host.dart';
import 'package:connect/pages/host/add_host.dart';
import 'package:connect/utilities/helper.dart';
import 'package:flutter/material.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:provider/provider.dart';

import '../../layout/device.dart';
import '../../reactive/providers/app_provider.dart';
import '../../services/host_service.dart';
import '../../widgets/action_tile.dart';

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
              return Wrap(
                children: snapshot.data!
                    .map((host) => Container(
                          width: 360,
                          margin: EdgeInsets.only(right: Device.margin(context), bottom: Device.margin(context)),
                          child: ActionTile(
                              title: host.name,
                              subTitle: '#${host.tag.name}',
                              leading: CircleAvatar(child: Text(host.name[0].toUpperCase())),
                              actions: [
                                IconButton(
                                    onPressed: () {
                                      showModalSideSheet(context: context, withCloseControll: false, body: AddHost(host: host, callback: _refresh));
                                    },
                                    icon: Icon(
                                      Icons.edit,
                                      color: Theme.of(context).disabledColor,
                                    ))
                              ],
                              trailingIcon: Icons.arrow_forward,
                              onIconPressed: () {
                                Helper.activateTerminal(appProvider: _readAppProvider, host: host);
                              }),
                        ))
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
