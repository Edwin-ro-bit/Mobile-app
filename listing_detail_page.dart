import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/app_strings.dart';
import '../../../domain/models/listing_model.dart';
import '../../../domain/models/user_model.dart';
import '../../../domain/models/conversation_model.dart';
import '../../../data/services/database_service.dart';
import '../../providers/auth_provider.dart';
import '../chats/chat_detail_page.dart';

class ListingDetailPage extends StatefulWidget {
  final ListingModel listing;
  final UserModel? seller;

  const ListingDetailPage({super.key, required this.listing, this.seller});

  @override
  State<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends State<ListingDetailPage> {
  int _currentImageIndex = 0;
  late PageController _pageController;
  UserModel? _sellerData;
  bool _isLoadingSeller = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadSellerData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadSellerData() async {
    if (widget.seller != null) {
      _sellerData = widget.seller;
      return;
    }

    setState(() => _isLoadingSeller = true);
    try {
      final sellerDocs = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.listing.sellerId)
          .get();

      if (sellerDocs.exists) {
        setState(() {
          _sellerData = UserModel.fromMap(sellerDocs.data() ?? {});
        });
      }
    } finally {
      setState(() => _isLoadingSeller = false);
    }
  }

  Future<void> _startChat() async {
    try {
      final auth = context.read<AuthProvider>();

      if (auth.user.uid == widget.listing.sellerId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("You can't chat with yourself")),
        );
        return;
      }

      final conversationId = await DatabaseService.getOrCreateConversation(
        userId: auth.user.uid,
        otherUserId: widget.listing.sellerId,
        otherUserName: _sellerData?.name ?? 'Seller',
      );

      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatDetailPage(
              conversation: ConversationModel(
                id: conversationId,
                participantIds: [auth.user.uid, widget.listing.sellerId],
                lastMessage: '',
                lastSenderId: '',
                lastMessageTime: DateTime.now(),
                unreadCount: 0,
                participantData: {
                  auth.user.uid: {'name': auth.user.name, 'id': auth.user.uid},
                  widget.listing.sellerId: {
                    'name': _sellerData?.name ?? 'Seller',
                    'id': widget.listing.sellerId,
                  },
                },
              ),
              otherUserId: widget.listing.sellerId,
              otherUserName: _sellerData?.name ?? 'Seller',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error starting chat: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isMobile = screenSize.width < 600;
    final isTablet = screenSize.width >= 600 && screenSize.width < 1200;
    final imageHeight = isMobile ? 300.0 : (isTablet ? 400.0 : 500.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.text(context, 'listingDetails')),
        elevation: 0,
      ),
      body: isMobile
          ? _buildMobileLayout(context, imageHeight)
          : (isTablet
                ? _buildTabletLayout(context, imageHeight)
                : _buildDesktopLayout(context, imageHeight)),
    );
  }

  /// Mobile layout (full width, vertical stacking)
  Widget _buildMobileLayout(BuildContext context, double imageHeight) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageCarousel(imageHeight),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildDetailsColumn(context),
          ),
        ],
      ),
    );
  }

  /// Tablet layout (split view)
  Widget _buildTabletLayout(BuildContext context, double imageHeight) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageCarousel(imageHeight),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildDetailsColumn(context),
          ),
        ],
      ),
    );
  }

  /// Desktop layout (side-by-side)
  Widget _buildDesktopLayout(BuildContext context, double imageHeight) {
    return SingleChildScrollView(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(flex: 1, child: _buildImageCarousel(imageHeight)),
          Flexible(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _buildDetailsColumn(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Image carousel widget
  Widget _buildImageCarousel(double imageHeight) {
    return Column(
      children: [
        if (widget.listing.images.isNotEmpty)
          Stack(
            children: [
              SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentImageIndex = index);
                  },
                  itemCount: widget.listing.images.length,
                  itemBuilder: (context, index) {
                    return Image.network(
                      widget.listing.images[index],
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade300,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_not_supported,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Image failed to load',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (widget.listing.images.length > 1)
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha((0.6 * 255).round()),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_currentImageIndex + 1}/${widget.listing.images.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          )
        else
          Container(
            width: double.infinity,
            height: imageHeight,
            color: Colors.grey.shade200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    'No images available',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Details column widget
  Widget _buildDetailsColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title and price
        Text(
          widget.listing.title.isEmpty ? 'No Title' : widget.listing.title,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          widget.listing.priceTzs > 0
              ? 'TZS ${widget.listing.priceTzs.toStringAsFixed(0)}'
              : 'Price not available',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Category and condition
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.listing.category.isEmpty
                    ? 'Uncategorized'
                    : widget.listing.category,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.listing.condition.isEmpty
                    ? 'Unknown'
                    : widget.listing.condition,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Description
        Text(
          AppStrings.text(context, 'description'),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          widget.listing.description.isEmpty
              ? 'No description available'
              : widget.listing.description,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),

        // Seller info
        if (_isLoadingSeller)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_sellerData != null)
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blue.shade400,
                    child: Text(
                      _sellerData!.name.isNotEmpty
                          ? _sellerData!.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _sellerData!.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          _sellerData!.university,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Seller information not available',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),

        const SizedBox(height: 24),

        // Action buttons
        SizedBox(
          width: double.infinity,
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _startChat,
                  icon: const Icon(Icons.message),
                  label: Text(AppStrings.text(context, 'chatWithSeller')),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 50,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppStrings.text(context, 'addToFavorites'),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    foregroundColor: Colors.black,
                  ),
                  child: const Icon(Icons.favorite_border),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
