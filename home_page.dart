import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/app_strings.dart';
import '../../../domain/models/listing_model.dart';
import '../../../data/services/database_service.dart';
import '../../providers/auth_provider.dart';
import '../auth/register_page.dart';
import '../listing/listing_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  // Like tracking: Map of listing ID to list of users who liked it
  final Map<String, List<String>> _likedBy = {};
  final Set<String> _currentUserLikes = {};

  // Offline support
  late Future<List<ListingModel>> _listingsFuture;

  static const List<String> _categories = [
    'All',
    'Electronics',
    'Books',
    'Accommodation',
    'Fashion',
  ];

  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
    // Initialize the listings future
    _listingsFuture = DatabaseService.getAllListingsWithCache();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ListingModel> _filterListings(List<ListingModel> listings) {
    List<ListingModel> filtered = listings;

    // Apply category filter
    if (_selectedCategory != 'All') {
      filtered = filtered
          .where((item) => item.category == _selectedCategory)
          .toList();
    }

    // Apply search filter
    final searchQuery = _searchController.text.toLowerCase();
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((item) {
        return item.title.toLowerCase().contains(searchQuery) ||
            item.description.toLowerCase().contains(searchQuery);
      }).toList();
    }

    return filtered;
  }

  void _toggleLike(String listingId) {
    setState(() {
      if (_currentUserLikes.contains(listingId)) {
        _currentUserLikes.remove(listingId);
        _likedBy[listingId]?.remove('You');
      } else {
        _currentUserLikes.add(listingId);
        _likedBy.putIfAbsent(listingId, () => []);
        _likedBy[listingId]!.insert(0, 'You');
      }
    });
  }

  void _handleAddToCart(ListingModel listing) {
    final auth = context.read<AuthProvider>();
    if (!auth.isSignedIn) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const RegisterPage()));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${listing.title} added to cart'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Refresh listings from Firestore
  Future<void> _refreshListings() async {
    setState(() {
      _listingsFuture = DatabaseService.getAllListingsWithCache();
    });

    try {
      await _listingsFuture;
    } finally {
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLargeScreen = screenSize.width >= 900;
    final isMediumScreen = screenSize.width >= 600;

    // Responsive padding - minimal for free appearance
    final horizontalPadding = isLargeScreen
        ? 24.0
        : isMediumScreen
        ? 12.0
        : 8.0;
    final verticalPadding = 0.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.02 * 255).round()),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.text(context, 'welcomeBack'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search items...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(
                            category,
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: isSelected,
                          visualDensity: VisualDensity.compact,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = selected ? category : 'All';
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Offline mode indicator
          if (DatabaseService.isOffline())
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade700),
              ),
              child: Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.amber.shade700, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Offline Mode - Showing Cached Listings',
                    style: TextStyle(
                      color: Colors.amber.shade900,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<ListingModel>>(
              future: _listingsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text('Error: ${snapshot.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _refreshListings,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final listings = snapshot.data ?? [];
                final filteredListings = _filterListings(listings);

                if (filteredListings.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No listings available yet.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Pull down to refresh or add a listing.',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _refreshListings,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refreshListings,
                  child: _buildResponsiveListings(context, filteredListings),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build responsive listings grid based on screen size
  Widget _buildResponsiveListings(
    BuildContext context,
    List<ListingModel> listings,
  ) {
    final screenSize = MediaQuery.of(context).size;
    final isLargeScreen = screenSize.width >= 900;
    final isMediumScreen = screenSize.width >= 600;

    double spacing;

    if (isLargeScreen) {
      // Desktop: 3 columns
      spacing = 12;
    } else if (isMediumScreen) {
      // Tablet: 2 columns
      spacing = 10;
    } else {
      // Mobile: 1 column (use ListView for better performance)
      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        itemCount: listings.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 8, right: 8),
            child: _buildListingCard(context, listings[index]),
          );
        },
      );
    }

    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: isLargeScreen ? 0 : 4),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: isLargeScreen ? 400 : 350,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
      ),
      itemCount: listings.length,
      itemBuilder: (context, index) {
        return _buildListingCard(context, listings[index]);
      },
    );
  }

  /// Build a single listing card widget
  Widget _buildListingCard(BuildContext context, ListingModel listing) {
    final screenSize = MediaQuery.of(context).size;
    final isLargeScreen = screenSize.width >= 900;
    final isMediumScreen = screenSize.width >= 600;

    final imageHeight = isLargeScreen
        ? 200.0
        : isMediumScreen
        ? 180.0
        : 220.0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ListingDetailPage(listing: listing),
          ),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: imageHeight,
              width: double.infinity,
              child: Stack(
                children: [
                  if (listing.images.isNotEmpty)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: listing.images[0],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: imageHeight,
                        placeholder: (context, url) => Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey.shade300,
                          child: const Center(
                            child: Icon(Icons.broken_image, size: 32),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(Icons.image_not_supported, size: 36),
                      ),
                    ),
                  if (listing.images.length > 1)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.layers,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${listing.images.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 24,
                    child: Text(
                      listing.title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'TZS ${listing.priceTzs}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  if (![
                    'others',
                    'other',
                  ].contains(listing.category.toLowerCase()))
                    Chip(
                      label: Text(
                        listing.category,
                        style: const TextStyle(fontSize: 10),
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.start,
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      SizedBox(
                        height: 26,
                        child: ActionChip(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 0,
                          ),
                          label: const Text(
                            'Like',
                            style: TextStyle(fontSize: 10),
                          ),
                          avatar: Icon(
                            _currentUserLikes.contains(listing.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.red,
                            size: 14,
                          ),
                          backgroundColor:
                              _currentUserLikes.contains(listing.id)
                              ? Colors.red.shade50
                              : Colors.grey.shade200,
                          labelStyle: TextStyle(
                            color: _currentUserLikes.contains(listing.id)
                                ? Colors.red
                                : Colors.black87,
                            fontSize: 10,
                          ),
                          onPressed: () => _toggleLike(listing.id),
                        ),
                      ),
                      SizedBox(
                        height: 26,
                        child: ActionChip(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 0,
                          ),
                          label: const Text(
                            'View',
                            style: TextStyle(fontSize: 10),
                          ),
                          avatar: const Icon(Icons.remove_red_eye, size: 14),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ListingDetailPage(listing: listing),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        height: 26,
                        child: ActionChip(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 0,
                          ),
                          label: const Text(
                            'Cart',
                            style: TextStyle(fontSize: 10),
                          ),
                          avatar: const Icon(Icons.shopping_cart, size: 14),
                          onPressed: () => _handleAddToCart(listing),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
