import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connect/pages/credential/credential_page.dart';
import 'package:connect/pages/host/host_page.dart';
import 'package:connect/pages/setting/setting_page.dart';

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
    const NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Settings'))
  ];
  final _destinations = <Widget>[const HostPage(), const CredentialPage(), const SettingPage()];

  @override
  Widget build(BuildContext context) {
    _readAppProvider = context.read<AppProvider>();
    _watchAppProvider = context.watch<AppProvider>();
    return Row(
      children: [
        Expanded(
          child: NavigationRail(
            groupAlignment: -0.8,
            extended: true,
            backgroundColor: Colors.white.withOpacity(0.8),
            useIndicator: true,
            destinations: _navigationRailDestinations,
            selectedIndex: _watchAppProvider.selectedNavigationRailIndex,
            onDestinationSelected: (index) {
              _readAppProvider.selectedNavigationRailIndex = index;
              _readAppProvider.selectedTerminal = null;
            },
            trailing: ListView(
              shrinkWrap: true,
              children: _readAppProvider.activeTerminals.entries
                  .map((e) => ListTile(
                        selectedTileColor: Colors.black,
                        dense: true,
                        selected: _watchAppProvider.selectedTerminal == e.key,
                        title: Text(e.value.host.name),
                        onTap: () {
                          _readAppProvider.selectedNavigationRailIndex = null;
                          _readAppProvider.selectedTerminal = e.key;
                        },
                        trailing: IconButton(
                            icon: Icon(Icons.close, size: Theme.of(context).textTheme.titleSmall!.fontSize),
                            onPressed: () {
                              _readAppProvider.activeTerminals.remove(e.key);
                              _readAppProvider.selectedNavigationRailIndex = 0;
                            }),
                      ))
                  .toList(),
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
                      ? _readAppProvider.activeTerminals.keys.toList().indexOf(_readAppProvider.selectedTerminal!)
                      : null,
                  children: _watchAppProvider.activeTerminals.entries.map((e) => e.value).toList())
            ],
          ),
        )
      ],
    );
    // child: _selectedNavigationRailIndex != null
  }
}
