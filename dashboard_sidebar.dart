import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

enum DashboardMenuItem {
  account,
  listings,
  ratings,
  reviews,
  quickActions,
  settings,
  updateProfile,
  signOut,
}

class DashboardSidebar extends StatefulWidget {
  final DashboardMenuItem selectedItem;
  final ValueChanged<DashboardMenuItem> onMenuItemSelected;
  final VoidCallback? onSignOut;

  const DashboardSidebar({
    super.key,
    required this.selectedItem,
    required this.onMenuItemSelected,
    this.onSignOut,
  });

  @override
  State<DashboardSidebar> createState() => _DashboardSidebarState();
}

class _DashboardSidebarState extends State<DashboardSidebar> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final user = auth.user;
    final userName = user.name.isNotEmpty ? user.name : 'User';
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

    // Desktop width - on mobile when used in Drawer, width is managed by Drawer
    final isMobile = MediaQuery.of(context).size.width < 768;
    final sidebarWidth = isMobile ? double.infinity : 280.0;

    return Container(
      width: sidebarWidth,
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).round()),
            blurRadius: 8,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Profile Header
              GestureDetector(
                onTap: () {
                  widget.onMenuItemSelected(DashboardMenuItem.account);
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: widget.selectedItem == DashboardMenuItem.account
                        ? const Color(0xFF0D7377).withAlpha((0.2 * 255).round())
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFF0D7377),
                        child: Text(
                          userInitial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              userName,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              user.email,
                              style: Theme.of(context).textTheme.labelSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Menu Items
              _buildMenuSection(context, [
                _MenuItemData(
                  DashboardMenuItem.listings,
                  Icons.store,
                  'Listings',
                ),
                _MenuItemData(DashboardMenuItem.ratings, Icons.star, 'Ratings'),
                _MenuItemData(
                  DashboardMenuItem.reviews,
                  Icons.rate_review,
                  'Reviews',
                ),
                _MenuItemData(
                  DashboardMenuItem.quickActions,
                  Icons.bolt,
                  'Quick Actions',
                ),
              ]),
              const SizedBox(height: 16),

              // Divider
              Divider(
                color: Colors.grey.withAlpha((0.3 * 255).round()),
                thickness: 1,
              ),
              const SizedBox(height: 16),

              // Settings & Profile
              _buildMenuSection(context, [
                _MenuItemData(
                  DashboardMenuItem.settings,
                  Icons.settings,
                  'Settings',
                ),
                _MenuItemData(
                  DashboardMenuItem.updateProfile,
                  Icons.edit,
                  'Update Profile',
                ),
              ]),
              const SizedBox(height: 16),

              // Divider
              Divider(
                color: Colors.grey.withAlpha((0.3 * 255).round()),
                thickness: 1,
              ),
              const SizedBox(height: 16),

              // Sign Out
              _buildMenuItem(
                context,
                DashboardMenuItem.signOut,
                Icons.logout,
                'Sign Out',
                isDestructive: true,
                onTap: () async {
                  // Show confirmation dialog
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Sign Out?'),
                      content: const Text('Are you sure you want to sign out?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            auth.signOut();
                            widget.onSignOut?.call();
                          },
                          child: const Text(
                            'Sign Out',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context, List<_MenuItemData> items) {
    return Column(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          _buildMenuItem(
            context,
            items[i].item,
            items[i].icon,
            items[i].label,
            onTap: () => widget.onMenuItemSelected(items[i].item),
          ),
          if (i < items.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    DashboardMenuItem item,
    IconData icon,
    String label, {
    bool isDestructive = false,
    VoidCallback? onTap,
  }) {
    final isSelected = widget.selectedItem == item;
    final theme = context.watch<ThemeProvider>();

    // Helper functions to determine colors
    Color getBackgroundColor() {
      if (isSelected) {
        return const Color(0xFF0D7377);
      } else if (isDestructive) {
        return Colors.red.withAlpha((0.1 * 255).round());
      }
      return Colors.transparent;
    }

    Color getIconColor() {
      if (isSelected) {
        return Colors.white;
      } else if (isDestructive) {
        return Colors.red;
      }
      return Theme.of(context).colorScheme.primary;
    }

    Color getTextColor() {
      if (isSelected) {
        return Colors.white;
      } else if (isDestructive) {
        return Colors.red;
      }
      return theme.isDarkMode ? Colors.white : Colors.black87;
    }

    FontWeight getTextWeight() {
      return isSelected ? FontWeight.w600 : FontWeight.w500;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: getBackgroundColor(),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: getIconColor()),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: getTextWeight(),
                      color: getTextColor(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItemData {
  final DashboardMenuItem item;
  final IconData icon;
  final String label;

  _MenuItemData(this.item, this.icon, this.label);
}
