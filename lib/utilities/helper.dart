import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/constants.dart';
import '../models/host.dart';
import '../reactive/providers/app_provider.dart';
import '../services/host_service.dart';
import '../services/tag_service.dart';
import '../widgets/ssh_terminal.dart';
import 'mterminal_sync.dart';
import 'preferences.dart';

class Helper {
  Helper._();

  static String get databaseFileName => '$kAppName.db';

  static Future<String> getDatabasePath() async {
    final databaseDirectory = await getApplicationSupportDirectory();
    return join(databaseDirectory.path, databaseFileName);
  }

  static Future<void> openUrl({required String url}) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }

  static String enumToString(dynamic string) {
    return string.toString().split('.').last;
  }

  static dynamic stringToEnum(String enumeration, String string) {
    return null;
  }

  static Future<Map<String, dynamic>?> deviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    Map<String, dynamic>? device;
    if (kIsWeb) {
      final webDeviceData = await deviceInfo.webBrowserInfo;
      device = {
        'browserName': describeEnum(webDeviceData.browserName),
        'appCodeName': webDeviceData.appCodeName,
        'appName': webDeviceData.appName,
        'appVersion': webDeviceData.appVersion,
        'deviceMemory': webDeviceData.deviceMemory,
        'language': webDeviceData.language,
        'languages': webDeviceData.languages,
        'platform': webDeviceData.platform,
        'product': webDeviceData.product,
        'productSub': webDeviceData.productSub,
        'userAgent': webDeviceData.userAgent,
        'vendor': webDeviceData.vendor,
        'vendorSub': webDeviceData.vendorSub,
        'hardwareConcurrency': webDeviceData.hardwareConcurrency,
        'maxTouchPoints': webDeviceData.maxTouchPoints,
      };
    } else if (Platform.isAndroid) {
      final androidDeviceInfo = await deviceInfo.androidInfo;
      device = {
        'isPhysicalDevice': androidDeviceInfo.isPhysicalDevice,
        'device': androidDeviceInfo.device,
        'androidId': androidDeviceInfo.id,
        'board': androidDeviceInfo.board,
        'bootloader': androidDeviceInfo.bootloader,
        'brand': androidDeviceInfo.brand,
        'display': androidDeviceInfo.display,
        'fingerprint': androidDeviceInfo.fingerprint,
        'hardware': androidDeviceInfo.hardware,
        'host': androidDeviceInfo.host,
        'id': androidDeviceInfo.id,
        'manufacturer': androidDeviceInfo.manufacturer,
        'model': androidDeviceInfo.model,
        'product': androidDeviceInfo.product,
        'type': androidDeviceInfo.type,
        'release': androidDeviceInfo.version.release,
        'baseOS': androidDeviceInfo.version.baseOS,
        'codename': androidDeviceInfo.version.codename,
        'incremental': androidDeviceInfo.version.incremental
      };
    } else if (Platform.isIOS) {
      final iosDeviceInfo = await deviceInfo.iosInfo;
      device = {
        'model': iosDeviceInfo.model,
        'isPhysicalDevice': iosDeviceInfo.isPhysicalDevice,
        'systemVersion': iosDeviceInfo.systemVersion,
        'systemName': iosDeviceInfo.systemName,
        'identifierForVendor': iosDeviceInfo.identifierForVendor,
        'name': iosDeviceInfo.name,
        'localizedModel': iosDeviceInfo.localizedModel,
        'version': iosDeviceInfo.utsname.version,
        'release': iosDeviceInfo.utsname.release,
        'nodename': iosDeviceInfo.utsname.nodename,
        'machine': iosDeviceInfo.utsname.machine,
        'sysname': iosDeviceInfo.utsname.sysname,
      };
    }
    return device;
  }

  static String getInitials(String? userName) =>
      userName!.isNotEmpty ? userName.trim().replaceAll(RegExp(r'\s+'), ' ').split(' ').map((l) => l[0]).take(2).join().toUpperCase() : '';

  static void onTerminalExit(AppProvider appProvider, int index) {
    appProvider.selectedTerminal = null;
    appProvider.selectedNavigationRailIndex = 0;
    appProvider.activeTerminals.removeAt(index);
  }

  static void activateTerminal({required AppProvider appProvider, Host? host, String? terminalName}) {
    final key = appProvider.activeTerminals.length;
    int noOfActiveTerminalsOfSelectedHost = 0;
    String? name;
    if (host != null) {
      noOfActiveTerminalsOfSelectedHost =
          appProvider.activeTerminals.where((sshTerminal) => sshTerminal.host != null && sshTerminal.host!.id == host!.id).length;
      host = noOfActiveTerminalsOfSelectedHost == 0 ? host : host.copyWith(name: '${host.name} ($noOfActiveTerminalsOfSelectedHost)');
    } else {
      noOfActiveTerminalsOfSelectedHost = appProvider.activeTerminals
          .where((sshTerminal) => sshTerminal.host == null && (sshTerminal.name?.toLowerCase().startsWith(terminalName?.toLowerCase() ?? 'local') ?? false))
          .length;
      name = noOfActiveTerminalsOfSelectedHost == 0 ? 'Local' : 'Local ($noOfActiveTerminalsOfSelectedHost)';
    }
    appProvider.activeTerminals.add(SSHTerminal(
      key: ValueKey<int>(key),
      host: host,
      name: name,
      onExit: (index) {
        Helper.onTerminalExit(appProvider, index);
      },
    ));
    appProvider.selectedTerminal = key;
    appProvider.selectedNavigationRailIndex = null;
  }

  static Future<void> logOut() async {
    await Preferences.clear();
    await HostService().deleteAll();
    await TagService().deleteAll();
  }
}

extension Iterables<E> on Iterable<E> {
  Map<K, List<E>> groupBy<K>(K Function(E) keyFunction) =>
      fold(<K, List<E>>{}, (map, element) => map..putIfAbsent(keyFunction(element), () => <E>[]).add(element));
}
