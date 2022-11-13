import 'package:flutter/material.dart';
import 'package:terminal/layout/device.dart';

import '../widgets/ssh_terminal.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _navigationRailDestinations = <NavigationRailDestination>[];
  final _destinations = <Widget>[];
  final _activeTerminals = <String, SSHTerminal>{};
  String? _selectedTerminal;
  int? _selectedNavigationRailIndex;

  @override
  void initState() {
    super.initState();
    _selectedNavigationRailIndex = 0;
    _navigationRailDestinations.addAll([
      const NavigationRailDestination(icon: Icon(Icons.home), label: Text('Home')),
      const NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Settings'))
    ]);
  }

  @override
  Widget build(BuildContext context) {
    _destinations.addAll([_hosts, Container()]);
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: NavigationRail(
            leading: FloatingActionButton(
              onPressed: () {},
              child: const Icon(Icons.add),
            ),
            groupAlignment: -0.8,
            labelType: NavigationRailLabelType.all,
            backgroundColor: Colors.grey.shade100,
            useIndicator: true,
            destinations: _navigationRailDestinations,
            selectedIndex: _selectedNavigationRailIndex,
            onDestinationSelected: (index) {
              setState(() {
                _selectedTerminal = null;
                _selectedNavigationRailIndex = index;
              });
            },
            trailing: Column(
              children: _activeTerminals.entries
                  .map((e) => ListTile(
                        selected: _selectedTerminal == e.key,
                        title: Text(e.key),
                        onTap: () {
                          setState(() {
                            _selectedNavigationRailIndex = null;
                            _selectedTerminal = e.key;
                          });
                        },
                        trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _activeTerminals.remove(e.key);
                                _selectedNavigationRailIndex = 0;
                              });
                            }),
                      ))
                  .toList(),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Stack(
            children: [
              if (_selectedNavigationRailIndex != null) _destinations[_selectedNavigationRailIndex!],
              IndexedStack(
                  index: _selectedTerminal != null ? _activeTerminals.keys.toList().indexOf(_selectedTerminal!) : null,
                  children: _activeTerminals.entries.map((e) => e.value).toList())
            ],
          ),
        )
      ],
    );
    // child: _selectedNavigationRailIndex != null
  }

  Widget get _hosts => Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            _hostCard('prod-los'),
            _hostCard('prod-los1'),
          ],
        ),
      );

  void _onTerminalExit(String id) {
    setState(() {
      _selectedTerminal = null;
      _selectedNavigationRailIndex = 0;
      _activeTerminals.remove(id);
    });
  }

  Widget _hostCard(String hostId) {
    return GestureDetector(
      child: Card(
        clipBehavior: Clip.hardEdge,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                  child: ListTile(
                title: Text(hostId),
                subtitle: const Text('#dev'),
                leading: CircleAvatar(backgroundColor: Theme.of(context).primaryColor, child: const Text('P')),
              )),
              Container(
                color: Theme.of(context).primaryColor,
                padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                child: const Icon(Icons.arrow_forward, color: Colors.white),
              )
            ],
          ),
        ),
      ),
      onDoubleTap: () {
        if (_activeTerminals.containsKey(hostId)) {
          return;
        }
        setState(() {
          _activeTerminals.putIfAbsent(
              hostId,
              () => SSHTerminal(
                    id: hostId,
                    key: ValueKey<String>(hostId),
                    host: '10.0.3.91',
                    username: 'ubuntu',
                    keyPath: '/Users/ravipiplani/Downloads/progcap-prod-keypair.pem',
                    onExit: _onTerminalExit,
                  ));
          _selectedTerminal = hostId;
          _selectedNavigationRailIndex = null;
        });
      },
    );
  }
}
