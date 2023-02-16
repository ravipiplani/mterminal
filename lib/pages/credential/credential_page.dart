import 'package:connect/pages/credential/add_credential.dart';
import 'package:connect/services/credential_service.dart';
import 'package:flutter/material.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';

import '../../layout/device.dart';
import '../../models/credential.dart';
import '../../widgets/action_tile.dart';

class CredentialPage extends StatefulWidget {
  const CredentialPage({super.key});

  @override
  State<CredentialPage> createState() => _CredentialPageState();
}

class _CredentialPageState extends State<CredentialPage> {
  late Future<List<Credential>> _futureCredentials;

  @override
  void initState() {
    super.initState();
    _futureCredentials = _getCredentials();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: FutureBuilder<List<Credential>>(
            future: _futureCredentials,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.connectionState == ConnectionState.done && (!snapshot.hasData || snapshot.data!.isEmpty)) {
                return const Center(child: Text('No credentials found.'));
              }
              return Wrap(
                children: snapshot.data!
                    .map((credential) => Container(
                          width: 360,
                          margin: EdgeInsets.only(right: Device.margin(context), bottom: Device.margin(context)),
                          child: ActionTile(
                              title: credential.name,
                              subTitle: credential.type == CredentialType.pemKey ? 'RSA' : 'USERNAME/PASSWORD',
                              leading: CircleAvatar(child: Text(credential.name[0].toUpperCase())),
                              trailingIcon: Icons.edit,
                              onTap: () {
                                showModalSideSheet(
                                    context: context,
                                    withCloseControll: false,
                                    body: AddCredential(
                                      credential: credential,
                                      callback: _refresh,
                                    ));
                              }),
                        ))
                    .toList(),
              );
            }),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalSideSheet(context: context, withCloseControll: false, body: AddCredential(callback: _refresh));
        },
        label: const Text('Add Credential'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Future<List<Credential>> _getCredentials() async {
    final credentialService = CredentialService();
    final credentials = await credentialService.get();
    return credentials;
  }

  void _refresh() {
    setState(() {
      _futureCredentials = _getCredentials();
    });
  }
}
