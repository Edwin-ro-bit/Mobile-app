import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../home/home_page.dart';
import '../search/search_page.dart';
import '../profile/profile_page.dart';
import '../listing/create_listing_page.dart';
import '../profile/dashboard_sidebar.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  late GlobalKey<ScaffoldState> _scaffoldKey;

  @override
  void initState() {
    super.initState();
    _scaffoldKey = GlobalKey<ScaffoldState>();
  }

  Widget _getPageForMenuItem(DashboardMenuItem item) {
    switch (item) {
      case DashboardMenuItem.account:
        return const ProfilePage();
      case DashboardMenuItem.listings:
        return const SearchPage();
      case DashboardMenuItem.ratings:
        return const SearchPage();
      case DashboardMenuItem.reviews:
        return const SearchPage();
      case DashboardMenuItem.quickActions:
        return const SearchPage();
      case DashboardMenuItem.settings:
        return const SearchPage();
      case DashboardMenuItem.updateProfile:
        return const ProfilePage();
      case DashboardMenuItem.signOut:
        return const HomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dashboard = context.watch<DashboardProvider>();
    final isMobile = MediaQuery.of(context).size.width < 900;

    // Show sign-in screen if not authenticated
    if (!auth.isSignedIn) {
      return const ProfilePage();
    }

    if (isMobile) {
      // Mobile layout with drawer
      return Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          title: Text(_getMenuItemLabel(dashboard.selectedMenuItem)),
          elevation: 0,
        ),
        drawer: Drawer(
          child: DashboardSidebar(
            selectedItem: dashboard.selectedMenuItem,
            onMenuItemSelected: (item) {
              dashboard.selectMenuItem(item);
              Navigator.of(context).pop();
            },
          ),
        ),
        body: _getPageForMenuItem(dashboard.selectedMenuItem),
        floatingActionButton:
            dashboard.selectedMenuItem == DashboardMenuItem.account
            ? FloatingActionButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CreateListingPage(),
                    ),
                  );
                },
                child: const Icon(Icons.add),
              )
            : null,
      );
    } else {
      // Desktop layout with sidebar
      return Scaffold(
        body: Row(
          children: [
            DashboardSidebar(
              selectedItem: dashboard.selectedMenuItem,
              onMenuItemSelected: (item) {
                dashboard.selectMenuItem(item);
              },
            ),
            Expanded(
              child: Column(
                children: [
                  AppBar(
                    title: Text(_getMenuItemLabel(dashboard.selectedMenuItem)),
                    elevation: 0,
                    automaticallyImplyLeading: false,
                  ),
                  Expanded(
                    child: _getPageForMenuItem(dashboard.selectedMenuItem),
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton:
            dashboard.selectedMenuItem == DashboardMenuItem.account
            ? FloatingActionButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CreateListingPage(),
                    ),
                  );
                },
                child: const Icon(Icons.add),
              )
            : null,
      );
    }
  }

  String _getMenuItemLabel(DashboardMenuItem item) {
    switch (item) {
      case DashboardMenuItem.account:
        return 'Account';
      case DashboardMenuItem.listings:
        return 'My Listings';
      case DashboardMenuItem.ratings:
        return 'My Ratings';
      case DashboardMenuItem.reviews:
        return 'My Reviews';
      case DashboardMenuItem.quickActions:
        return 'Quick Actions';
      case DashboardMenuItem.settings:
        return 'Settings';
      case DashboardMenuItem.updateProfile:
        return 'Update Profile';
      case DashboardMenuItem.signOut:
        return 'Sign Out';
    }
  }
}
