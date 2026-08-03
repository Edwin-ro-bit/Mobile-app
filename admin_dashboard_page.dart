import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_nav_provider.dart';
import 'manage_users_page.dart';
import 'manage_listings_page.dart';
import 'reports_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedTab = 0;
  DateTime? _lastTap;
  static const Duration _doubleTapWindow = Duration(milliseconds: 500);

  final List<Widget> _adminPages = [
    const AdminOverviewTab(),
    const ManageUsersPage(),
    const ManageListingsPage(),
    const ReportsPage(),
  ];

  @override
  void initState() {
    super.initState();
    // Hide bottom navigation when entering admin dashboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AdminNavProvider>().hideNavBar();
      }
    });
  }

  @override
  void dispose() {
    // Reset and show bottom navigation when leaving admin dashboard
    if (mounted) {
      context.read<AdminNavProvider>().reset();
    }
    super.dispose();
  }

  void _handleDoubleTap() {
    final now = DateTime.now();
    if (_lastTap != null && now.difference(_lastTap!) < _doubleTapWindow) {
      // Double tap detected
      context.read<AdminNavProvider>().toggleNavBar();
      _lastTap = null;
    } else {
      _lastTap = now;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.select<AuthProvider, bool>(
      (auth) => auth.user.isAdmin,
    );
    final showBottomNav = context.select<AdminNavProvider, bool>(
      (nav) => nav.showBottomNav,
    );

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Panel')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              const Text(
                'Access Denied',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Only administrators can access this panel'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard'), elevation: 0),
      body: GestureDetector(
        onDoubleTap: _handleDoubleTap,
        child: Stack(
          children: [
            _adminPages[_selectedTab],
            // Double-tap hint overlay (visible when nav is hidden)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedOpacity(
                  opacity: showBottomNav ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha((0.7 * 255).round()),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.touch_app, size: 16, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Double-tap to show navigation',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (value) => setState(() => _selectedTab = value),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey.shade700,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Overview',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Listings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}

/// Admin Overview Tab
class AdminOverviewTab extends StatefulWidget {
  const AdminOverviewTab({super.key});

  @override
  State<AdminOverviewTab> createState() => _AdminOverviewTabState();
}

class _AdminOverviewTabState extends State<AdminOverviewTab> {
  late Future<Map<String, dynamic>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = _fetchStats();
  }

  Future<Map<String, dynamic>> _fetchStats() async {
    try {
      final firestore = FirebaseFirestore.instance;

      // Fetch total users
      final usersSnapshot = await firestore.collection('users').count().get();
      final totalUsers = usersSnapshot.count ?? 0;

      // Fetch active listings
      final activeListingsSnapshot = await firestore
          .collection('listings')
          .where('status', isEqualTo: 'active')
          .count()
          .get();
      final activeListings = activeListingsSnapshot.count ?? 0;

      // Fetch pending reports
      final pendingReportsSnapshot = await firestore
          .collection('reports')
          .where('status', isEqualTo: 'pending')
          .count()
          .get();
      final pendingReports = pendingReportsSnapshot.count ?? 0;

      return {
        'totalUsers': totalUsers,
        'activeListings': activeListings,
        'pendingReports': pendingReports,
      };
    } catch (_) {
      return {'totalUsers': 0, 'activeListings': 0, 'pendingReports': 0};
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade600, Colors.purple.shade600],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${auth.user.name}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Admin Dashboard',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Quick Stats
          Text(
            'Quick Stats',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Stats Grid with Real Data
          FutureBuilder<Map<String, dynamic>>(
            future: _statsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final stats = snapshot.data ?? {};
              final totalUsers = stats['totalUsers'] ?? 0;
              final activeListings = stats['activeListings'] ?? 0;
              final pendingReports = stats['pendingReports'] ?? 0;

              // Responsive layout: use GridView on all devices
              return LayoutBuilder(
                builder: (context, constraints) {
                  // Determine grid columns based on screen width
                  int crossAxisCount = 3; // Desktop/Tablet default
                  if (constraints.maxWidth < 600) {
                    crossAxisCount = 1; // Mobile: single column
                  } else if (constraints.maxWidth < 900) {
                    crossAxisCount = 2; // Tablet: 2 columns
                  }

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.1,
                    children: [
                      _buildStatCard(
                        context,
                        title: 'Total Users',
                        value: totalUsers.toString(),
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                      _buildStatCard(
                        context,
                        title: 'Active Listings',
                        value: activeListings.toString(),
                        icon: Icons.shopping_bag,
                        color: Colors.green,
                      ),
                      _buildStatCard(
                        context,
                        title: 'Pending Reports',
                        value: pendingReports.toString(),
                        icon: Icons.warning,
                        color: Colors.orange,
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shadowColor: color.withAlpha((0.2 * 255).round()),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: color.withAlpha((0.15 * 255).round()),
          width: 1,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, color.withAlpha(5)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha((0.12 * 255).round()),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
