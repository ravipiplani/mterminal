import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/keys.dart';
import '../models/license.dart';
import '../models/user.dart';
import '../services/tag_service.dart';
import 'preferences.dart';

class GetMterminal {
  GetMterminal._();

  static User user() {
    final userData = Preferences.getString(Keys.user);
    return User.fromJson(jsonDecode(userData));
  }

  static License activeLicense() {
    return user().teams.first.activeLicense;
  }

  static void snackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(content), behavior: SnackBarBehavior.floating, showCloseIcon: true));
  }
}
