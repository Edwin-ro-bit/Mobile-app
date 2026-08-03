// import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String reviewerId;
  final String revieweeId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.reviewerId,
    required this.revieweeId,
    required this.rating,
    required this.comment,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ReviewModel.fromMap(Map<String, dynamic> map, String docId) {
    return ReviewModel(
      id: docId,
      reviewerId: map['reviewer_id'] as String,
      revieweeId: map['reviewee_id'] as String,
      rating: (map['rating'] as num).toInt(),
      comment: map['comment'] as String? ?? '',
      createdAt: map['created_at'] is DateTime ? map['created_at'] as DateTime : (map['created_at'] is String ? DateTime.parse(map['created_at'] as String) : DateTime.now()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reviewer_id': reviewerId,
      'reviewee_id': revieweeId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt,
    };
  }
}
