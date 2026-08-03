import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _mostViewedPage = 0;
  static const int _itemsPerPage = 10;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Dashboard'),
            Tab(text: 'Most Viewed'),
            Tab(text: 'Categories'),
            Tab(text: 'Status'),
            Tab(text: 'Top Sellers'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Date Range Filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectStartDate(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF00D9FF)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'From: ${_startDate.toString().split(' ')[0]}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF00D9FF),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectEndDate(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF00D9FF)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'To: ${_endDate.toString().split(' ')[0]}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF00D9FF),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDashboardTab(),
                _buildMostViewedTab(),
                _buildCategoryBreakdownTab(),
                _buildStatusBreakdownTab(),
                _buildTopSellersTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMostViewedTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Most Viewed Listings',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchMostViewedListings(page: _mostViewedPage),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    snapshot.hasError
                        ? 'Error: ${snapshot.error}'
                        : 'No data available',
                  ),
                );
              }

              final listings = snapshot.data!;
              final hasMore = snapshot.data!.length == _itemsPerPage;

              return Column(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Responsive chart height
                      double chartHeight = 300;
                      if (constraints.maxWidth < 600) {
                        chartHeight = 250; // Mobile
                      } else if (constraints.maxWidth < 900) {
                        chartHeight = 280; // Tablet
                      }

                      return SizedBox(
                        height: chartHeight,
                        child: BarChart(
                          BarChartData(
                            barGroups: List.generate(
                              listings.length,
                              (index) => BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: (listings[index]['views'] ?? 0)
                                        .toDouble(),
                                    color: const Color(0xFF00D9FF),
                                    width: 16,
                                  ),
                                ],
                              ),
                            ),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    int index = value.toInt();
                                    if (index >= 0 && index < listings.length) {
                                      String title =
                                          listings[index]['title'] ?? 'N/A';
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          title.length > 10
                                              ? '${title.substring(0, 10)}...'
                                              : title,
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    return Text('${value.toInt()}');
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: listings.length,
                    itemBuilder: (context, index) {
                      final item = listings[index];
                      final rankNumber =
                          (_mostViewedPage * _itemsPerPage) + index + 1;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(child: Text('$rankNumber')),
                          title: Text(item['title'] ?? 'Unknown'),
                          subtitle: Text('Views: ${item['views'] ?? 0}'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Pagination controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _mostViewedPage > 0
                            ? () {
                                setState(() => _mostViewedPage--);
                              }
                            : null,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Previous'),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Page ${_mostViewedPage + 1}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: hasMore
                            ? () {
                                setState(() => _mostViewedPage++);
                              }
                            : null,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Next'),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category Breakdown',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          FutureBuilder<List<PieChartSectionData>>(
            future: _fetchCategoryData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    snapshot.hasError
                        ? 'Error: ${snapshot.error}'
                        : 'No data available',
                  ),
                );
              }

              final sections = snapshot.data!;

              return Column(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Responsive chart height
                      double chartHeight = 300;
                      if (constraints.maxWidth < 600) {
                        chartHeight = 250; // Mobile
                      } else if (constraints.maxWidth < 900) {
                        chartHeight = 280; // Tablet
                      }

                      return SizedBox(
                        height: chartHeight,
                        child: PieChart(
                          PieChartData(
                            sections: sections,
                            centerSpaceRadius: 40,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  FutureBuilder<Map<String, int>>(
                    future: _fetchCategoryStats(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();

                      final stats = snapshot.data!;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: stats.length,
                        itemBuilder: (context, index) {
                          final entry = stats.entries.elementAt(index);
                          final total = stats.values.fold(0, (a, b) => a + b);
                          final percentage = (entry.value / total * 100)
                              .toStringAsFixed(1);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _getCategoryColor(index),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              title: Text(entry.key),
                              subtitle: Text('$percentage% of listings'),
                              trailing: Text(
                                '${entry.value}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchMostViewedListings({
    int page = 0,
  }) async {
    try {
      // Fetch all most viewed listings (pagination handled client-side)
      final snapshot = await FirebaseFirestore.instance
          .collection('listings')
          .orderBy('views', descending: true)
          .limit(100) // Fetch top 100 for pagination
          .get();

      final allListings = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'title': data['title'] ?? 'Unknown',
          'views': data['views'] ?? 0,
        };
      }).toList();

      // Apply client-side pagination
      final startIndex = page * _itemsPerPage;
      final endIndex = (startIndex + _itemsPerPage).clamp(
        0,
        allListings.length,
      );

      if (startIndex >= allListings.length) {
        return [];
      }

      return allListings.sublist(startIndex, endIndex);
    } catch (_) {
      return [];
    }
  }

  Future<List<PieChartSectionData>> _fetchCategoryData() async {
    try {
      final stats = await _fetchCategoryStats();
      final colors = [
        const Color(0xFF00D9FF),
        const Color(0xFF00D9FF),
        const Color(0xFF00D9FF),
        const Color(0xFF00D9FF),
        const Color(0xFF00D9FF),
        const Color(0xFF00D9FF),
      ];

      int colorIndex = 0;
      return stats.entries.map((entry) {
        final total = stats.values.fold(0, (a, b) => a + b);
        final percentage = (entry.value / total * 100);

        final section = PieChartSectionData(
          value: percentage,
          title: '${percentage.toStringAsFixed(1)}%',
          color: colors[colorIndex % colors.length],
          radius: 60,
        );

        colorIndex++;
        return section;
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, int>> _fetchCategoryStats() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('listings')
          .get();

      final stats = <String, int>{};
      for (var doc in snapshot.docs) {
        final category = doc['category'] ?? 'Uncategorized';
        stats[category] = (stats[category] ?? 0) + 1;
      }

      return stats;
    } catch (_) {
      return {};
    }
  }

  Color _getCategoryColor(int index) {
    final colors = [
      const Color(0xFF00D9FF),
      const Color(0xFF00D9FF),
      const Color(0xFF00D9FF),
      const Color(0xFF00D9FF),
      const Color(0xFF00D9FF),
      const Color(0xFF00D9FF),
    ];
    return colors[index % colors.length];
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: _endDate,
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Key Metrics',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          FutureBuilder<Map<String, dynamic>>(
            future: _fetchKeyMetrics(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData) {
                return const Center(child: Text('No data'));
              }
              final metrics = snapshot.data!;
              return GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildMetricCard(
                    'Total Users',
                    '${metrics['totalUsers'] ?? 0}',
                    Icons.people,
                    Colors.blue,
                  ),
                  _buildMetricCard(
                    'Active Listings',
                    '${metrics['activeListings'] ?? 0}',
                    Icons.store,
                    Colors.green,
                  ),
                  _buildMetricCard(
                    'Total Revenue',
                    'TZS ${metrics['totalRevenue'] ?? 0}k',
                    Icons.trending_up,
                    const Color(0xFF00D9FF),
                  ),
                  _buildMetricCard(
                    'Sold Listings',
                    '${metrics['soldListings'] ?? 0}',
                    Icons.check_circle,
                    Colors.orange,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, color.withAlpha((0.1 * 255).round())],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBreakdownTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Listings Status Breakdown',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          FutureBuilder<List<PieChartSectionData>>(
            future: _fetchStatusData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Text(
                    snapshot.hasError ? 'Error: ${snapshot.error}' : 'No data',
                  ),
                );
              }
              final sections = snapshot.data!;
              return Column(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      double chartHeight = 300;
                      if (constraints.maxWidth < 600) {
                        chartHeight = 250;
                      } else if (constraints.maxWidth < 900) {
                        chartHeight = 280;
                      }
                      return SizedBox(
                        height: chartHeight,
                        child: PieChart(
                          PieChartData(
                            sections: sections,
                            centerSpaceRadius: 40,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  FutureBuilder<Map<String, int>>(
                    future: _fetchStatusStats(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();
                      final stats = snapshot.data!;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: stats.length,
                        itemBuilder: (context, index) {
                          final entry = stats.entries.elementAt(index);
                          final total = stats.values.fold(0, (a, b) => a + b);
                          final percentage = (entry.value / total * 100)
                              .toStringAsFixed(1);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _getStatusColor(entry.key),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              title: Text(entry.key),
                              subtitle: Text('$percentage% of listings'),
                              trailing: Text(
                                '${entry.value}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTopSellersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Sellers Leaderboard',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchTopSellers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Text(
                    snapshot.hasError
                        ? 'Error: ${snapshot.error}'
                        : 'No sellers yet',
                  ),
                );
              }
              final sellers = snapshot.data!;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sellers.length,
                itemBuilder: (context, index) {
                  final seller = sellers[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            const Color(0xFF00D9FF).withAlpha(13),
                          ],
                        ),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF00D9FF),
                                const Color(0xFF0D7377),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          seller['sellerName'] ?? 'Unknown',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${seller['listingsCount'] ?? 0} listings',
                        ),
                        trailing: Text(
                          'TZS ${seller['totalRevenue'] ?? 0}k',
                          style: const TextStyle(
                            color: Color(0xFF00D9FF),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>> _fetchKeyMetrics() async {
    try {
      final usersSnap = await FirebaseFirestore.instance
          .collection('users')
          .get();
      final totalUsers = usersSnap.docs.length;

      final listingsSnap = await FirebaseFirestore.instance
          .collection('listings')
          .get();
      int activeListings = 0;
      int soldListings = 0;
      double totalRevenue = 0;

      for (var doc in listingsSnap.docs) {
        if (doc['status'] == 'active') {
          activeListings++;
        } else if (doc['status'] == 'sold') {
          soldListings++;
        }
        totalRevenue += (doc['price_tzs'] ?? 0.0).toDouble();
      }

      return {
        'totalUsers': totalUsers,
        'activeListings': activeListings,
        'soldListings': soldListings,
        'totalRevenue': (totalRevenue / 1000).toStringAsFixed(0),
      };
    } catch (_) {
      return {};
    }
  }

  Future<List<PieChartSectionData>> _fetchStatusData() async {
    try {
      final stats = await _fetchStatusStats();
      final colors = [
        const Color(0xFF00D9FF),
        Colors.green,
        Colors.orange,
        Colors.red,
      ];

      int colorIndex = 0;
      return stats.entries.map((entry) {
        final total = stats.values.fold(0, (a, b) => a + b);
        final percentage = (entry.value / total * 100);

        final section = PieChartSectionData(
          value: percentage,
          title: '${percentage.toStringAsFixed(1)}%',
          color: colors[colorIndex % colors.length],
          radius: 60,
        );

        colorIndex++;
        return section;
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, int>> _fetchStatusStats() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('listings')
          .get();

      final stats = <String, int>{};
      for (var doc in snapshot.docs) {
        final status = doc['status'] ?? 'unknown';
        stats[status] = (stats[status] ?? 0) + 1;
      }

      return stats;
    } catch (_) {
      return {};
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF00D9FF);
      case 'sold':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'removed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<List<Map<String, dynamic>>> _fetchTopSellers() async {
    try {
      final sellersMap = <String, Map<String, dynamic>>{};

      final listingsSnap = await FirebaseFirestore.instance
          .collection('listings')
          .get();

      for (var doc in listingsSnap.docs) {
        final sellerId = doc['seller_id'] ?? '';
        if (sellerId.isEmpty) continue;

        if (!sellersMap.containsKey(sellerId)) {
          sellersMap[sellerId] = {
            'seller_id': sellerId,
            'listingsCount': 0,
            'totalRevenue': 0.0,
            'sellerName': '',
          };
        }

        sellersMap[sellerId]!['listingsCount']++;
        sellersMap[sellerId]!['totalRevenue'] += (doc['price_tzs'] ?? 0.0)
            .toDouble();
      }

      // Fetch seller names
      for (var entry in sellersMap.entries) {
        try {
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(entry.key)
              .get();
          if (userDoc.exists) {
            entry.value['sellerName'] = userDoc['name'] ?? 'Unknown';
          }
        } catch (_) {}
      }

      final sellers = sellersMap.values.toList();
      // Sort by revenue descending
      sellers.sort(
        (a, b) => (b['totalRevenue'] as double).compareTo(
          a['totalRevenue'] as double,
        ),
      );

      // Convert revenue to thousands and take top 10
      return sellers.take(10).map((seller) {
        return {
          ...seller,
          'totalRevenue': (seller['totalRevenue'] / 1000).toStringAsFixed(0),
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
