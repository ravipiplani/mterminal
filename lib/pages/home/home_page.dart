import 'package:animate_do/animate_do.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/colors.dart';
import '../../layout/device.dart';
import '../../reactive/providers/app_provider.dart';
import '../../widgets/fade_indexed_stack.dart';
import '../../widgets/installers.dart';
import '../../widgets/ssh_terminal.dart';
import '../code_pilot/code_pilot_page.dart';
import '../database/database_page.dart';
import '../git/git_page.dart';
import '../host/host_page.dart';
import '../http/http_page.dart';
import '../local_terminal/local_terminal_page.dart';
import '../project/project_page.dart';
import '../setting/setting_page.dart';
import '../sftp/sftp_page.dart';
import '../shortcut/shortcut_page.dart';
import 'home.dart';
import 'installer_view.dart';

class ToolNavigationItem {
  ToolNavigationItem({required this.key, required this.label, required this.icon, this.color});

  final String key;
  final String label;
  final Icon icon;
  final Color? color;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late AppProvider _watchAppProvider;
  late AppProvider _readAppProvider;
  final _toolsNavigationItems = <ToolNavigationItem>[
    ToolNavigationItem(key: 'home', icon: const Icon(Icons.home), label: 'HOME'),
    if (!kIsWeb) ToolNavigationItem(key: 'local_terminal', icon: const Icon(Icons.terminal), label: 'TERMINAL'),
    ToolNavigationItem(key: 'hosts', icon: const Icon(Icons.computer), label: 'HOSTS'),
    ToolNavigationItem(key: 'shortcuts', icon: const Icon(Icons.switch_access_shortcut), label: 'SHORTCUTS'),
    ToolNavigationItem(key: 'sftp', icon: const Icon(Icons.file_open), label: 'SFTP'),
    ToolNavigationItem(key: 'database', icon: const Icon(Icons.dataset_outlined), label: 'DATABASE'),
    ToolNavigationItem(key: 'git', icon: const Icon(Icons.merge), label: 'GIT'),
    ToolNavigationItem(key: 'http', icon: const Icon(Icons.network_ping), label: 'HTTP'),
    ToolNavigationItem(key: 'projects', icon: const Icon(Icons.branding_watermark), label: 'PROJECTS'),
    ToolNavigationItem(key: 'code_pilot', icon: const Icon(Icons.smart_toy), label: 'CODE PILOT'),
    ToolNavigationItem(key: 'settings', icon: const Icon(Icons.settings), label: 'SETTINGS'),
  ];
  late List<Widget> _tools;
  late SSHTerminal _terminal;

  @override
  void initState() {
    _readAppProvider = context.read<AppProvider>();
    const isWeb = kIsWeb;
    const installer = Installers();
    const installerView = InstallerView(child: installer);
    _tools = [
      const Home(),
      const LocalTerminalPage(),
      isWeb ? installerView : const HostPage(),
      isWeb ? installerView : const ShortcutPage(),
      isWeb ? installerView : const SFTPPage(),
      isWeb ? installerView : const DatabasePage(),
      const GITPage(),
      const HTTPPage(),
      const ProjectPage(),
      const CodePilotPage(),
      const SettingPage(),
    ];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _watchAppProvider = context.watch<AppProvider>();
    return Container(
      width: Device.width(context),
      height: Device.height(context),
      decoration: const BoxDecoration(
          gradient: LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        stops: [0.5, 0.9],
        colors: [
          kPrimaryDark,
          kTertiaryDark,
        ],
      )),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: FadeIndexedStack(index: _toolsNavigationItems.indexWhere((tool) => tool.key == _watchAppProvider.selectedTool), children: _tools),
          ),
          _dock
        ],
      ),
    );
  }

  Widget get _dock => AnimatedPositioned(
        duration: const Duration(milliseconds: 400),
        curve: Curves.linearToEaseOut,
        width: Device.isDesktop(context) ? null : Device.width(context),
        top: !_watchAppProvider.isDockPinned && _watchAppProvider.isDockHidden
            ? -100
            : _watchAppProvider.isDockCollapsed
                ? 2
                : Device.column(context),
        child: MouseRegion(
          onEnter: _watchAppProvider.isDockCollapsed && !_watchAppProvider.isDockPinned
              ? (event) {
                  _readAppProvider.isDockHidden = false;
                }
              : null,
          onExit: _watchAppProvider.isDockCollapsed && !_watchAppProvider.isDockPinned
              ? (event) {
                  _readAppProvider.isDockHidden = true;
                }
              : null,
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(Device.margin(context)),
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4), borderRadius: const BorderRadius.all(Radius.circular(8))),
                child: Wrap(
                  spacing: Device.margin(context),
                  runSpacing: Device.margin(context),
                  children: _toolsNavigationItems.map((tool) => _dockItem(tool)).toList(),
                ),
              ),
              if (_watchAppProvider.isDockCollapsed) ...[
                SizedBox(height: Device.margin(context) / 2),
                Tooltip(
                  message: _watchAppProvider.isDockPinned ? 'Unpin Dock' : 'Pin Dock',
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        _readAppProvider.isDockPinned = !_readAppProvider.isDockPinned;
                      },
                      child: SizedBox(
                        width: Device.margin(context) * 2,
                        child: Container(
                            height: Device.margin(context) / 2,
                            decoration: BoxDecoration(
                                color: _watchAppProvider.isDockPinned ? Colors.green.withOpacity(0.3) : Colors.white.withOpacity(0.3),
                                borderRadius: const BorderRadius.all(Radius.circular(8)))),
                      ),
                    ),
                  ),
                )
              ],
              if (_watchAppProvider.selectedTool != 'home')
                FadeIn(
                  child: Text(
                    _watchAppProvider.selectedTool.replaceAll('_', ' ').toUpperCase(),
                    style: Device.isDesktop(context) ? Theme.of(context).textTheme.displaySmall : Theme.of(context).textTheme.titleLarge,
                  ),
                )
            ],
          ),
        ),
      );

  Widget _dockItem(ToolNavigationItem tool) {
    final isSelected = _watchAppProvider.selectedTool == tool.key;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          _readAppProvider.selectedTool = tool.key;
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              padding: EdgeInsets.all(Device.margin(context)),
              height: _watchAppProvider.isDockCollapsed ? 60 : 100,
              width: _watchAppProvider.isDockCollapsed ? 60 : 100,
              duration: const Duration(milliseconds: 400),
              curve: Curves.linearToEaseOut,
              decoration: BoxDecoration(
                  color: tool.color?.withOpacity(0.7) ?? Theme.of(context).colorScheme.primaryContainer.withOpacity(isSelected ? 1 : 0.4),
                  borderRadius: const BorderRadius.all(Radius.circular(8))),
              child: tool.icon,
            ),
            SizedBox(height: _watchAppProvider.isDockCollapsed ? 4 : 8),
            Text(
              tool.label,
              style: Theme.of(context).textTheme.labelSmall,
            ),
            if (isSelected)
              const CircleAvatar(
                radius: 2,
                backgroundColor: Colors.black,
              )
          ],
        ),
      ),
    );
  }
}
