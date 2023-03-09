import 'package:connect/layout/device.dart';
import 'package:connect/pages/credential/credential_page.dart';
import 'package:connect/pages/host/host_page.dart';
import 'package:connect/pages/setting/setting_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xterm/ui.dart';

import '../../reactive/providers/app_provider.dart';
import '../../utilities/helper.dart';
import '../../widgets/login.dart';
import '../../widgets/logo.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late AppProvider _readAppProvider;
  late AppProvider _watchAppProvider;
  final _navigationRailDestinations = <NavigationRailDestination>[
    const NavigationRailDestination(icon: Icon(Icons.computer), label: Text('Hosts')),
    const NavigationRailDestination(icon: Icon(Icons.key), label: Text('Credentials')),
    const NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Settings')),
  ];
  final _destinations = <Widget>[const HostPage(), const CredentialPage(), const SettingPage()];

  @override
  Widget build(BuildContext context) {
    _readAppProvider = context.read<AppProvider>();
    _watchAppProvider = context.watch<AppProvider>();
    return Row(
      children: [
        SizedBox(
          width: 280,
          child: NavigationRail(
            extended: true,
            useIndicator: true,
            leading: Column(
              children: [
                SizedBox(height: Device.margin(context)),
                ListTile(
                  title: const Logo(),
                  trailing: IconButton(
                      tooltip: 'Open Local Terminal',
                      onPressed: () {
                        Helper.activateTerminal(appProvider: _readAppProvider, terminalName: 'local');
                      },
                      icon: const Icon(Icons.terminal)),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(Device.margin(context), Device.margin(context), Device.margin(context), Device.margin(context) * 2),
                  child: Divider(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                  ),
                )
              ],
            ),
            destinations: _navigationRailDestinations,
            selectedIndex: _watchAppProvider.selectedNavigationRailIndex,
            onDestinationSelected: (index) {
              _readAppProvider.selectedNavigationRailIndex = index;
              _readAppProvider.selectedTerminal = null;
            },
            trailing: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.only(top: Device.margin(context)),
              children: _readAppProvider.activeTerminals.map((sshTerminal) {
                final index = (sshTerminal.key as ValueKey<int>).value;
                return ListTile(
                  selectedTileColor: Colors.black,
                  dense: true,
                  selectedColor: TerminalThemes.whiteOnBlack.brightGreen,
                  selected: _watchAppProvider.selectedTerminal == index,
                  title: Text(sshTerminal.host?.name ?? sshTerminal.name ?? 'Local'),
                  onTap: () {
                    _readAppProvider.selectedNavigationRailIndex = null;
                    _readAppProvider.selectedTerminal = index;
                  },
                  trailing: IconButton(
                      icon: Icon(Icons.close, size: Theme.of(context).textTheme.titleSmall!.fontSize),
                      onPressed: () {
                        _readAppProvider.selectedTerminal = null;
                        _readAppProvider.selectedNavigationRailIndex = 0;
                        _readAppProvider.activeTerminals.removeWhere((sshTerminal) => (sshTerminal.key as ValueKey<int>).value == index);
                      }),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Scaffold(
            appBar: _watchAppProvider.selectedTerminal == null
                ? AppBar(
                    title: _watchAppProvider.isLoggedIn
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.verified_user),
                                label: const Text('Hola Ravi'),
                                onPressed: () {
                                  _readAppProvider.selectedNavigationRailIndex = 2;
                                },
                              ),
                              SizedBox(width: Device.margin(context)),
                              if (_watchAppProvider.isLicenseActive)
                                FilterChip(
                                  label: const Text('Professional'),
                                  selected: true,
                                  showCheckmark: false,
                                  onSelected: (v) {},
                                )
                              else
                                FilterChip(
                                  label: const Text('Light'),
                                  selected: true,
                                  showCheckmark: false,
                                  onSelected: (v) {},
                                )
                            ],
                          )
                        : TextButton.icon(
                            icon: const Icon(Icons.verified_user),
                            label: const Text('My Account'),
                            onPressed: _loginDialog,
                          ))
                : null,
            body: Stack(
              children: [
                if (_readAppProvider.selectedNavigationRailIndex != null) _destinations[_readAppProvider.selectedNavigationRailIndex!],
                IndexedStack(
                    index: _readAppProvider.selectedTerminal != null
                        ? _readAppProvider.activeTerminals
                            .indexWhere((sshTerminal) => (sshTerminal.key as ValueKey<int>).value == _readAppProvider.selectedTerminal)
                        : null,
                    children: _watchAppProvider.activeTerminals)
              ],
            ),
          ),
        )
      ],
    );
    // child: _selectedNavigationRailIndex != null
  }

  void _loginDialog() {
    showDialog(
        context: context,
        builder: (context) {
          return const Login();
        });
  }
}
