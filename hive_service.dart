import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/listing_model.dart';

class HiveService {
  static const String listingsBox = 'cached_listings';
  static const String preferencesBox = 'preferences';
  static const String languageKey = 'language_code';

  Future<void> init() async {
    await Hive.openBox<Map>(listingsBox);
    await Hive.openBox<String>(preferencesBox);
  }

  Future<void> saveLanguagePreference(String languageCode) async {
    final box = Hive.box<String>(preferencesBox);
    await box.put(languageKey, languageCode);
  }

  String? getLanguagePreference() {
    try {
      final box = Hive.box<String>(preferencesBox);
      return box.get(languageKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> cacheListings(List<ListingModel> listings) async {
    final box = Hive.box<Map>(listingsBox);
    final maps = listings.map((listing) => listing.toMap()).toList();
    await box.put('listings', {'items': maps});
  }

  List<ListingModel> getCachedListings() {
    final box = Hive.box<Map>(listingsBox);
    final cached = box.get('listings');
    if (cached == null || cached['items'] == null) return <ListingModel>[];
    return List<Map<String, dynamic>>.from(cached['items']).map((map) {
      return ListingModel.fromMap(map, map['id'] as String? ?? 'cached-item');
    }).toList();
  }
}
