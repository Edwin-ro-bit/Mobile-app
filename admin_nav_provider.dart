import 'package:flutter/material.dart';

/// Provider to manage admin dashboard bottom navigation visibility
class AdminNavProvider extends ChangeNotifier {
  bool _showBottomNav = true; // Start visible, hide when entering admin

  bool get showBottomNav => _showBottomNav;
  bool get isAdminDashboard => !_showBottomNav;

  void _scheduleNotification() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hasListeners) {
        notifyListeners();
      }
    });
  }

  /// Hide bottom navigation when entering admin dashboard
  void hideNavBar() {
    if (_showBottomNav) {
      _showBottomNav = false;
      _scheduleNotification();
    }
  }

  /// Show bottom navigation
  void showNavBar() {
    if (!_showBottomNav) {
      _showBottomNav = true;
      _scheduleNotification();
    }
  }

  /// Toggle navigation visibility (for double-tap)
  void toggleNavBar() {
    _showBottomNav = !_showBottomNav;
    _scheduleNotification();
  }

  /// Reset to default (show nav) when leaving admin
  void reset() {
    _showBottomNav = true;
    _scheduleNotification();
  }
}
