import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app_router.dart';
import '../../config/colors.dart';
import '../../layout/device.dart';
import '../../widgets/logo.dart';
import 'home_page.dart';

class Tool {
  Tool({required this.label, required this.icon, required this.onPressed});

  final String label;
  final Icon icon;
  final VoidCallback onPressed;
}

class HomePage2 extends StatefulWidget {
  const HomePage2({super.key});

  @override
  State<HomePage2> createState() => _HomePage2State();
}

class _HomePage2State extends State<HomePage2> {
  final _tools = <Tool>[
    Tool(icon: const Icon(Icons.smart_toy), label: 'CODE PILOT', onPressed: () {}),
    Tool(icon: const Icon(Icons.computer), label: 'HOSTS', onPressed: () {}),
    Tool(icon: const Icon(Icons.switch_access_shortcut), label: 'SHORTCUTS', onPressed: () {}),
    Tool(icon: const Icon(Icons.file_open), label: 'SFTP', onPressed: () {}),
    Tool(icon: const Icon(Icons.dataset_outlined), label: 'DATABASE', onPressed: () {}),
    Tool(icon: const Icon(Icons.code), label: 'NOTEBOOK', onPressed: () {}),
    Tool(icon: const Icon(Icons.merge), label: 'GIT', onPressed: () {}),
    Tool(icon: const Icon(Icons.network_ping), label: 'HTTP', onPressed: () {}),
    Tool(icon: const Icon(Icons.branding_watermark), label: 'PROJECT', onPressed: () {}),
    Tool(icon: const Icon(Icons.settings), label: 'SETTINGS', onPressed: () {
      Get.toNamed(AppRouter.homePageRoute);
    }),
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
          HomePage(),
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
                // SizedBox(height: Device.margin(context)),
                // FilledButton(
                //     onPressed: () {
                //       setState(() {
                //         _isDockCollapsed = false;
                //       });
                //     },
                //     child: const Text('HOME'))
              ],
            ),
          )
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
          tool.onPressed();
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
