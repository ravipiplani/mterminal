import 'package:flutter/cupertino.dart';

import '../../config/keys.dart';
import '../../utilities/preferences.dart';
import '../../widgets/ssh_terminal.dart';

class AppProvider extends ChangeNotifier {
  int? _selectedNavigationRailIndex = 0;
  List<SSHTerminal> _activeTerminals = [];
  int? _selectedTerminal;

  int? get selectedNavigationRailIndex => _selectedNavigationRailIndex;

  List<SSHTerminal> get activeTerminals => _activeTerminals;

  int? get selectedTerminal => _selectedTerminal;

  bool get isLoggedIn => Preferences.containsKey(Keys.token) && Preferences.getString(Keys.token).isNotEmpty;

  // bool get isLoggedIn => true;

  bool get isLicenseActive => isLoggedIn && false;

  DateTime get planEndDate => DateTime.now().add(const Duration(days: 14));

  set selectedNavigationRailIndex(int? value) {
    _selectedNavigationRailIndex = value;
    notifyListeners();
  }

  set activeTerminals(List<SSHTerminal> value) {
    _activeTerminals = value;
    notifyListeners();
  }

  set selectedTerminal(int? value) {
    _selectedTerminal = value;
    notifyListeners();
  }
}
