import 'package:flutter/material.dart';

import '../../layout/device.dart';
import '../../widgets/logo.dart';
import 'login.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.signUp = false});

  final bool signUp;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Logo(),
          SizedBox(height: Device.margin(context)),
          Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(Device.margin(context) * 2),
                child: Login(signUp: widget.signUp),
              )),
        ],
      )),
    );
  }
}
