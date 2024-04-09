import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';

import '../../app_router.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/user.dart';
import '../../reactive/blocs/app_device/app_device_bloc.dart';
import '../../reactive/blocs/authentication/authentication_bloc.dart';
import '../../reactive/blocs/user/user_bloc.dart';
import '../../reactive/providers/app_provider.dart';
import '../../services/user_service.dart';
import '../../utilities/get_mterminal.dart';
import '../../widgets/button_loader.dart';
import '../../widgets/installers.dart';
import '../../widgets/obscure_visibility_icon.dart';
import '../../widgets/title_card.dart';
import 'change_email.dart';
import 'change_password.dart';

enum DeleteAccountState { started, confirmed, deleteInitiated }

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  User? _user;
  late AppProvider _watchAppProvider;
  late Future<User> _futureUser;

  @override
  void initState() {
    try {
      _user = GetMterminal.user();
      BlocProvider.of<AppDeviceBloc>(context).add(GetAppDevicesEvent());
    } on Exception {
      _user = null;
    }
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
              const Installers(),
            ],
            _deleteAccountView
          ],
        ),
      ),
    );
  }

  Widget get _licenseView {
    return TitleCard(
      title: '${_user!.firstName} ${_user!.lastName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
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
          )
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

  Widget get _deleteAccountView {
    bool confirmAccountDelete = false;
    DeleteAccountState currentState = DeleteAccountState.started;
    String? password;
    final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
    bool obscurePassword = true;
    return Container(
      padding: EdgeInsets.all(Device.margin(context)),
      child: TextButton(
        onPressed: () {
          showDialog(
              context: context,
              builder: (dialogContext) {
                return StatefulBuilder(builder: (dialogContext, setDialogState) {
                  return ScaffoldMessenger(
                    key: scaffoldMessengerKey,
                    child: Scaffold(
                      body: AlertDialog(
                        icon: Icon(Icons.error, color: Theme.of(context).colorScheme.error),
                        title: const Text('Are you sure you want to delete your account?'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'This will result in following irreversible actions:',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            Padding(
                              padding: EdgeInsets.all(Device.margin(context)),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('All the hosts connection details added by you will be permanently deleted.'),
                                  Text('All the users added by you will be permanently deleted.'),
                                  Text('All the teams created by you will be permanently deleted.'),
                                  Text('All the account details - including your email and contact details will be permanently removed from the system.')
                                ],
                              ),
                            ),
                            TextFormField(
                              onChanged: (value) {
                                final confirmed = value.toLowerCase() == 'delete account';
                                setDialogState(() {
                                  confirmAccountDelete = confirmed;
                                });
                              },
                              decoration: const InputDecoration(labelText: "Type 'Delete Account' to confirm"),
                            ),
                            if (currentState == DeleteAccountState.confirmed) ...[
                              SizedBox(height: Device.margin(context)),
                              FormBuilderTextField(
                                name: Keys.password,
                                obscureText: obscurePassword,
                                obscuringCharacter: '*',
                                decoration: InputDecoration(
                                    label: const Text('Password'),
                                    helperText: 'Please enter your account password to proceed.',
                                    suffixIcon: ObscureVisibilityIcon(
                                      isObscure: obscurePassword,
                                      onPressed: () {
                                        setDialogState(() {
                                          obscurePassword = !obscurePassword;
                                        });
                                      },
                                    )),
                                onChanged: (value) {
                                  password = value;
                                },
                              )
                            ],
                          ],
                        ),
                        actions: [
                          FilledButton(onPressed: Get.back, child: const Text('NO, I WANT TO KEEP IT')),
                          if (currentState == DeleteAccountState.started)
                            FilledButton(
                              onPressed: confirmAccountDelete
                                  ? () {
                                      setDialogState(() {
                                        currentState = DeleteAccountState.confirmed;
                                      });
                                    }
                                  : null,
                              style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
                              child: const Text('CONTINUE TO DELETE'),
                            ),
                          if (currentState == DeleteAccountState.confirmed)
                            BlocConsumer<UserBloc, UserState>(listener: (context, state) {
                              if (state is AccountDeletedState) {
                                GetMterminal.snackBar(context, content: state.message, state: scaffoldMessengerKey.currentState);
                                Future.delayed(const Duration(seconds: 1)).then((value) {
                                  _logOut();
                                });
                              }
                              if (state is DeletingAccountErrorState) {
                                GetMterminal.snackBar(context, content: state.message, state: scaffoldMessengerKey.currentState);
                              }
                            }, builder: (context, state) {
                              return FilledButton(
                                onPressed: state is DeletingAccountState
                                    ? null
                                    : () {
                                        if (password != null && password!.isNotEmpty) {
                                          BlocProvider.of<UserBloc>(context).add(DeleteAccountEvent(password: password!));
                                        }
                                      },
                                style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
                                child: Text(state is DeletingAccountState ? 'DELETING ACCOUNT...' : 'UMM! DELETE MY ACCOUNT'),
                              );
                            }),
                        ],
                      ),
                    ),
                  );
                });
              });
        },
        child: Text('DELETE ACCOUNT', style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ),
    );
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
