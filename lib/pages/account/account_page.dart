import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:path/path.dart' show join;

import '../../app_router.dart';
import '../../config/constants.dart';
import '../../config/endpoint.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/app_device.dart';
import '../../models/license.dart';
import '../../models/user.dart';
import '../../reactive/blocs/app_device/app_device_bloc.dart';
import '../../reactive/blocs/authentication/authentication_bloc.dart';
import '../../reactive/blocs/user/user_bloc.dart';
import '../../reactive/providers/app_provider.dart';
import '../../services/credential_service.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/helper.dart';
import '../../utilities/mterminal_sync.dart';
import '../../utilities/preferences.dart';
import '../../widgets/button_loader.dart';
import '../../widgets/pricing_card.dart';
import '../../widgets/title_card.dart';
import 'change_email.dart';
import 'change_password.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  User? _user;
  late AppProvider _watchAppProvider;
  late License _license;

  @override
  void initState() {
    try {
      _user = GetMterminal.user();
      _license = GetMterminal.activeLicense();
      BlocProvider.of<AppDeviceBloc>(context).add(GetAppDevicesEvent());
    } on Exception {
      _user = null;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _watchAppProvider = context.watch<AppProvider>();
    if (!_watchAppProvider.isLoggedIn) {
      return Center(
        child: FilledButton(
          onPressed: () {
            Get.toNamed(AppRouter.authLoginPageRoute);
          },
          child: const Text('Get Started'),
        ),
      );
    }
    return Container(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(
        children: [
          TitleCard(title: '${_user!.firstName} ${_user!.lastName}', child: _licenseView),
          SizedBox(height: Device.margin(context)),
          TitleCard(
              title: 'Account',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(child: Text(_user!.email.substring(0, 1).toUpperCase())),
                    title: Text(_user!.email),
                    trailing: SizedBox(width: Device.column(context), child: FilledButton.tonal(onPressed: _changeEmail, child: const Text('Change'))),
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
          if (!kIsWeb) ...[
            if (_license.subscriptionPlan.costPerMonth != 0) ...[SizedBox(height: Device.margin(context)), _syncCard],
            SizedBox(height: Device.margin(context)),
            _manageCredentials
          ]
        ],
      ),
    );
  }

  Widget get _syncCard => TitleCard(
      title: 'Sync',
      child: ValueListenableBuilder(
          valueListenable: MTerminalSync.syncInfo,
          builder: (context, syncInfo, child) {
            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        title: const Text('To seamlessly share the hosts with your team, sync your data with cloud.'),
                        subtitle: Text(syncInfo.status == SyncStatus.failed
                            ? 'Last sync failed.'
                            : syncInfo.status == SyncStatus.completed
                                ? 'Last synced on: ${DateFormat(Keys.ddMMMMyHmsa).format(syncInfo.lastSyncedOn!)}'
                                : 'Not synced yet'),
                        contentPadding: EdgeInsets.zero,
                      ),
                      SizedBox(height: Device.margin(context)),
                      FilledButton.tonal(
                          onPressed: syncInfo.status == SyncStatus.inProgress
                              ? null
                              : () {
                                  MTerminalSync.start;
                                },
                          child: Text(syncInfo.status == SyncStatus.inProgress ? 'Syncing...' : 'Sync Now')),
                    ],
                  ),
                ),
                if (syncInfo.status == SyncStatus.inProgress)
                  const Column(
                    children: [CircularProgressIndicator(), Text('Syncing...')],
                  )
                else
                  Icon(
                    Icons.sync,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  )
              ],
            );
          }));

  Widget get _manageCredentials {
    final _credentialService = CredentialService();
    return TitleCard(
      title: 'Export/Import Credentials',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('As a security measure, we do not save your credentials on our servers. You can share them with your team by exporting.'),
          SizedBox(height: Device.margin(context)),
          Row(
            children: [
              FilledButton.tonal(
                  onPressed: () async {
                    final result = await FilePicker.platform.getDirectoryPath();
                    if (result != null) {
                      final credentials = await _credentialService.get();
                      final exportFileName = join(result, 'credentials.${kAppName.toLowerCase()}');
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
                  child: const Text('Export Credentials')),
              const Spacer(),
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
                        await _credentialService.insert(details: data);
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
            ],
          ),
        ],
      ));
  }

  Widget get _licenseView {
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
                              planName: _license.subscriptionPlan.name,
                              planCostDisplay: _license.subscriptionPlan.planCostDisplay,
                              helpText1: _license.subscriptionPlan.helpText1,
                              helpText2: _license.subscriptionPlan.helpText2,
                              buttonText: 'Active',
                              description: _license.subscriptionPlan.description,
                              features: _license.subscriptionPlan.features),
                          Padding(
                            padding: EdgeInsets.only(bottom: Device.margin(context) * 2),
                            child: FilledButton(onPressed: Get.back, child: const Text('OK')),
                          )
                        ],
                      ));
                    });
              },
              label: Text(_license.subscriptionPlan.name),
            ),
            const Spacer(),
            BlocConsumer<AuthenticationBloc, AuthenticationState>(listener: (context, state) {
              if (state is LoggedOutState) {
                context.read<AppProvider>().selectedNavigationRailIndex = 0;
                Get.offAllNamed(AppRouter.homePageRoute);
              }
            }, builder: (context, state) {
              return ButtonLoader(
                isLoading: state is LoggingOutState,
                width: Device.column(context),
                child: FilledButton.tonal(
                    onPressed: state is LoggingOutState
                        ? null
                        : () async {
                            BlocProvider.of<AuthenticationBloc>(context).add(LogOutEvent());
                          },
                    child: const Text('Log Out')),
              );
            })
          ],
        ),
        SizedBox(height: Device.margin(context)),
        if (_license.subscriptionPlan.costPerMonth == 0)
          FilledButton(
              onPressed: () {
                if (kIsWeb) {
                  Get.toNamed(AppRouter.pricingPageRoute);
                } else {
                  _showPricingRedirectionDialog;
                  final uri = Uri.http(Endpoint.app, AppRouter.authAutoLoginPageRoute,
                      {Keys.refresh: Preferences.getString(Keys.refreshToken), Keys.redirectTo: AppRouter.pricingPageRoute});
                  Helper.openUrl(url: uri.toString());
                }
              },
              child: const Text('Upgrade'))
        else
          Text('Plan expires on ${DateFormat(Keys.ddMMMMy).format(_license.endDate)}'),
      ],
    );
  }

  void _changePassword() {
    showModalSideSheet(context: context, withCloseControll: false, body: ChangePassword(onSuccess: _onPasswordChanged));
  }

  void _onPasswordChanged() async {
    GetMterminal.snackBar(context, content: 'Password changed successfully. Please login again.');
    BlocProvider.of<AuthenticationBloc>(context).add(LogOutEvent());
  }

  void _changeEmail() {
    showModalSideSheet(context: context, withCloseControll: false, body: ChangeEmail(email: GetMterminal.user().email, onSuccess: _onEmailChanged));
  }

  void _onEmailChanged() async {
    GetMterminal.snackBar(context, content: 'Email changed successfully. Please login again.');
    BlocProvider.of<AuthenticationBloc>(context).add(LogOutEvent());
  }

  void get _showPricingRedirectionDialog {
    showDialog(
        context: context,
        builder: (context) {
          return BlocConsumer<UserBloc, UserState>(listener: (context, state) {
            if (state is UserRetrievedState) {
              Get.offAllNamed(AppRouter.homePageRoute);
            }
          }, builder: (context, state) {
            return AlertDialog(
              icon: const Icon(Icons.payment),
              title: const Text('COMPLETE PAYMENT'),
              content: const Text(
                  'After completing the payment in browser, return here and refresh. If you have completed the payment, clock on Refresh button now.'),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                FilledButton(
                    onPressed: state is RetrievingUserState
                        ? null
                        : () {
                            BlocProvider.of<UserBloc>(context).add(GetUserEvent());
                          },
                    child: Text(state is RetrievingUserState ? 'REFRESHING...' : 'REFRESH'))
              ],
            );
          });
        });
  }
}
