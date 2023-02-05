import 'package:connect/config/colors.dart';
import 'package:connect/layout/device.dart';
import 'package:connect/pages/credential/credential_page.dart';
import 'package:connect/pages/host/host_page.dart';
import 'package:connect/pages/local/local_page.dart';
import 'package:connect/pages/setting/setting_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xterm/ui.dart';

import '../../reactive/providers/app_provider.dart';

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
    const NavigationRailDestination(icon: Icon(Icons.terminal), label: Text('Local'))
  ];
  final _destinations = <Widget>[const HostPage(), const CredentialPage(), const SettingPage(), const LocalPage()];

  @override
  Widget build(BuildContext context) {
    _readAppProvider = context.read<AppProvider>();
    _watchAppProvider = context.watch<AppProvider>();
    return Row(
      children: [
        Expanded(
          child: NavigationRail(
            extended: true,
            useIndicator: true,
            leading: Padding(
              padding: EdgeInsets.symmetric(vertical: Device.margin(context)),
              child: RichText(
                  text: TextSpan(
                      text: 'm',
                      style: Theme.of(context).textTheme.titleLarge,
                      children: [TextSpan(text: 'Terminal', style: Theme.of(context).textTheme.titleLarge!.copyWith(color: kPrimaryLight))])),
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
                  title: Text(sshTerminal.host.name),
                  onTap: () {
                    _readAppProvider.selectedNavigationRailIndex = null;
                    _readAppProvider.selectedTerminal = index;
                  },
                  trailing: IconButton(
                      icon: Icon(Icons.close, size: Theme.of(context).textTheme.titleSmall!.fontSize),
                      onPressed: () {
                        _readAppProvider.activeTerminals.removeWhere((sshTerminal) => (sshTerminal.key as ValueKey<int>).value == index);
                        _readAppProvider.selectedNavigationRailIndex = 0;
                      }),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Stack(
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
        )
      ],
    );
    // child: _selectedNavigationRailIndex != null
  }
}
