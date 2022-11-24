import 'package:flutter/material.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:terminal/layout/device.dart';

import '../identity/add_identity.dart';

class AddHost extends StatefulWidget {
  const AddHost({super.key});

  @override
  State<AddHost> createState() => _AddHostState();
}

class _AddHostState extends State<AddHost> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Host'),
        centerTitle: false,
        actions: [const Icon(Icons.computer), SizedBox(width: Device.margin(context))],
      ),
      body: _body,
      persistentFooterButtons: [
        Row(
          children: [
            Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('Add'))),
          ],
        )
      ],
    );
  }

  Widget get _body => Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              decoration: const InputDecoration(label: Text('Name')),
            ),
            SizedBox(height: Device.margin(context)),
            TextFormField(
              decoration: const InputDecoration(label: Text('Address')),
            ),
            SizedBox(height: Device.margin(context)),
            TextFormField(
              initialValue: '22',
              decoration: const InputDecoration(label: Text('Port')),
            ),
            SizedBox(height: Device.margin(context)),
            DropdownButton( items: const [DropdownMenuItem(child: Text('dev'))], onChanged: (value) {}),
            TextButton(
                onPressed: () {
                  showModalSideSheet(context: context, withCloseControll: false, body: const AddIdentity());
                },
                child: const Text('Select Identity'))
          ],
        ),
      );
}
