import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app_router.dart';
import '../config/keys.dart';
import '../models/alert.dart';
import '../models/license.dart';
import '../models/release_info.dart';
import '../models/team.dart';
import '../models/user.dart';
import 'helper.dart';
import 'preferences.dart';

class GetMterminal {
  GetMterminal._();

  static User user() {
    try {
      final userData = Preferences.getString(Keys.user);
      return User.fromJson(jsonDecode(userData));
    } on Exception {
      Helper.logOut();
      Get.offAllNamed(AppRouter.homePageRoute);
      throw Exception('Logged out. Bad user state found in app.');
    }
  }

  static Team selectedTeam() {
    try {
      final selectedTeamId = Preferences.getInt(Keys.selectedTeamId);
      return user().teams.firstWhere((team) => team.id == selectedTeamId);
    } on StateError {
      Helper.logOut();
      Get.offAllNamed(AppRouter.homePageRoute);
      throw Exception('Logged out. Bad team state found in app.');
    }
  }

  static License activeLicense() {
    try {
      return user().teams.firstWhere((element) => element.id == selectedTeam().id).activeLicense;
    } on StateError {
      Helper.logOut();
      Get.offAllNamed(AppRouter.homePageRoute);
      throw Exception('Logged out. Bad license state found in app.');
    }
  }

  static bool get isLightCustomer {
    final license = GetMterminal.activeLicense();
    return license.subscriptionPlan.costPerMonth == 0;
  }

  static void snackBar(BuildContext context, {required String content, ScaffoldMessengerState? state, SnackBarAction? action}) {
    state ??= ScaffoldMessenger.of(context);
    state.showSnackBar(SnackBar(content: Text(content), behavior: SnackBarBehavior.floating, showCloseIcon: true, action: action));
  }

  static Future<ReleaseInfo?> releaseInfo() async {
    final remoteConfig = FirebaseRemoteConfig.instance;
    final latestVersions = jsonDecode(remoteConfig.getString(Keys.latestVersions)) as List;
    final releaseInfoData = latestVersions.where((element) => element['platform'] == defaultTargetPlatform.name).toList();

    if (releaseInfoData.isEmpty) {
      return null;
    }

    return ReleaseInfo.fromJson(releaseInfoData.first);
  }

  static List<Alert> alerts() {
    final remoteConfig = FirebaseRemoteConfig.instance;
    final alerts = jsonDecode(remoteConfig.getString(Keys.alerts)) as List;

    final a = alerts.map((e) => Alert.fromJson(e)).toList();
    return a.where((element) => element.expiryAt == null || element.expiryAt!.isAfter(DateTime.now())).toList();
  }
}
