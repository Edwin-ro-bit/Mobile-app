import 'package:flutter/material.dart';
import '../pages/profile/dashboard_sidebar.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardMenuItem _selectedMenuItem = DashboardMenuItem.account;

  DashboardMenuItem get selectedMenuItem => _selectedMenuItem;

  void selectMenuItem(DashboardMenuItem item) {
    _selectedMenuItem = item;
    notifyListeners();
  }
}
