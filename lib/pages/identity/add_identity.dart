import 'package:flutter/material.dart';
import 'package:terminal/layout/device.dart';

class AddIdentity extends StatefulWidget {
  const AddIdentity({super.key});

  @override
  State<AddIdentity> createState() => _AddIdentityState();
}

class _AddIdentityState extends State<AddIdentity> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Identity'),
          centerTitle: false,
          actions: [
            const Icon(Icons.key),
            SizedBox(width: Device.margin(context))
          ],
          bottom: const TabBar(
            tabs: [
              Text('Key'),
              Text('Credentials')
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _addKey,
            _addCredentials,
          ],
        ),
        persistentFooterButtons: [
          Row(
            children: [
              Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('Add'))),
            ],
          )
        ],
      ),
    );
  }

  Widget get _addKey => Container(
    padding: EdgeInsets.all(Device.margin(context)),
    child: Column(
      children: [
        TextFormField(
          decoration: const InputDecoration(
            label: Text('Name')
          ),
        ),
        SizedBox(height: Device.margin(context)),
        TextFormField(
          maxLines: 6,
          decoration: const InputDecoration(
              label: Text('Private Key')
          ),
        ),
        SizedBox(height: Device.margin(context)),
        TextFormField(
          maxLines: 6,
          decoration: const InputDecoration(
              label: Text('Public Key')
          ),
        ),
        SizedBox(height: Device.margin(context)),
        TextFormField(
          maxLines: 6,
          decoration: const InputDecoration(
              label: Text('Certificate')
          ),
        )
      ],
    ),
  );

  Widget get _addCredentials => Container(
    padding: EdgeInsets.all(Device.margin(context)),
    child: Column(
      children: [
        TextFormField(
          decoration: const InputDecoration(
              label: Text('Name')
          ),
        ),
        SizedBox(height: Device.margin(context)),
        TextFormField(
          decoration: const InputDecoration(
              label: Text('Username')
          ),
        ),
        SizedBox(height: Device.margin(context)),
        TextFormField(
          obscureText: true,
          decoration: const InputDecoration(
              label: Text('Password')
          ),
        ),
      ],
    ),
  );
}
