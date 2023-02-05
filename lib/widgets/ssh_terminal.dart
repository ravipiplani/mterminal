import 'dart:convert';
import 'dart:io';

import 'package:dartssh2/dartssh2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xterm/xterm.dart';

import '../layout/device.dart';
import '../models/host.dart';

enum SSHConnectionState { connecting, connected, disconnected, failed }

class SSHTerminal extends StatefulWidget {
  const SSHTerminal({super.key, required this.host, required this.onExit});

  final Host host;
  final Function(int) onExit;

  @override
  State<SSHTerminal> createState() => _SSHTerminalState();
}

class _SSHTerminalState extends State<SSHTerminal> with AutomaticKeepAliveClientMixin<SSHTerminal> {
  late final terminal = Terminal();
  final _terminalController = TerminalController();
  late SSHConnectionState _connectionState;
  late SocketException _socketException;

  @override
  void initState() {
    super.initState();
    _connectionState = SSHConnectionState.connecting;
    _initTerminal();
  }

  Future<void> _initTerminal() async {
    final pemIdentity = SSHKeyPair.fromPem(widget.host.credential.privateKey!);

    try {
      final client = SSHClient(await SSHSocket.connect(widget.host.address, widget.host.port), username: widget.host.username, identities: pemIdentity);
      final session = await client.shell(
        pty: SSHPtyConfig(
          width: terminal.viewWidth,
          height: terminal.viewHeight,
        ),
      );

      session.done.whenComplete(() {
        final key = widget.key as ValueKey<int>;
        widget.onExit(key.value);
      });

      terminal.buffer.clear();
      terminal.buffer.setCursor(0, 0);

      terminal.onResize = (width, height, pixelWidth, pixelHeight) {
        session.resizeTerminal(width, height, pixelWidth, pixelHeight);
      };

      terminal.onOutput = (data) {
        session.write(utf8.encode(data) as Uint8List);
      };

      session.stdout.cast<List<int>>().transform(const Utf8Decoder()).listen(terminal.write);

      session.stderr.cast<List<int>>().transform(const Utf8Decoder()).listen(terminal.write);

      setState(() {
        _connectionState = SSHConnectionState.connected;
      });
    } on SocketException catch (e) {
      _socketException = e;
      setState(() {
        _connectionState = SSHConnectionState.failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      body: _body,
    );
  }

  @override
  bool get wantKeepAlive => true;

  Widget get _body {
    if (_connectionState == SSHConnectionState.connecting) {
      return _inProgressIndicator;
    } else if (_connectionState == SSHConnectionState.failed) {
      final errorCode = _socketException.osError?.errorCode;
      var message = "Failed to connect.";
      if (errorCode == 51) {
        message = 'Please check your internet connection.';
      }
      return Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.close,
            color: Colors.red,
          ),
          Text(message),
        ],
      ));
    } else {
      return _terminalView;
    }
  }

  Widget get _inProgressIndicator => const Center(child: CircularProgressIndicator());

  Widget get _terminalView => TerminalView(
        terminal,
        controller: _terminalController,
        autofocus: true,
        theme: TerminalThemes.whiteOnBlack,
        padding: EdgeInsets.all(Device.margin(context) / 2),
        onSecondaryTapDown: (details, offset) async {
          final selection = _terminalController.selection;
          if (selection != null) {
            final text = terminal.buffer.getText(selection);
            _terminalController.clearSelection();
            await Clipboard.setData(ClipboardData(text: text));
          } else {
            final data = await Clipboard.getData('text/plain');
            final text = data?.text;
            if (text != null) {
              terminal.paste(text);
            }
          }
        },
      );
}
