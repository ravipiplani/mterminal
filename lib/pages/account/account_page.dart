import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:path/path.dart' show join;

import '../../app_router.dart';
import '../../config/constants.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/app_device.dart';
import '../../models/user.dart';
import '../../reactive/blocs/app_device/app_device_bloc.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/helper.dart';
import '../../widgets/obscure_visibility_icon.dart';
import '../../widgets/pricing_card.dart';
import '../../widgets/title_card.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late User _user;

  @override
  void initState() {
    _user = GetMterminal.user();
    BlocProvider.of<AppDeviceBloc>(context).add(GetAppDevicesEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(
        children: [
          TitleCard(title: 'Ravi Piplani', child: _licenseView),
          SizedBox(height: Device.margin(context)),
          TitleCard(
              title: 'Account',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(child: Text(_user.email.substring(0, 1).toUpperCase())),
                    title: Text(_user.email),
                    trailing: FilledButton.tonal(onPressed: () {}, child: const Text('Change')),
                  ),
                  TextButton(onPressed: _changePassword, child: const Text('Change Password'))
                ],
              )),
          SizedBox(height: Device.margin(context)),
          TitleCard(
              title: 'Devices',
              child: BlocBuilder<AppDeviceBloc, AppDeviceState>(builder: (context, state) {
                final devices = <AppDevice>[];
                if (state is AppDevicesRetrievedState) {
                  devices.addAll(state.appDevices);
                }
                return ListView(
                    shrinkWrap: true,
                    children: devices
                        .map((device) => Card(
                              child: ListTile(
                                title: Text(device.name),
                                subtitle: Text('Last used on ${DateFormat(Keys.ddMMMMyHma).format(device.lastActiveAt.toLocal())}'),
                                trailing: TextButton(onPressed: () {}, child: const Text('Log Out')),
                              ),
                            ))
                        .toList());
              })),
          if (!kIsWeb) ...[SizedBox(height: Device.margin(context)), _exportCard, SizedBox(height: Device.margin(context)), _importCard]
        ],
      ),
    );
  }

  Widget get _exportCard => TitleCard(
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

  Widget get _importCard => TitleCard(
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
      ],
    );
  }

  void _changePassword() {
    bool obscureOldPassword = true;
    bool obscurePassword = true;
    bool obscurePassword2 = true;
    final changePasswordKey = GlobalKey<FormBuilderState>();
    showModalSideSheet(
        context: context,
        withCloseControll: false,
        body: Scaffold(
          appBar: AppBar(
            title: const Text('Change Password'),
            centerTitle: false,
            actions: [const Icon(Icons.password), SizedBox(width: Device.margin(context))],
          ),
          body: StatefulBuilder(builder: (context, setStateChangePassword) {
            return Container(
              padding: EdgeInsets.all(Device.margin(context)),
              child: FormBuilder(
                key: changePasswordKey,
                child: Column(
                  children: [
                    FormBuilderTextField(
                      name: Keys.oldPassword,
                      obscureText: obscureOldPassword,
                      obscuringCharacter: '*',
                      decoration: InputDecoration(
                          label: const Text('CURRENT PASSWORD'),
                          suffixIcon: ObscureVisibilityIcon(
                            isObscure: obscureOldPassword,
                            onPressed: () {
                              setStateChangePassword(() {
                                obscureOldPassword = !obscureOldPassword;
                              });
                            },
                          )),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.minLength(12),
                        FormBuilderValidators.maxLength(18),
                      ]),
                    ),
                    SizedBox(height: Device.margin(context)),
                    FormBuilderTextField(
                      name: Keys.password,
                      obscureText: obscurePassword,
                      obscuringCharacter: '*',
                      decoration: InputDecoration(
                          label: const Text('NEW PASSWORD'),
                          suffixIcon: ObscureVisibilityIcon(
                            isObscure: obscurePassword,
                            onPressed: () {
                              setStateChangePassword(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          )),
                      validator: FormBuilderValidators.compose(
                          [FormBuilderValidators.required(), FormBuilderValidators.minLength(12), FormBuilderValidators.maxLength(18)]),
                    ),
                    SizedBox(height: Device.margin(context)),
                    FormBuilderTextField(
                      name: Keys.password2,
                      obscureText: obscurePassword2,
                      obscuringCharacter: '*',
                      decoration: InputDecoration(
                          label: const Text('CONFIRM PASSWORD'),
                          suffixIcon: ObscureVisibilityIcon(
                            isObscure: obscurePassword2,
                            onPressed: () {
                              setStateChangePassword(() {
                                obscurePassword2 = !obscurePassword2;
                              });
                            },
                          )),
                      validator: FormBuilderValidators.compose(
                          [FormBuilderValidators.required(), FormBuilderValidators.minLength(12), FormBuilderValidators.maxLength(18)]),
                    )
                  ],
                ),
              ),
            );
          }),
          persistentFooterAlignment: AlignmentDirectional.center,
          persistentFooterButtons: [
            TextButton(
                onPressed: () {
                  if (changePasswordKey.currentState!.saveAndValidate()) {}
                },
                child: const Text('UPDATE PASSWORD'))
          ],
        ));
  }
}
