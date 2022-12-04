import 'package:flutter/cupertino.dart';

import '../../widgets/ssh_terminal.dart';

class AppProvider extends ChangeNotifier {
  int? _selectedNavigationRailIndex = 0;
  Map<int, SSHTerminal> _activeTerminals = {};
  int? _selectedTerminal;

  int? get selectedNavigationRailIndex => _selectedNavigationRailIndex;

  Map<int, SSHTerminal> get activeTerminals => _activeTerminals;

  int? get selectedTerminal => _selectedTerminal;

  set selectedNavigationRailIndex(int? value) {
    _selectedNavigationRailIndex = value;
    notifyListeners();
  }

  set activeTerminals(Map<int, SSHTerminal> value) {
    _activeTerminals = value;
    notifyListeners();
  }

  set selectedTerminal(int? value) {
    _selectedTerminal = value;
    notifyListeners();
  }
}
