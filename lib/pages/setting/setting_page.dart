import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' show join;

import '../../config/constants.dart';
import '../../layout/device.dart';
import '../../utilities/helper.dart';
import '../../widgets/login.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            _card(
                title: 'My Account',
                child: Login(
                  alignment: Alignment.topLeft,
                )),
            SizedBox(height: Device.margin(context)),
            _card(
                title: 'Export',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Export all the hosts and credentials to share with your team.'),
                    SizedBox(height: Device.margin(context)),
                    ElevatedButton(
                        onPressed: () async {
                          final result = await FilePicker.platform.getDirectoryPath();
                          if (result != null) {
                            final databasePath = await Helper.getDatabasePath();
                            final file = File(databasePath);
                            final exportFileName = join(result, '${kAppName.toLowerCase()}.${kOrgName.toLowerCase()}');
                            await file.copy(exportFileName);
                            Get.snackbar('Exported successfully.', exportFileName, snackPosition: SnackPosition.BOTTOM);
                          }
                        },
                        child: const Text('Export')),
                  ],
                )),
            SizedBox(height: Device.margin(context)),
            _card(
                title: 'Import',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Import all the hosts and credentials.'),
                    SizedBox(height: Device.margin(context)),
                    ElevatedButton(
                        onPressed: () async {
                          final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['melon']);
                          if (result != null) {
                            final file = File(result.files.single.path!);
                            final databasePath = await Helper.getDatabasePath();
                            await file.copy(databasePath);
                            Get.snackbar('Imported successfully.', file.path, snackPosition: SnackPosition.BOTTOM);
                          }
                        },
                        child: const Text('Import')),
                  ],
                ))
          ],
        ),
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: Device.margin(context)),
            child
          ],
        ),
      ),
    );
  }
}
