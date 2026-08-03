import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/listing_model.dart';

class CacheService {
  static const String _listingsBox = 'listings_cache';
  static const String _cacheTimestampKey = 'cache_timestamp';

  late Box<dynamic> _listingsCache;
  bool _isInitialized = false;

  /// Initialize Hive and open the listings cache box
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await Hive.initFlutter();
      _listingsCache = await Hive.openBox(_listingsBox);
      _isInitialized = true;
    } catch (_) {
      rethrow;
    }
  }

  /// Save listings to local cache
  Future<void> cacheListings(List<ListingModel> listings) async {
    if (!_isInitialized) await initialize();

    try {
      // Convert listings to maps for storage
      final listingsData = listings.map((listing) => listing.toMap()).toList();

      // Store listings
      await _listingsCache.put('listings', listingsData);

      // Store timestamp
      await _listingsCache.put(
        _cacheTimestampKey,
        DateTime.now().toIso8601String(),
      );
    } catch (_) {}
  }

  /// Retrieve cached listings
  Future<List<ListingModel>> getCachedListings() async {
    if (!_isInitialized) await initialize();

    try {
      final listingsData = _listingsCache.get('listings');

      if (listingsData == null) {
        return [];
      }

      // Convert maps back to ListingModel objects
      final listings = (listingsData as List).cast<Map<dynamic, dynamic>>().map(
        (data) {
          final mapData = Map<String, dynamic>.from(data);
          final docId = mapData['id'] as String? ?? 'unknown';
          return ListingModel.fromMap(mapData, docId);
        },
      ).toList();

      return listings;
    } catch (_) {
      return [];
    }
  }

  /// Get cache timestamp
  Future<DateTime?> getCacheTimestamp() async {
    if (!_isInitialized) await initialize();

    try {
      final timestamp = _listingsCache.get(_cacheTimestampKey);
      if (timestamp != null) {
        return DateTime.parse(timestamp as String);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Check if cache is still valid (within 1 hour)
  Future<bool> isCacheValid() async {
    final timestamp = await getCacheTimestamp();
    if (timestamp == null) return false;

    final duration = DateTime.now().difference(timestamp);
    return duration.inHours < 1;
  }

  /// Clear all cached listings
  Future<void> clearCache() async {
    if (!_isInitialized) await initialize();

    try {
      await _listingsCache.delete('listings');
      await _listingsCache.delete(_cacheTimestampKey);
    } catch (_) {}
  }

  /// Get cache info for debugging
  Future<Map<String, dynamic>> getCacheInfo() async {
    if (!_isInitialized) await initialize();

    try {
      final listingsData = _listingsCache.get('listings');
      final timestamp = await getCacheTimestamp();

      return {
        'cached_items': listingsData != null
            ? (listingsData as List).length
            : 0,
        'last_updated': timestamp?.toString() ?? 'Never',
        'is_valid': await isCacheValid(),
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}
