// import 'package:cloud_firestore/cloud_firestore.dart';

enum ListingStatus { active, pending, sold, removed }

class ListingModel {
  final String id;
  final String title;
  final String description;
  final int priceTzs;
  final String category;
  final String condition;
  final String location;
  final List<String> images;
  final String sellerId;
  final ListingStatus status;
  final DateTime createdAt;

  ListingModel({
    required this.id,
    required this.title,
    required this.description,
    required this.priceTzs,
    required this.category,
    required this.condition,
    required this.location,
    required this.images,
    required this.sellerId,
    this.status = ListingStatus.active,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ListingModel.fromMap(Map<String, dynamic> map, String docId) {
    try {
      final listing = ListingModel(
        id: docId,
        title: (map['title'] ?? 'No Title') as String,
        description:
            (map['description'] ?? 'No description available') as String,
        priceTzs: (map['price_tzs'] as num?)?.toInt() ?? 0,
        category: (map['category'] ?? 'Uncategorized') as String,
        condition: (map['condition'] ?? 'Unknown') as String,
        location: (map['location'] ?? 'Unknown') as String,
        images: List<String>.from(map['images'] ?? <String>[]),
        sellerId: (map['seller_id'] ?? '') as String,
        status: _statusFromString(map['status'] as String? ?? 'active'),
        createdAt: map['created_at'] is DateTime
            ? map['created_at'] as DateTime
            : (map['created_at'] is String
                  ? DateTime.parse(map['created_at'] as String)
                  : DateTime.now()),
      );
      return listing;
    } catch (_) {
      rethrow;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'price_tzs': priceTzs,
      'category': category,
      'condition': condition,
      'location': location,
      'images': images,
      'seller_id': sellerId,
      'status': _statusToString(status),
      'created_at': createdAt,
    };
  }

  static ListingStatus _statusFromString(String status) {
    switch (status) {
      case 'pending':
        return ListingStatus.pending;
      case 'sold':
        return ListingStatus.sold;
      case 'removed':
        return ListingStatus.removed;
      default:
        return ListingStatus.active;
    }
  }

  static String _statusToString(ListingStatus status) {
    return status.name;
  }

  ListingModel copyWith({
    String? title,
    String? description,
    int? priceTzs,
    String? category,
    String? condition,
    String? location,
    List<String>? images,
    ListingStatus? status,
  }) {
    return ListingModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priceTzs: priceTzs ?? this.priceTzs,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      location: location ?? this.location,
      images: images ?? this.images,
      sellerId: sellerId,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
