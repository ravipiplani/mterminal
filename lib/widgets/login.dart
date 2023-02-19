import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

import '../layout/device.dart';

class Login extends StatefulWidget {
  const Login({super.key, this.alignment = Alignment.center});

  final AlignmentGeometry alignment;

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.login),
      title: const Text('Log In'),
      alignment: widget.alignment,
      content: SizedBox(
        width: Device.isDesktop(context) ? Device.width(context) / 3 : Device.width(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FormBuilderTextField(name: 'email', decoration: const InputDecoration(label: Text('EMAIL'))),
            SizedBox(height: Device.margin(context)),
            FormBuilderTextField(name: 'password', decoration: const InputDecoration(label: Text('PASSWORD'))),
          ],
        ),
      ),
      actions: [TextButton(onPressed: Get.back, child: const Text('CANCEL')), ElevatedButton(onPressed: () {}, child: const Text('CONTINUE'))],
    );
  }
}
