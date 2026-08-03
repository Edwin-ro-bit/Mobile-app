import 'package:flutter/material.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> with TickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _listings = [
    {
      'id': 'listing-1',
      'title': 'iPhone 12',
      'seller': 'John Doe',
      'status': 'active',
      'category': 'Electronics',
      'postedDate': '2024-05-10',
    },
    {
      'id': 'listing-2',
      'title': 'Fake Gold Watch',
      'seller': 'Scammer123',
      'status': 'active',
      'category': 'Fashion',
      'postedDate': '2024-05-12',
    },
    {
      'id': 'listing-3',
      'title': 'Used Laptop',
      'seller': 'Jane Smith',
      'status': 'active',
      'category': 'Electronics',
      'postedDate': '2024-05-11',
    },
  ];

  final List<Map<String, dynamic>> _users = [
    {
      'id': 'user-1',
      'name': 'John Doe',
      'email': 'john@university.ac.tz',
      'status': 'active',
      'listings': 5,
      'joinDate': '2024-01-15',
    },
    {
      'id': 'user-2',
      'name': 'Scammer123',
      'email': 'scammer@university.ac.tz',
      'status': 'active',
      'listings': 3,
      'joinDate': '2024-04-20',
    },
    {
      'id': 'user-3',
      'name': 'Jane Smith',
      'email': 'jane@university.ac.tz',
      'status': 'active',
      'listings': 8,
      'joinDate': '2024-02-01',
    },
  ];

  final List<Map<String, dynamic>> _activities = [
    {
      'timestamp': '2024-05-13 14:30',
      'user': 'John Doe',
      'action': 'Posted new listing: iPhone 12',
      'type': 'listing_posted',
    },
    {
      'timestamp': '2024-05-13 13:15',
      'user': 'Jane Smith',
      'action': 'Liked item: Used Laptop',
      'type': 'like',
    },
    {
      'timestamp': '2024-05-13 12:45',
      'user': 'Scammer123',
      'action': 'Posted new listing: Fake Gold Watch',
      'type': 'listing_posted',
    },
    {
      'timestamp': '2024-05-13 11:20',
      'user': 'John Doe',
      'action': 'Sent message to Jane Smith',
      'type': 'message',
    },
    {
      'timestamp': '2024-05-13 10:00',
      'user': 'Admin',
      'action': 'System maintenance completed',
      'type': 'system',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _removeListing(String listingId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Listing?'),
        content: const Text(
          'Are you sure you want to remove this listing? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _listings.removeWhere((item) => item['id'] == listingId);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Listing removed successfully')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _banUser(String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ban User?'),
        content: const Text(
          'Are you sure you want to ban this user? They will not be able to access the platform.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final user = _users.firstWhere((u) => u['id'] == userId);
                user['status'] = 'banned';
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User banned successfully')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Ban'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        centerTitle: true,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Theme.of(context).colorScheme.primary,
          tabs: const [
            Tab(icon: Icon(Icons.shopping_bag), text: 'Listings'),
            Tab(icon: Icon(Icons.people), text: 'Users'),
            Tab(icon: Icon(Icons.history), text: 'Activities'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Listings Tab
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _listings.length,
            itemBuilder: (context, index) {
              final listing = _listings[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  listing['title'],
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Seller: ${listing['seller']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(listing['status']),
                            backgroundColor: listing['status'] == 'active'
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            labelStyle: TextStyle(
                              color: listing['status'] == 'active'
                                  ? Colors.green.shade900
                                  : Colors.red.shade900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Category: ${listing['category']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Posted: ${listing['postedDate']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _removeListing(listing['id']),
                            icon: const Icon(Icons.delete),
                            label: const Text('Remove'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Users Tab
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _users.length,
            itemBuilder: (context, index) {
              final user = _users[index];
              final isBanned = user['status'] == 'banned';
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user['name'],
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user['email'],
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(user['status'].toUpperCase()),
                            backgroundColor: isBanned
                                ? Colors.red.shade100
                                : Colors.green.shade100,
                            labelStyle: TextStyle(
                              color: isBanned
                                  ? Colors.red.shade900
                                  : Colors.green.shade900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Listings: ${user['listings']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Joined: ${user['joinDate']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: isBanned
                                ? null
                                : () => _banUser(user['id']),
                            icon: const Icon(Icons.block),
                            label: const Text('Ban'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Activities Tab
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _activities.length,
            itemBuilder: (context, index) {
              final activity = _activities[index];
              final isSystemActivity = activity['type'] == 'system';
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSystemActivity
                          ? Colors.blue.shade100
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      activity['type'] == 'listing_posted'
                          ? Icons.shopping_bag
                          : activity['type'] == 'like'
                          ? Icons.favorite
                          : activity['type'] == 'message'
                          ? Icons.message
                          : Icons.settings,
                      color: isSystemActivity ? Colors.blue : Colors.grey,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    activity['user'],
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        activity['action'],
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        activity['timestamp'],
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
