import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';

import '../../app_router.dart';
import '../../config/endpoint.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/app_device.dart';
import '../../models/license.dart';
import '../../models/release_info.dart';
import '../../models/user.dart';
import '../../reactive/blocs/app_device/app_device_bloc.dart';
import '../../reactive/blocs/authentication/authentication_bloc.dart';
import '../../reactive/blocs/user/user_bloc.dart';
import '../../reactive/providers/app_provider.dart';
import '../../services/user_service.dart';
import '../../utilities/analytics.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/helper.dart';
import '../../utilities/mterminal_sync.dart';
import '../../utilities/preferences.dart';
import '../../widgets/button_loader.dart';
import '../../widgets/dialogs/pricing_redirection_dialog.dart';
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
  late Future<ReleaseInfo> _futureReleaseInfo;
  late Future<User> _futureUser;

  @override
  void initState() {
    try {
      _user = GetMterminal.user();
      _license = GetMterminal.activeLicense();
      BlocProvider.of<AppDeviceBloc>(context).add(GetAppDevicesEvent());
    } on Exception {
      _user = null;
    }
    _futureReleaseInfo = GetMterminal.releaseInfo();
    _futureUser = UserService().me();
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
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            _licenseView,
            SizedBox(height: Device.margin(context)),
            FutureBuilder<User>(
                future: _futureUser,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                    _user = snapshot.data!;
                    return _accountView;
                  }
                  return const SizedBox();
                }),
            if (kIsWeb) ...[
              SizedBox(height: Device.margin(context)),
              _installersView,
            ],
            SizedBox(height: Device.margin(context)),
            _devicesView,
            if (!kIsWeb && _license.subscriptionPlan.costPerMonth != 0) ...[SizedBox(height: Device.margin(context)), _syncCard]
          ],
        ),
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

  Widget get _licenseView {
    return TitleCard(
      title: '${_user!.firstName} ${_user!.lastName}',
      child: Column(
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
                  child: Device.isDesktop(context)
                      ? FilledButton.tonal(onPressed: state is LoggingOutState ? null : _logOut, child: const Text('Log Out'))
                      : IconButton.filledTonal(onPressed: _logOut, icon: const Icon(Icons.logout)),
                );
              })
            ],
          ),
          SizedBox(height: Device.margin(context)),
          if (GetMterminal.isLightCustomer)
            FilledButton(
                onPressed: () {
                  Analytics.logButton(name: 'Upgrade');
                  if (kIsWeb) {
                    Get.toNamed(AppRouter.pricingPageRoute);
                  } else {
                    showPricingRedirectionDialog(context);
                    final uri = Uri.http(Endpoint.app, AppRouter.authAutoLoginPageRoute,
                        {Keys.refresh: Preferences.getString(Keys.refreshToken), Keys.redirectTo: AppRouter.pricingPageRoute});
                    Helper.openUrl(url: uri.toString());
                  }
                },
                child: const Text('Upgrade'))
          else
            Text('Plan expires on ${DateFormat(Keys.ddMMMMy).format(_license.endDate!)}'),
        ],
      ),
    );
  }

  Widget get _accountView {
    return TitleCard(
        title: 'Account',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text(_user!.email.substring(0, 1).toUpperCase())),
              title: Text(_user!.email),
              subtitle: _user!.isEmailVerified
                  ? null
                  : const Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text('Unverified'),
                      ),
                    ),
              isThreeLine: !_user!.isEmailVerified,
              trailing: SizedBox(
                  width: Device.column(context),
                  child: Device.isDesktop(context)
                      ? FilledButton.tonal(onPressed: _changeEmail, child: const Text('Change'))
                      : IconButton.filledTonal(
                          onPressed: _changeEmail,
                          icon: const Icon(Icons.change_circle),
                          tooltip: 'Change Email',
                        )),
            ),
            Row(
              children: [
                TextButton(onPressed: _changePassword, child: const Text('Change Password')),
                if (!_user!.isEmailVerified)
                  BlocConsumer<UserBloc, UserState>(listener: (context, state) {
                    if (state is EmailVerificationLinkResentState) {
                      GetMterminal.snackBar(context, content: 'Email verification link sent to ${_user!.email}');
                    } else if (state is ResendingEmailVerificationLinkErrorState) {
                      GetMterminal.snackBar(context, content: state.message);
                    }
                  }, builder: (context, state) {
                    return TextButton(
                        onPressed: state is ResendingEmailVerificationLinkState
                            ? null
                            : () {
                                BlocProvider.of<UserBloc>(context).add(ResendEmailVerificationLinkEvent(userId: _user!.id));
                              },
                        child: const Text('Resend Verification Link'));
                  }),
              ],
            )
          ],
        ));
  }

  Widget get _installersView {
    return TitleCard(
        title: 'Installers',
        child: FutureBuilder<ReleaseInfo>(
            future: _futureReleaseInfo,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                final releaseInfo = snapshot.data!;
                return ListTile(
                  leading: const Icon(Icons.install_desktop),
                  title: Text('${releaseInfo.platform.name} Installer'),
                  subtitle: Text(releaseInfo.version),
                  trailing: IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: () {
                      Helper.openUrl(url: releaseInfo.binaryUrl);
                    },
                  ),
                );
              }
              return Container();
            }));
  }

  Widget get _devicesView {
    return TitleCard(
        title: 'Devices',
        child: BlocBuilder<AppDeviceBloc, AppDeviceState>(builder: (context, state) {
          final devices = <AppDevice>[];
          if (state is AppDevicesRetrievedState) {
            devices.addAll(state.appDevices);
          }
          return ListView(
              shrinkWrap: true,
              children: devices
                  .map((device) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(device.name),
                        subtitle: Text('Last used on ${DateFormat(Keys.ddMMMMyHma).format(device.lastActiveAt.toLocal())}'),
                      ))
                  .toList());
        }));
  }

  void _logOut() {
    BlocProvider.of<AuthenticationBloc>(context).add(LogOutEvent());
  }

  void _changePassword() {
    showModalSideSheet(
        context: context,
        width: Device.isMobile(context) ? Device.width(context) : null,
        withCloseControll: false,
        body: ChangePassword(onSuccess: _onPasswordChanged));
  }

  void _onPasswordChanged() async {
    GetMterminal.snackBar(context, content: 'Password changed successfully. Please login again.');
    BlocProvider.of<AuthenticationBloc>(context).add(LogOutEvent());
  }

  void _changeEmail() {
    showModalSideSheet(
        context: context,
        width: Device.isMobile(context) ? Device.width(context) : null,
        withCloseControll: false,
        body: ChangeEmail(email: GetMterminal.user().email, onSuccess: _onEmailChanged));
  }

  void _onEmailChanged() async {
    GetMterminal.snackBar(context, content: 'Email changed successfully. Please login again.');
    BlocProvider.of<AuthenticationBloc>(context).add(LogOutEvent());
  }
}
