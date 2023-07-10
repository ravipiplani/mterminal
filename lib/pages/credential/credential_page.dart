import 'dart:convert';
import 'dart:io';

import 'package:encrypt/encrypt.dart' as crypto;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:path/path.dart' as path;

import '../../config/constants.dart';
import '../../config/images.dart';
import '../../layout/device.dart';
import '../../models/credential.dart';
import '../../services/credential_service.dart';
import '../../utilities/encryption.dart';
import '../../widgets/action_tile.dart';
import '../../widgets/title_card.dart';
import 'add_credential.dart';

class CredentialPage extends StatefulWidget {
  const CredentialPage({super.key});

  @override
  State<CredentialPage> createState() => _CredentialPageState();
}

class _CredentialPageState extends State<CredentialPage> {
  late Future<List<Credential>> _futureCredentials;
  late List<Credential> _crdentials = [];
  final credentialService = CredentialService();

  @override
  void initState() {
    _futureCredentials = _getCredentials();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Credential>>(
          future: _futureCredentials,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.connectionState == ConnectionState.done && (!snapshot.hasData || snapshot.data!.isEmpty)) {
              return Center(
                  child: Image(
                image: const AssetImage(Images.secureFiles),
                width: Device.grid(context) * (Device.isDesktop(context) ? 2 : 4),
              ));
            }
            _crdentials = snapshot.data!;
            return Padding(
              padding: EdgeInsets.all(Device.margin(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _manageCredentials,
                  SizedBox(height: Device.margin(context)),
                  SingleChildScrollView(
                    child: Wrap(
                      children: _crdentials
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
                                          width: Device.isMobile(context) ? Device.width(context) : null,
                                          barrierDismissible: true,
                                          body: AddCredential(
                                            credential: credential,
                                            callback: _refresh,
                                          ));
                                    }),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            );
          }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalSideSheet(
              context: context,
              withCloseControll: false,
              width: Device.isMobile(context) ? Device.width(context) : null,
              barrierDismissible: true,
              body: AddCredential(callback: _refresh));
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

  Widget get _manageCredentials {
    return TitleCard(
        title: 'Export/Import Credentials',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                  text:
                      'As a security measure, your credentials are saved on your device and are never sent to our servers.\nIf you wish to share it with your team, you can ',
                  children: [
                    TextSpan(
                        mouseCursor: SystemMouseCursors.click,
                        text: 'Secure Share',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                    const TextSpan(text: ' or Export/Import credentials.'),
                  ],
                  style: Theme.of(context).textTheme.bodyLarge),
            ),
            SizedBox(height: Device.margin(context)),
            FilledButton.icon(onPressed: _secureShare, icon: const Icon(Icons.security), label: const Text('Secure Share')),
            Text(
              'Encrypted time-bound sharing',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: Device.margin(context)),
            Row(
              children: [
                TextButton.icon(
                    onPressed: () async {
                      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: [kAppName.toLowerCase()]);
                      if (result != null) {
                        final file = File(result.files.single.path!);
                        final content = await file.readAsString();
                        final credentials = jsonDecode(content);
                        for (final credential in credentials) {
                          final data = jsonDecode(credential);
                          data.remove('id');
                          await credentialService.insert(details: data);
                        }
                        Get.showSnackbar(const GetSnackBar(
                          message: 'Imported successfully.',
                          icon: Icon(
                            Icons.done,
                            color: Colors.green,
                          ),
                          duration: Duration(seconds: 5),
                        ));
                      }
                    },
                    icon: const Icon(Icons.upload),
                    label: const Text('Import Credentials')),
                const Spacer(),
                FilledButton.tonal(
                    onPressed: () async {
                      final result = await FilePicker.platform.getDirectoryPath();
                      if (result != null) {
                        final credentials = await credentialService.get();
                        final exportFileName = path.join(result, 'credentials.${kAppName.toLowerCase()}');
                        final file = await File(exportFileName).create(exclusive: false);
                        var content = [];
                        for (final credential in credentials) {
                          content.add(jsonEncode(credential.toJson()));
                        }
                        file.writeAsString(jsonEncode(content), mode: FileMode.write);
                        Get.showSnackbar(const GetSnackBar(
                          message: 'Exported successfully.',
                          icon: Icon(
                            Icons.done,
                            color: Colors.green,
                          ),
                          duration: Duration(seconds: 5),
                        ));
                      }
                    },
                    child: const Text('Export')),
              ],
            ),
          ],
        ));
  }

  void _secureShare() {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            icon: const Icon(Icons.security),
            title: const Text('Secure Share your Credentials'),
            content: SizedBox(
              width: Device.isDesktop(context) ? Device.grid(context) * 4 : null,
              child: FormBuilder(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Securely share your credentials using the below settings.'),
                    SizedBox(height: Device.margin(context)),
                    FormBuilderDropdown(
                        name: 'expiry_duration',
                        decoration:
                            const InputDecoration(label: Text('Expiry Time'), helperText: 'Credential sharing will be disabled after the specified time.'),
                        items: const [
                          DropdownMenuItem(value: 5, child: Text('5 Minutes')),
                          DropdownMenuItem(value: 10, child: Text('10 Minutes')),
                          DropdownMenuItem(value: 30, child: Text('30 Minutes')),
                        ]),
                    SizedBox(height: Device.margin(context)),
                    const Text(
                        'By default, all your credentials will be encrypted using your account password. Alternatively, you can specify a new temporary password for encryption.'),
                    SizedBox(height: Device.margin(context)),
                    FormBuilderCheckbox(name: 'name', title: const Text('Provide a temporary encryption password')),
                    FormBuilderTextField(
                        name: 'name',
                        decoration: const InputDecoration(
                            label: Text('Encryption Password'), helperText: 'Ensure that you share this password with your team offline.'))
                  ],
                ),
              ),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              FilledButton(
                  onPressed: () {
                    final credentialsData = [];
                    for (final credential in _crdentials) {
                      credentialsData.add(credential.toJson());
                    }
                    final data = jsonEncode(credentialsData);
                    final k = 'abcdefgh'.padLeft(16, 'O');
                    print(k);
                    final enc = Encryption(encryptionKey: k, vector: '12345678');
                    final encryptedData = enc.encryption(data);
                    print(encryptedData);
                    // final d = decrypt('abcdefghijklmnop', crypto.Encrypted(base64.bytes));
                    // print(d);
                  },
                  child: const Text('Secure Share'))
            ],
          );
        });
  }
}
