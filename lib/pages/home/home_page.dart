import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:updat/updat.dart';
import 'package:xterm/ui.dart';

import '../../app_router.dart';
import '../../config/colors.dart';
import '../../config/endpoint.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/release_info.dart';
import '../../reactive/providers/app_provider.dart';
import '../../utilities/analytics.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/helper.dart';
import '../../utilities/preferences.dart';
import '../../widgets/dialogs/pricing_redirection_dialog.dart';
import '../../widgets/logo.dart';
import '../../widgets/title_card.dart';
import '../account/account_page.dart';
import '../billing/billing_page.dart';
import '../credential/credential_page.dart';
import '../host/host_page.dart';
import '../sftp/sftp_page.dart';
import '../shortcut/shortcut_page.dart';

class NavigationItem {
  NavigationItem({required this.icon, required this.label});

  final Icon icon;
  final String label;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late AppProvider _readAppProvider;
  late AppProvider _watchAppProvider;
  late List<NavigationItem> _navigationMenu;
  late List<NavigationRailDestination> _navigationRailDestinations;
  late List<Widget> _destinations;
  late bool _isUpgradeAvailable;
  late Future<ReleaseInfo> _futureReleaseInfo;
  late PackageInfo _packageInfo;

  @override
  void initState() {
    _readAppProvider = context.read<AppProvider>();
    final isLoggedIn = _readAppProvider.isLoggedIn;
    _navigationMenu = <NavigationItem>[
      if (!kIsWeb) ...[
        NavigationItem(icon: const Icon(Icons.computer), label: 'Hosts'),
        NavigationItem(icon: const Icon(Icons.switch_access_shortcut), label: 'Shortcuts'),
        NavigationItem(icon: const Icon(Icons.file_open), label: 'SFTP'),
        NavigationItem(icon: const Icon(Icons.key), label: 'Credentials'),
      ],
      if (isLoggedIn) ...[
        NavigationItem(icon: const Icon(Icons.verified_user), label: 'Account'),
        NavigationItem(icon: const Icon(Icons.credit_card), label: 'Billing')
      ],
    ];
    _navigationRailDestinations = <NavigationRailDestination>[
      if (!kIsWeb) ...[
        const NavigationRailDestination(icon: Icon(Icons.computer), label: Text('Hosts')),
        const NavigationRailDestination(icon: Icon(Icons.switch_access_shortcut), label: Text('Shortcuts')),
        const NavigationRailDestination(icon: Icon(Icons.file_open), label: Text('SFTP')),
        const NavigationRailDestination(icon: Icon(Icons.key), label: Text('Credentials')),
      ],
      if (isLoggedIn) ...[
        const NavigationRailDestination(icon: Icon(Icons.verified_user), label: Text('Account')),
        const NavigationRailDestination(icon: Icon(Icons.credit_card), label: Text('Billing'))
      ],
    ];
    _destinations = <Widget>[
      if (!kIsWeb) ...[const HostPage(), const ShortcutPage(), const SFTPPage(), const CredentialPage()],
      if (isLoggedIn) ...[const AccountPage(), const BillingPage()]
    ];
    _isUpgradeAvailable = _readAppProvider.isLoggedIn && GetMterminal.activeLicense().subscriptionPlan.costPerMonth == 0;
    if (!kIsWeb) {
      _futureReleaseInfo = _getReleaseInfo();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _watchAppProvider = context.watch<AppProvider>();
    return Column(
      children: [
        if (Device.isMobile(context) && _watchAppProvider.activeTerminals.isNotEmpty) _terminalPicker,
        Expanded(
          child: Row(
            children: [
              if (Device.isDesktop(context))
                SizedBox(
                  width: Device.isDesktop(context) ? 280 : 80,
                  child: _navigationRail,
                ),
              Expanded(
                flex: 4,
                child: Scaffold(
                  appBar: _watchAppProvider.selectedTerminal == null
                      ? AppBar(
                          automaticallyImplyLeading: false,
                          title: _watchAppProvider.isLoggedIn
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    TextButton.icon(
                                      icon: const Icon(Icons.verified_user),
                                      label: const Text('Hello Ravi'),
                                      onPressed: () {
                                        _readAppProvider.selectedNavigationRailIndex = 4;
                                      },
                                    ),
                                    if (_isUpgradeAvailable) ...[
                                      SizedBox(width: Device.margin(context)),
                                      FilledButton.tonal(
                                        onPressed: _upgrade,
                                        child: const Text('Upgrade'),
                                      )
                                    ]
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: Device.isDesktop(context) ? MainAxisAlignment.center : MainAxisAlignment.start,
                                  children: [
                                    if (Device.isMobile(context)) ...[const Logo(), const Spacer()],
                                    TextButton.icon(
                                      icon: const Icon(Icons.verified_user),
                                      label: const Text('My Account'),
                                      onPressed: () {
                                        Get.toNamed(AppRouter.authLoginPageRoute);
                                      },
                                    ),
                                  ],
                                ))
                      : null,
                  body: Stack(
                    children: [
                      if (_readAppProvider.selectedNavigationRailIndex != null) _destinations[_readAppProvider.selectedNavigationRailIndex!],
                      IndexedStack(
                          index: _readAppProvider.selectedTerminal != null
                              ? _readAppProvider.activeTerminals
                                  .indexWhere((sshTerminal) => (sshTerminal.key as ValueKey<int>).value == _readAppProvider.selectedTerminal)
                              : null,
                          children: _watchAppProvider.activeTerminals),
                    ],
                  ),
                  bottomNavigationBar: Device.isDesktop(context) ? null : _bottomNavigationBar,
                ),
              )
            ],
          ),
        ),
      ],
    );
    // child: _selectedNavigationRailIndex != null
  }

  Widget get _navigationRail {
    final updateNowOnTapRecognizer = TapGestureRecognizer()..onTap = _updateApp;
    return Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        stops: [0.5, 0.9],
        colors: [
          kPrimaryDark,
          kTertiaryDark,
        ],
      )),
      child: NavigationRail(
        extended: Device.isDesktop(context),
        useIndicator: true,
        backgroundColor: Colors.transparent,
        selectedLabelTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
          child: Column(
            children: [
              SizedBox(height: Device.margin(context)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Logo(onlyIcon: Device.isMobile(context)),
                  if (!kIsWeb)
                    IconButton(
                        tooltip: 'Open Local Terminal',
                        onPressed: () {
                          Helper.activateTerminal(appProvider: _readAppProvider);
                        },
                        icon: const Icon(Icons.terminal)),
                ],
              ),
              if (!kIsWeb)
                FutureBuilder<ReleaseInfo>(
                    future: _futureReleaseInfo,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done && snapshot.data != null) {
                        final releaseInfo = snapshot.data!;
                        return Padding(
                          padding: EdgeInsets.only(top: Device.margin(context)),
                          child: UpdatWidget(
                            openOnDownload: true,
                            currentVersion: _packageInfo.version,
                            getLatestVersion: () async {
                              return releaseInfo.version;
                            },
                            getBinaryUrl: (latestVersion) async {
                              return releaseInfo.binaryUrl;
                            },
                            appName: "mTerminal",
                            updateChipBuilder: updateChip,
                          ),
                        );
                      }
                      return const SizedBox();
                    }),
              Padding(
                padding: EdgeInsets.only(top: Device.margin(context), bottom: Device.margin(context) * 2),
                child: Divider(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                ),
              ),
            ],
          ),
        ),
        destinations: _navigationRailDestinations,
        selectedIndex: _watchAppProvider.selectedNavigationRailIndex,
        onDestinationSelected: (index) {
          Analytics.logButton(name: (_navigationRailDestinations[index].label as Text).data ?? index.toString());
          _readAppProvider.selectedNavigationRailIndex = index;
          _readAppProvider.selectedTerminal = null;
        },
        trailing: _watchAppProvider.isLoggedIn
            ? Column(
                children: [
                  if (_isUpgradeAvailable) _upgradeCard,
                  ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.only(top: Device.margin(context)),
                    children: _readAppProvider.activeTerminals.map((sshTerminal) {
                      final index = (sshTerminal.key as ValueKey<int>).value;
                      return ListTile(
                        selectedTileColor: Colors.black,
                        dense: true,
                        selectedColor: TerminalThemes.whiteOnBlack.brightGreen,
                        selected: _watchAppProvider.selectedTerminal == index,
                        title: Text(sshTerminal.host?.name ?? sshTerminal.name ?? 'Local'),
                        onTap: () {
                          _readAppProvider.selectedNavigationRailIndex = null;
                          _readAppProvider.selectedTerminal = index;
                        },
                        trailing: IconButton(
                            icon: Icon(Icons.close, size: Theme.of(context).textTheme.titleSmall!.fontSize),
                            onPressed: () {
                              _readAppProvider.selectedTerminal = null;
                              _readAppProvider.selectedNavigationRailIndex = 0;
                              _readAppProvider.activeTerminals.removeWhere((sshTerminal) => (sshTerminal.key as ValueKey<int>).value == index);
                            }),
                      );
                    }).toList(),
                  ),
                ],
              )
            : _loginCard,
      ),
    );
  }

  Widget get _bottomNavigationBar => Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.5, 0.9],
          colors: [
            kPrimaryLight,
            kTertiaryLight,
          ],
        )),
        child: BottomNavigationBar(
          currentIndex: _watchAppProvider.selectedNavigationRailIndex ?? 0,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            Analytics.logButton(name: _navigationMenu[index].label);
            _readAppProvider.selectedNavigationRailIndex = index;
            _readAppProvider.selectedTerminal = null;
          },
          backgroundColor: Colors.transparent,
          selectedItemColor: Colors.white,
          unselectedItemColor: Theme.of(context).colorScheme.outlineVariant,
          selectedIconTheme: IconThemeData(
            color: Theme.of(context).colorScheme.secondaryContainer,
          ),
          unselectedIconTheme: IconThemeData(
            color: Theme.of(context).colorScheme.inversePrimary,
          ),
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: _navigationMenu
              .map((menuItem) => BottomNavigationBarItem(icon: menuItem.icon, label: menuItem.label, backgroundColor: Colors.transparent))
              .toList(),
        ),
      );

  void _updateApp() {}

  Widget get _loginCard {
    final loginOnTapRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Get.toNamed(AppRouter.authLoginPageRoute);
      };
    return Padding(
      padding: EdgeInsets.all(Device.margin(context)),
      child: TitleCard(
          color: Colors.transparent,
          title: 'GET STARTED',
          desc: 'Start using mTerminal with your team.',
          isDark: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElevatedButton(
                onPressed: () {
                  Get.toNamed(AppRouter.authSignupPageRoute);
                },
                child: const Text('SIGN UP'),
              ),
              SizedBox(height: Device.margin(context)),
              RichText(
                  text: TextSpan(text: 'Already have an account? ', children: [
                TextSpan(
                    mouseCursor: SystemMouseCursors.click,
                    recognizer: loginOnTapRecognizer,
                    text: 'Login',
                    style: TextStyle(color: Theme.of(context).colorScheme.secondaryContainer, fontWeight: FontWeight.bold))
              ]))
            ],
          )),
    );
  }

  Widget get _upgradeCard {
    return Padding(
      padding: EdgeInsets.all(Device.margin(context)),
      child: TitleCard(
          color: Colors.transparent,
          title: 'UPGRADE',
          desc: 'For professionals responsible for keeping the infrastructure up and running 24/7.',
          isDark: true,
          child: ElevatedButton(
            onPressed: _upgrade,
            child: const Text('UPGRADE'),
          )),
    );
  }

  void _upgrade() {
    Analytics.logButton(name: 'Upgrade');
    if (kIsWeb) {
      Get.toNamed(AppRouter.pricingPageRoute);
    } else {
      showPricingRedirectionDialog(context);
      final uri = Uri.http(Endpoint.app, AppRouter.authAutoLoginPageRoute,
          {Keys.refresh: Preferences.getString(Keys.refreshToken), Keys.redirectTo: AppRouter.pricingPageRoute});
      Helper.openUrl(url: uri.toString());
    }
  }

  Widget get _terminalPicker {
    return SizedBox(
      width: Device.width(context),
      height: 34,
      child: Material(
        child: ListView(
          reverse: true,
          padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          children: _readAppProvider.activeTerminals.map((sshTerminal) {
            final index = (sshTerminal.key as ValueKey<int>).value;
            return Container(
              margin: EdgeInsets.only(left: Device.margin(context)),
              child: InputChip(
                selected: _watchAppProvider.selectedTerminal == index,
                label: Text(sshTerminal.host?.name ?? sshTerminal.name ?? 'Local'),
                onSelected: (bool value) {
                  if (value) {
                    _readAppProvider.selectedNavigationRailIndex = null;
                    _readAppProvider.selectedTerminal = index;
                  }
                },
                showCheckmark: false,
                deleteButtonTooltipMessage: 'Disconnect',
                onDeleted: () {
                  _readAppProvider.selectedTerminal = null;
                  _readAppProvider.selectedNavigationRailIndex = 0;
                  _readAppProvider.activeTerminals.removeWhere((sshTerminal) => (sshTerminal.key as ValueKey<int>).value == index);
                },
                shape: const RoundedRectangleBorder(side: BorderSide.none),
                side: BorderSide.none,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<ReleaseInfo> _getReleaseInfo() async {
    final remoteConfig = FirebaseRemoteConfig.instance;
    _packageInfo = await PackageInfo.fromPlatform();
    final latestVersions = jsonDecode(remoteConfig.getString(Keys.latestVersions));
    late Map<String, dynamic> releaseInfoData;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        releaseInfoData = latestVersions[Keys.android];
      case TargetPlatform.iOS:
        releaseInfoData = latestVersions[Keys.iOS];
      case TargetPlatform.macOS:
        releaseInfoData = latestVersions[Keys.macOS];
      case TargetPlatform.windows:
        releaseInfoData = latestVersions[Keys.windows];
      case TargetPlatform.linux:
        releaseInfoData = latestVersions[Keys.linux];
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
    return ReleaseInfo.fromJson(releaseInfoData);
  }

  Widget updateChip({
    required BuildContext context,
    required String? latestVersion,
    required String appVersion,
    required UpdatStatus status,
    required void Function() checkForUpdate,
    required void Function() openDialog,
    required void Function() startUpdate,
    required Future<void> Function() launchInstaller,
    required void Function() dismissUpdate,
  }) {
    if (UpdatStatus.available == status || UpdatStatus.availableWithChangelog == status) {
      return Tooltip(
        message: 'Update to version ${latestVersion!.toString()}',
        child: FilledButton.tonalIcon(
          onPressed: openDialog,
          icon: const Icon(Icons.system_update_alt_rounded),
          label: const Text('Update available'),
        ),
      );
    }

    if (UpdatStatus.downloading == status) {
      return Tooltip(
        message: 'Please Wait...',
        child: FilledButton.tonalIcon(
          onPressed: () {},
          icon: const SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
          label: const Text('Downloading...'),
        ),
      );
    }

    if (UpdatStatus.readyToInstall == status) {
      return Tooltip(
        message: 'Click to Install',
        child: FilledButton.tonalIcon(
          onPressed: launchInstaller,
          icon: const Icon(Icons.check_circle),
          label: const Text('Ready to install'),
        ),
      );
    }

    if (UpdatStatus.error == status) {
      return Tooltip(
        message: 'There was an issue with the update. Please try again.',
        child: FilledButton.tonalIcon(
          onPressed: startUpdate,
          icon: const Icon(Icons.warning),
          label: const Text('Error. Try Again.'),
        ),
      );
    }

    return Container();
  }
}
