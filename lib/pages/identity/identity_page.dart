import 'package:flutter/material.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:terminal/pages/identity/add_identity.dart';

import '../../layout/device.dart';
import '../../widgets/action_tile.dart';

class IdentityPage extends StatefulWidget {
  const IdentityPage({super.key});

  @override
  State<IdentityPage> createState() => _IdentityPageState();
}

class _IdentityPageState extends State<IdentityPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            ActionTile(
                title: 'prod-keypair',
                subTitle: 'RSA',
                leading: CircleAvatar(backgroundColor: Theme.of(context).primaryColor, child: const Text('P')),
                trailingIcon: Icons.edit,
                onDoubleTap: () {})
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalSideSheet(context: context, withCloseControll: false, body: const AddIdentity());
        },
        label: const Text('Add Identity'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
