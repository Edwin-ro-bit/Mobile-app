import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_strings.dart';
import '../home/home_page.dart';
import '../search/search_page.dart';
import '../chats/chats_page.dart';
import '../notifications/notifications_page.dart';
import '../profile/profile_page.dart';
import '../listing/create_listing_page.dart';
import '../admin/admin_dashboard_page.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_nav_provider.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  /// Build the page widget based on index and admin status
  Widget _buildPageForIndex(int index, bool isAdmin) {
    switch (index) {
      case 0:
        return const HomePage();
      case 1:
        return const SearchPage();
      case 2:
        return const ChatsPage();
      case 3:
        return const NotificationsPage();
      case 4:
        return const ProfilePage();
      case 5:
        return isAdmin ? const AdminDashboardPage() : const HomePage();
      default:
        return const HomePage();
    }
  }

  /// Get the total number of navigation items based on admin status
  int _getNavigationItemCount(bool isAdmin) {
    return isAdmin ? 6 : 5;
  }

  bool _isWebOrLargeScreen(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Use side navigation for screens larger than 600dp (tablet+)
    return screenWidth >= 600;
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.select<AuthProvider, bool>(
      (auth) => auth.user.isAdmin,
    );
    final isLargeScreen = _isWebOrLargeScreen(context);

    // Validate and clamp _index to valid range SYNCHRONOUSLY
    final maxIndex = _getNavigationItemCount(isAdmin) - 1;
    if (_index > maxIndex) {
      _index = 0;
    }

    return isLargeScreen
        ? _buildDesktopLayout(context, isAdmin)
        : _buildMobileLayout(context, isAdmin);
  }

  /// Desktop/Web layout with side navigation
  Widget _buildDesktopLayout(BuildContext context, bool isAdmin) {
    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              Colors.blue.shade600,
              const Color.fromARGB(255, 130, 72, 146),
              Colors.orange.shade500,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            AppStrings.text(context, 'appTitle'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  blurRadius: 4.0,
                  color: Colors.black26,
                  offset: Offset(2.0, 2.0),
                ),
              ],
            ),
          ),
        ),
        elevation: 0,
      ),
      body: Row(
        children: [
          // Side navigation - Professional desktop sidebar
          Container(
            width: 200,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(right: BorderSide(color: Colors.grey[300]!)),
            ),
            child: ListView(
              children: [
                _buildSidebarItem(
                  0,
                  Icons.home,
                  AppStrings.text(context, 'home'),
                ),
                _buildSidebarItem(
                  1,
                  Icons.search,
                  AppStrings.text(context, 'search'),
                ),
                _buildSidebarItem(
                  2,
                  Icons.chat_bubble_outline,
                  AppStrings.text(context, 'chats'),
                ),
                _buildSidebarItem(
                  3,
                  Icons.notifications_none,
                  AppStrings.text(context, 'notifications'),
                ),
                _buildSidebarItem(
                  4,
                  Icons.person_outline,
                  AppStrings.text(context, 'profile'),
                ),
                if (isAdmin)
                  _buildSidebarItem(5, Icons.admin_panel_settings, 'Admin'),
              ],
            ),
          ),
          // Main content
          Expanded(
            child: Column(
              children: [
                Expanded(child: _buildPageForIndex(_index, isAdmin)),
                // Floating action button repositioned for desktop
                if (_index == 0)
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: FloatingActionButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CreateListingPage(),
                            ),
                          );
                        },
                        child: const Icon(Icons.add),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Mobile layout with bottom navigation
  Widget _buildMobileLayout(BuildContext context, bool isAdmin) {
    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              Colors.blue.shade600,
              const Color.fromARGB(255, 130, 72, 146),
              Colors.orange.shade500,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            AppStrings.text(context, 'appTitle'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  blurRadius: 4.0,
                  color: Colors.black26,
                  offset: Offset(2.0, 2.0),
                ),
              ],
            ),
          ),
        ),
        elevation: 0,
      ),
      body: _buildPageForIndex(_index, isAdmin),
      floatingActionButton: AnimatedOpacity(
        opacity: _index == 0 ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        child: Visibility(
          visible: _index == 0,
          child: FloatingActionButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreateListingPage()),
              );
            },
            child: const Icon(Icons.add),
          ),
        ),
      ),
      bottomNavigationBar: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
        height:
            context.select<AdminNavProvider, bool>((nav) => nav.showBottomNav)
            ? (kBottomNavigationBarHeight +
                  MediaQuery.of(context).padding.bottom)
            : 0,
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: BottomNavigationBar(
            currentIndex: _index,
            onTap: (value) {
              setState(() => _index = value);
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Theme.of(context).colorScheme.primary,
            unselectedItemColor: Colors.grey.shade700,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home),
                label: AppStrings.text(context, 'home'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.search),
                label: AppStrings.text(context, 'search'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.chat_bubble_outline),
                label: AppStrings.text(context, 'chats'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.notifications_none),
                label: AppStrings.text(context, 'notifications'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline),
                label: AppStrings.text(context, 'profile'),
              ),
              if (isAdmin)
                BottomNavigationBarItem(
                  icon: const Icon(Icons.admin_panel_settings),
                  label: 'Admin',
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarItem(int index, IconData icon, String label) {
    final isSelected = _index == index;
    return InkWell(
      onTap: () {
        setState(() {
          _index = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        color: isSelected ? Colors.blue.shade100 : Colors.transparent,
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? Colors.blue : Colors.grey.shade700,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.blue : Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
