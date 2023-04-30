import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pty/flutter_pty.dart';
import 'package:xterm/xterm.dart';

import '../layout/device.dart';

class BasicExample extends StatefulWidget {
  const BasicExample({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _BasicExampleState createState() => _BasicExampleState();
}

class _BasicExampleState extends State<BasicExample> {
  final terminal = Terminal(
    maxLines: 10000,
  );

  final terminalController = TerminalController();

  late final Pty pty;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.endOfFrame.then(
      (_) {
        if (mounted) {
          _startPty();
        }
      },
    );
  }

  void _startPty() {
    pty = Pty.start(shell, columns: terminal.viewWidth, rows: terminal.viewHeight, arguments: []);

    pty.output.cast<List<int>>().transform(const Utf8Decoder()).listen(terminal.write);

    pty.exitCode.then((code) {
      terminal.write('the process exited with exit code $code');
    });

    terminal.onOutput = (data) {
      pty.write(const Utf8Encoder().convert(data));
    };

    pty.write(const Utf8Encoder().convert('ssh -i /Users/ravipiplani/Downloads/progcap-prod-keypair.pem ubuntu@10.0.3.32\n'));

    terminal.onResize = (w, h, pw, ph) {
      pty.resize(h, w);
    };
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: NavigationRail(
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.grey.shade100,
              useIndicator: true,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.home), label: Text('Home')),
                NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Settings'))
              ],
              selectedIndex: 0,
              onDestinationSelected: (index) {}),
        ),
        Expanded(
          flex: 4,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: TerminalView(
              terminal,
              controller: terminalController,
              autofocus: true,
              padding: EdgeInsets.all(Device.margin(context)),
              onSecondaryTapDown: (details, offset) async {
                final selection = terminalController.selection;
                if (selection != null) {
                  final text = terminal.buffer.getText(selection);
                  terminalController.clearSelection();
                  await Clipboard.setData(ClipboardData(text: text));
                } else {
                  final data = await Clipboard.getData('text/plain');
                  final text = data?.text;
                  if (text != null) {
                    terminal.paste(text);
                  }
                }
              },
            ),
          ),
        )
      ],
    );
  }
}

String get shell {
  if (Platform.isMacOS || Platform.isLinux) {
    return Platform.environment['SHELL'] ?? 'bash';
  }

  if (Platform.isWindows) {
    return 'cmd.exe';
  }

  return 'sh';
}
