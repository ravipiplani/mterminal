import 'dart:convert';

import 'package:connect/models/license.dart';

import '../config/keys.dart';
import '../models/user.dart';
import 'preferences.dart';

class GetMelon {
  GetMelon._();

  static User user() {
    final userData = Preferences.getString(Keys.user);
    return User.fromJson(jsonDecode(userData));
  }

  static License activeLicense() {
    return user().teams.first.activeLicense;
  }
}
