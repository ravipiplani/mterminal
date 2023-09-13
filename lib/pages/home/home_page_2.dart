import 'package:flutter/material.dart';

import '../../config/colors.dart';
import '../../layout/device.dart';
import '../../widgets/logo.dart';

class Tool {
  Tool({required this.label, required this.icon});

  final String label;
  final Icon icon;
}

class HomePage2 extends StatefulWidget {
  const HomePage2({super.key});

  @override
  State<HomePage2> createState() => _HomePage2State();
}

class _HomePage2State extends State<HomePage2> {
  final _tools = <Tool>[
    Tool(icon: const Icon(Icons.smart_toy), label: 'CODE PILOT'),
    Tool(icon: const Icon(Icons.computer), label: 'HOSTS'),
    Tool(icon: const Icon(Icons.switch_access_shortcut), label: 'SHORTCUTS'),
    Tool(icon: const Icon(Icons.file_open), label: 'SFTP'),
    Tool(icon: const Icon(Icons.dataset_outlined), label: 'DATABASE'),
    Tool(icon: const Icon(Icons.code), label: 'NOTEBOOK'),
    Tool(icon: const Icon(Icons.merge), label: 'GIT'),
    Tool(icon: const Icon(Icons.network_ping), label: 'HTTP'),
    Tool(icon: const Icon(Icons.branding_watermark), label: 'PROJECT'),
    Tool(icon: const Icon(Icons.key), label: 'CREDENTIAL'),
  ];
  final _selectedTool = 'HOSTS';
  late bool _isDockCollapsed;

  @override
  void initState() {
    _isDockCollapsed = false;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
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
          AnimatedPositioned(
            duration: const Duration(milliseconds: 400),
            curve: Curves.linearToEaseOut,
            top: _isDockCollapsed ? Device.margin(context) : 200,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(Device.margin(context)),
                  decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4), borderRadius: const BorderRadius.all(Radius.circular(8))),
                  child: Wrap(
                    spacing: Device.margin(context),
                    children: _tools.map((e) => _dockItem(e, e.label == _selectedTool)).toList(),
                  ),
                ),
                SizedBox(height: Device.margin(context)),
                FilledButton(
                    onPressed: () {
                      setState(() {
                        _isDockCollapsed = false;
                      });
                    },
                    child: const Text('HOME'))
              ],
            ),
          ),
        ],
      ),
    ));
  }

  Widget _dockItem(Tool tool, bool isSelected) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isDockCollapsed = true;
          });
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              padding: EdgeInsets.all(Device.margin(context)),
              height: _isDockCollapsed ? 60 : 150,
              width: _isDockCollapsed ? 60 : 150,
              duration: const Duration(milliseconds: 400),
              curve: Curves.linearToEaseOut,
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withOpacity(isSelected ? 1 : 0.4),
                  borderRadius: const BorderRadius.all(Radius.circular(8))),
              child: tool.icon,
            ),
            SizedBox(height: _isDockCollapsed ? 4 : 8),
            Text(
              tool.label,
              style: Theme.of(context).textTheme.labelSmall,
            )
          ],
        ),
      ),
    );
  }
}
