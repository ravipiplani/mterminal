import 'dart:io';

import 'package:connect/app_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' show join;
import 'package:provider/provider.dart';

import '../../config/constants.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../reactive/providers/app_provider.dart';
import '../../utilities/helper.dart';
import '../../widgets/login.dart';
import '../../widgets/pricing_card.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  late AppProvider _watchAppProvider;

  @override
  Widget build(BuildContext context) {
    _watchAppProvider = context.watch<AppProvider>();
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            if (_watchAppProvider.isLoggedIn)
              _card(title: 'Ravi Piplani', child: _watchAppProvider.isLicenseActive ? _licenseAvailableView : _getALicenseView)
            else
              _card(
                  title: 'My Account',
                  child: const Login(
                    alignment: Alignment.topLeft,
                  )),
            SizedBox(height: Device.margin(context)),
            _exportCard,
            SizedBox(height: Device.margin(context)),
            _importCard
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

  Widget get _exportCard => _card(
      title: 'Export',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Export all the hosts and credentials to share with your team.'),
          SizedBox(height: Device.margin(context)),
          FilledButton.tonal(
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
      ));

  Widget get _importCard => _card(
      title: 'Import',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Import all the hosts and credentials.'),
          SizedBox(height: Device.margin(context)),
          FilledButton.tonal(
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
      ));

  Widget get _getALicenseView => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ActionChip(
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      content: PricingCard(
                          planName: 'Light',
                          planCostDisplay: 'Free',
                          helpText1: 'forever',
                          helpText2: 'for engineers',
                          buttonText: 'Active',
                          onPressed: () {},
                          description: 'For engineers who need a reliable tool that covers all the needs and does not get in the way',
                          features: kLightPlanFeatures),
                      actions: [
                        TextButton(
                            onPressed: Get.back,
                            child: const Text('OK'))
                      ],
                    );
                  });
            },
            label: const Text('Light'),
          ),
          SizedBox(height: Device.margin(context)),
          Row(
            children: [
              FilledButton(
                  onPressed: () {
                    Get.toNamed(AppRouter.pricingPageRoute);
                  },
                  child: const Text('Get a License')),
              const Spacer(),
              OutlinedButton(onPressed: () async {
                await Helper.logOut();
                Get.offAllNamed(AppRouter.homePageRoute);
              }, child: const Text('Log Out'))
            ],
          ),
        ],
      );

  Widget get _licenseAvailableView => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Chip(
            label: Text('Professional license active till ${DateFormat(Keys.dMMMy).format(_watchAppProvider.planEndDate)}'),
          ),
          SizedBox(
            height: Device.margin(context),
          ),
          ListView(
            shrinkWrap: true,
            children: const [
              ExpansionTile(
                leading: Icon(Icons.device_hub),
                title: Text('Registered Devices'),
                subtitle: Text('1 of 2 registered'),
                expandedAlignment: Alignment.topLeft,
                children: [
                  ListTile(
                    title: Text('Macbook Pro'),
                    subtitle: Text('Last used on April 4, 2022'),
                  ),
                  ListTile(
                    title: Text('OnePlus Nord'),
                    subtitle: Text('Last used on April 1, 2022'),
                  )
                ],
              ),
              ExpansionTile(
                leading: Icon(Icons.receipt),
                title: Text('Invoices'),
                subtitle: Text('View your invoices here'),
                expandedAlignment: Alignment.topLeft,
                children: [
                  ListTile(
                    title: Text('Macbook Pro'),
                    subtitle: Text('Last used on April 4, 2022'),
                  ),
                  ListTile(
                    title: Text('OnePlus Nord'),
                    subtitle: Text('Last used on April 1, 2022'),
                  )
                ],
              ),
            ],
          ),
        ],
      );
}
