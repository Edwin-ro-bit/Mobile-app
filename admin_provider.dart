import 'package:flutter/material.dart';

class AdminProvider extends ChangeNotifier {
  bool _isAdmin = false;

  bool get isAdmin => _isAdmin;

  void setAdminMode(bool value) {
    _isAdmin = value;
    notifyListeners();
  }

  bool validateAdminPin(String pin) {
    // Simple admin PIN (in production, use secure authentication)
    return pin == '1234';
  }
}
