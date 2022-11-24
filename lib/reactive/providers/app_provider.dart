import 'package:flutter/cupertino.dart';

import '../../widgets/ssh_terminal.dart';

class AppProvider extends ChangeNotifier {
  int? _selectedNavigationRailIndex = 0;
  Map<String, SSHTerminal> _activeTerminals = {};
  String? _selectedTerminal;

  int? get selectedNavigationRailIndex => _selectedNavigationRailIndex;

  Map<String, SSHTerminal> get activeTerminals => _activeTerminals;

  String? get selectedTerminal => _selectedTerminal;

  set selectedNavigationRailIndex(int? value) {
    _selectedNavigationRailIndex = value;
    notifyListeners();
  }

  set activeTerminals(Map<String, SSHTerminal> value) {
    _activeTerminals = value;
    notifyListeners();
  }

  set selectedTerminal(String? value) {
    _selectedTerminal = value;
    notifyListeners();
  }
}
