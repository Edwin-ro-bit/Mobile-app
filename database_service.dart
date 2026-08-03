import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/listing_model.dart';
import 'cache_service.dart';
import 'connectivity_service.dart';

/// Database initialization and structure setup for Firestore
class DatabaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CacheService _cacheService = CacheService();
  static final ConnectivityService _connectivityService = ConnectivityService();

  /// Initialize Firestore database with collections and indexes
  static Future<void> initializeDatabase() async {
    try {
      // Create root collections if they don't exist
      await _createCollectionsIfNeeded();

      // Initialize caching services
      await _cacheService.initialize();
      await _connectivityService.initialize();
    } catch (_) {
      // Firestore initialization issues are intentionally ignored during startup.
    }
  }

  /// Create collections structure
  static Future<void> _createCollectionsIfNeeded() async {
    try {
      // Check if collections exist by trying to read them
      await _firestore.collection('users').limit(1).get();
      await _firestore.collection('listings').limit(1).get();
      await _firestore.collection('chats').limit(1).get();
    } catch (_) {
      // Collection checks can fail if permissions or connectivity are unavailable.
    }
  }

  /// Create a new user document in Firestore
  static Future<void> createUserDocument({
    required String uid,
    required String name,
    required String email,
    required String university,
    String? studentId,
    String? phone,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'university': university,
        'studentId': studentId ?? '',
        'phone': phone ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'ratings': 0.0,
        'totalRatings': 0,
        'profilePhotoUrl': '',
        'isVerified': false,
        'status': 'active',
        'isAdmin': false,
      }, SetOptions(merge: true));
    } catch (_) {
      rethrow;
    }
  }

  /// Add a listing to Firestore
  static Future<String> addListing({
    required String userId,
    required String name,
    required String description,
    required double price,
    required List<String> imageUrls,
    required String university,
    required String category,
    required String condition,
  }) async {
    try {
      final docRef = await _firestore.collection('listings').add({
        'title': name,
        'description': description,
        'price_tzs': price.toInt(),
        'images': imageUrls,
        'seller_id': userId,
        'category': category,
        'condition': condition,
        'location': university,
        'status': 'active',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        'university': university,
        'likes': 0,
        'rating': 0.0,
        'total_ratings': 0,
        'views': 0,
        'saved_by': [],
      });
      return docRef.id;
    } catch (_) {
      rethrow;
    }
  }

  /// Get all listings for a university
  static Stream<QuerySnapshot> getUniversityListings(String university) {
    return _firestore
        .collection('listings')
        .where('university', isEqualTo: university)
        .where('status', isEqualTo: 'active')
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  /// Get listings by user
  static Stream<QuerySnapshot> getUserListings(String userId) {
    return _firestore
        .collection('listings')
        .where('seller_id', isEqualTo: userId)
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  /// Search listings by name (simple keyword search)
  static Future<QuerySnapshot> searchListings(
    String keyword,
    String university,
  ) async {
    try {
      return await _firestore
          .collection('listings')
          .where('university', isEqualTo: university)
          .where('status', isEqualTo: 'active')
          .orderBy('title')
          .startAt([keyword])
          .endAt(['$keyword\uf8ff'])
          .get();
    } catch (_) {
      rethrow;
    }
  }

  /// Get all active listings (for home page)
  static Stream<QuerySnapshot> getAllListings() {
    return _firestore
        .collection('listings')
        .orderBy('created_at', descending: true)
        .limit(100)
        .snapshots();
  }

  /// Delete all old test listings (with wrong field names)
  /// This cleans up listings that were saved before field name fixes
  static Future<void> deleteOldTestListings() async {
    try {
      // Get all listings and filter locally for old/invalid ones
      final allListings = await _firestore.collection('listings').get();

      for (var doc in allListings.docs) {
        final data = doc.data();
        // Check if it has old field names or missing required fields
        if (data.containsKey('name') ||
            !data.containsKey('title') ||
            !data.containsKey('price_tzs') ||
            !data.containsKey('images') ||
            !data.containsKey('seller_id')) {
          await doc.reference.delete();
        }
      }
    } catch (_) {
      rethrow;
    }
  }

  /// Create or update a chat message
  static Future<void> sendChatMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String message,
  }) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add({
            'senderId': senderId,
            'senderName': senderName,
            'message': message,
            'timestamp': FieldValue.serverTimestamp(),
            'isRead': false,
          });

      // Update chat last message
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessage': message,
        'lastMessageTime': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      rethrow;
    }
  }

  /// Get chat messages
  static Stream<QuerySnapshot> getChatMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  /// Like/unlike a listing
  static Future<void> toggleLikeOnListing(
    String listingId,
    String userId,
  ) async {
    try {
      final listingRef = _firestore.collection('listings').doc(listingId);
      final userSavesRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('savedListings')
          .doc(listingId);

      final listing = await listingRef.get();
      if (listing.exists) {
        final savedBy = List<String>.from(listing['savedBy'] ?? []);
        if (savedBy.contains(userId)) {
          savedBy.remove(userId);
          await userSavesRef.delete();
        } else {
          savedBy.add(userId);
          await userSavesRef.set({'likedAt': FieldValue.serverTimestamp()});
        }
        await listingRef.update({'savedBy': savedBy});
      }
    } catch (_) {
      rethrow;
    }
  }

  /// Add a rating to a user
  static Future<void> rateUser({
    required String userId,
    required double rating,
    required String comment,
    required String reviewerId,
  }) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('ratings')
          .add({
            'rating': rating,
            'comment': comment,
            'reviewerId': reviewerId,
            'timestamp': FieldValue.serverTimestamp(),
          });

      // Update user's average rating
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        final totalRatings = (userDoc['totalRatings'] ?? 0) as int;
        final currentRating = (userDoc['ratings'] ?? 0.0) as double;
        final newAverage =
            (currentRating * totalRatings + rating) / (totalRatings + 1);

        await _firestore.collection('users').doc(userId).update({
          'ratings': newAverage,
          'totalRatings': totalRatings + 1,
        });
      }
    } catch (_) {
      rethrow;
    }
  }

  /// Get user saved listings
  static Stream<QuerySnapshot> getSavedListings(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('savedListings')
        .snapshots();
  }

  /// Delete a listing
  static Future<void> deleteListing(String listingId) async {
    try {
      await _firestore.collection('listings').doc(listingId).delete();
    } catch (e) {
      rethrow;
    }
  }

  /// Update listing
  static Future<void> updateListing(
    String listingId, {
    required String name,
    required String description,
    required double price,
  }) async {
    try {
      await _firestore.collection('listings').doc(listingId).update({
        'name': name,
        'description': description,
        'price': price,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Get or create a conversation between two users
  static Future<String> getOrCreateConversation({
    required String userId,
    required String otherUserId,
    required String otherUserName,
  }) async {
    try {
      // Create a consistent conversation ID (alphabetical order)
      final ids = [userId, otherUserId]..sort();
      final conversationId = '${ids[0]}_${ids[1]}';

      final convoRef = _firestore
          .collection('conversations')
          .doc(conversationId);
      final convoDoc = await convoRef.get();

      if (!convoDoc.exists) {
        // Create new conversation
        await convoRef.set({
          'participant_ids': [userId, otherUserId],
          'participant_data': {
            userId: {
              'name': '', // Will be fetched from auth
              'id': userId,
            },
            otherUserId: {'name': otherUserName, 'id': otherUserId},
          },
          'last_message': '',
          'last_sender_id': '',
          'last_message_time': FieldValue.serverTimestamp(),
          'unread_count': 0,
          'created_at': FieldValue.serverTimestamp(),
        });
      }

      return conversationId;
    } catch (e) {
      rethrow;
    }
  }

  /// Send a message in a conversation
  static Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String content,
  }) async {
    try {
      // Add message to messages subcollection
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .add({
            'sender_id': senderId,
            'sender_name': senderName,
            'content': content,
            'created_at': FieldValue.serverTimestamp(),
            'is_read': false,
          });

      // Update conversation with latest message
      await _firestore.collection('conversations').doc(conversationId).update({
        'last_message': content,
        'last_sender_id': senderId,
        'last_message_time': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Get messages stream for a conversation
  static Stream<QuerySnapshot> getMessages(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('created_at', descending: false)
        .snapshots();
  }

  /// Get user conversations list
  static Stream<QuerySnapshot> getUserConversations(String userId) {
    return _firestore
        .collection('conversations')
        .where('participant_ids', arrayContains: userId)
        .orderBy('last_message_time', descending: true)
        .snapshots();
  }

  /// Mark message as read
  static Future<void> markMessageAsRead({
    required String conversationId,
    required String messageId,
  }) async {
    try {
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .doc(messageId)
          .update({'is_read': true});

      /// Delete a conversation
    } catch (_) {
      // Ignore read marker update failures.
    }
  }

  /// Delete a conversation
  static Future<void> deleteConversation(String conversationId) async {
    try {
      // Delete all messages first
      final messagesSnapshot = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .get();

      for (var doc in messagesSnapshot.docs) {
        await doc.reference.delete();
      }

      // Delete conversation
      await _firestore.collection('conversations').doc(conversationId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================================
  // OFFLINE CACHING METHODS
  // ============================================================================

  /// Fetch all listings from Firestore and cache them
  /// Returns cached data on network error
  static Future<List<ListingModel>> getAllListingsWithCache() async {
    try {
      if (_connectivityService.isOffline) {
        return await _cacheService.getCachedListings();
      }

      // Fetch from Firestore
      final snapshot = await _firestore
          .collection('listings')
          .orderBy('created_at', descending: true)
          .limit(100)
          .get();

      final listings = snapshot.docs
          .map((doc) => ListingModel.fromMap(doc.data(), doc.id))
          .toList();

      // Cache the listings
      await _cacheService.cacheListings(listings);

      return listings;
    } catch (e) {
      // Return cached listings on error
      return await _cacheService.getCachedListings();
    }
  }

  /// Get cached listings directly
  static Future<List<ListingModel>> getCachedListings() async {
    return await _cacheService.getCachedListings();
  }

  /// Get cache information (for debugging/UI)
  static Future<Map<String, dynamic>> getCacheInfo() async {
    return await _cacheService.getCacheInfo();
  }

  /// Clear cache manually
  static Future<void> clearListingsCache() async {
    await _cacheService.clearCache();
  }

  /// Check if device is currently online
  static bool isOnline() {
    return _connectivityService.isOnline;
  }

  /// Check if device is currently offline
  static bool isOffline() {
    return _connectivityService.isOffline;
  }

  /// Increment view count for a listing
  static Future<void> incrementListingViews(String listingId) async {
    try {
      await _firestore.collection('listings').doc(listingId).update({
        'views': FieldValue.increment(1),
      });
    } catch (_) {
      // Ignore view count update failures.
    }
  }

  /// Validate category (returns true if valid)
  static bool isValidCategory(String category) {
    const validCategories = [
      'Electronics',
      'Books',
      'Furniture',
      'Clothing',
      'Accessories',
      'Sports',
      'Home & Kitchen',
      'Other',
    ];
    return validCategories.contains(category);
  }

  /// Validate condition (returns true if valid)
  static bool isValidCondition(String condition) {
    const validConditions = ['New', 'Like New', 'Good', 'Fair', 'For Parts'];
    return validConditions.contains(condition);
  }

  /// Get valid categories list
  static List<String> getValidCategories() {
    return const [
      'Electronics',
      'Books',
      'Furniture',
      'Clothing',
      'Accessories',
      'Sports',
      'Home & Kitchen',
      'Other',
    ];
  }

  /// Get valid conditions list
  static List<String> getValidConditions() {
    return const ['New', 'Like New', 'Good', 'Fair', 'For Parts'];
  }
}
