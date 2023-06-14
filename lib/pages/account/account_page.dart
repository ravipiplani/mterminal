import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' show join;
import 'package:provider/provider.dart';

import '../../app_router.dart';
import '../../config/constants.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../reactive/providers/app_provider.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/helper.dart';
import '../../widgets/pricing_card.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late AppProvider _watchAppProvider;

  @override
  Widget build(BuildContext context) {
    _watchAppProvider = context.watch<AppProvider>();
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            if (_watchAppProvider.isLoggedIn) ...[
              _card(title: 'Ravi Piplani', child: _licenseView),
              SizedBox(height: Device.margin(context)),
              _card(
                  title: 'Account',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(child: Text('T')),
                        title: const Text('testuser1@mterminal.app'),
                        trailing: FilledButton.tonal(onPressed: () {}, child: const Text('Change')),
                      ),
                      TextButton(onPressed: () {}, child: const Text('Change Password'))
                    ],
                  )),
              SizedBox(height: Device.margin(context)),
              _card(
                  title: 'Devices',
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      Card(
                        child: ListTile(
                          title: const Text('Macbook Pro'),
                          subtitle: const Text('Last used on April 4, 2022'),
                          trailing: TextButton(onPressed: () {}, child: const Text('Log Out')),
                        ),
                      ),
                      SizedBox(height: Device.margin(context)),
                      Card(
                        child: ListTile(
                          title: const Text('OnePlus Nord'),
                          subtitle: const Text('Last used on April 1, 2022'),
                          trailing: TextButton(onPressed: () {}, child: const Text('Log Out')),
                        ),
                      )
                    ],
                  ))
            ] else
              _card(
                  title: 'My Account',
                  child: ElevatedButton(
                    onPressed: () {
                      Get.toNamed(AppRouter.authLoginPageRoute);
                    },
                    child: const Text('Login'),
                  )),
            if (!kIsWeb) ...[SizedBox(height: Device.margin(context)), _exportCard, SizedBox(height: Device.margin(context)), _importCard]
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

  Widget get _licenseView {
    final license = GetMterminal.activeLicense();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ActionChip(
              onPressed: () {
                showDialog(
                    context: context,
                    builder: (context) {
                      return Dialog(
                          child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PricingCard(
                              showPrice: false,
                              planName: license.subscriptionPlan.name,
                              planCostDisplay: license.subscriptionPlan.planCostDisplay,
                              helpText1: license.subscriptionPlan.helpText1,
                              helpText2: license.subscriptionPlan.helpText2,
                              buttonText: 'Active',
                              description: license.subscriptionPlan.description,
                              features: license.subscriptionPlan.features),
                          Padding(
                            padding: EdgeInsets.only(bottom: Device.margin(context) * 2),
                            child: FilledButton(onPressed: Get.back, child: const Text('OK')),
                          )
                        ],
                      ));
                    });
              },
              label: Text(license.subscriptionPlan.name),
            ),
            const Spacer(),
            FilledButton.tonal(
                onPressed: () async {
                  await Helper.logOut();
                  Get.offAllNamed(AppRouter.homePageRoute);
                },
                child: const Text('Log Out'))
          ],
        ),
        SizedBox(height: Device.margin(context)),
        if (license.subscriptionPlan.costPerMonth == 0)
          FilledButton(
              onPressed: () {
                Get.toNamed(AppRouter.pricingPageRoute);
              },
              child: const Text('Upgrade'))
        else
          Text('Plan expires on ${DateFormat(Keys.ddMMMMy).format(license.endDate)}'),
        // SizedBox(height: Device.margin(context)),
        // ListView(
        //   shrinkWrap: true,
        //   children: const [
        //     ExpansionTile(
        //       leading: Icon(Icons.device_hub),
        //       title: Text('Registered Devices'),
        //       subtitle: Text('1 of 2 registered'),
        //       expandedAlignment: Alignment.topLeft,
        //       children: [
        //         ListTile(
        //           title: Text('Macbook Pro'),
        //           subtitle: Text('Last used on April 4, 2022'),
        //         ),
        //         ListTile(
        //           title: Text('OnePlus Nord'),
        //           subtitle: Text('Last used on April 1, 2022'),
        //         )
        //       ],
        //     ),
        //     ExpansionTile(
        //       leading: Icon(Icons.receipt),
        //       title: Text('Invoices'),
        //       subtitle: Text('View your invoices here'),
        //       expandedAlignment: Alignment.topLeft,
        //       children: [
        //         ListTile(
        //           title: Text('Macbook Pro'),
        //           subtitle: Text('Last used on April 4, 2022'),
        //         ),
        //         ListTile(
        //           title: Text('OnePlus Nord'),
        //           subtitle: Text('Last used on April 1, 2022'),
        //         )
        //       ],
        //     ),
        //   ],
        // ),
      ],
    );
  }
}
