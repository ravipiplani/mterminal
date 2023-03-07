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
  bool _showSignupForm = false;

  @override
  Widget build(BuildContext context) {
    return _showSignupForm ? _signupForm : _loginForm;
  }

  Widget get _loginForm => AlertDialog(
        icon: const Icon(Icons.login),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Log In'),
            FilledButton.tonal(
                onPressed: () {
                  setState(() {
                    _showSignupForm = true;
                  });
                },
                child: const Text('SIGN UP')),
          ],
        ),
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

  Widget get _signupForm => AlertDialog(
        icon: const Icon(Icons.person_add),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Sign Up'),
            FilledButton.tonal(
                onPressed: () {
                  setState(() {
                    _showSignupForm = false;
                  });
                },
                child: const Text('LOG IN')),
          ],
        ),
        alignment: widget.alignment,
        content: SizedBox(
          width: Device.isDesktop(context) ? Device.width(context) / 3 : Device.width(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FormBuilderTextField(name: 'email', decoration: const InputDecoration(label: Text('EMAIL'))),
              SizedBox(height: Device.margin(context)),
              FormBuilderTextField(name: 'password', decoration: const InputDecoration(label: Text('PASSWORD'))),
              SizedBox(height: Device.margin(context)),
              FormBuilderTextField(name: 'confirm_password', decoration: const InputDecoration(label: Text('CONFIRM PASSWORD'))),
            ],
          ),
        ),
        actions: [TextButton(onPressed: Get.back, child: const Text('CANCEL')), ElevatedButton(onPressed: () {}, child: const Text('CONTINUE'))],
      );
}
