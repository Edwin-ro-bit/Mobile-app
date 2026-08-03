class ChatRoomModel {
  final String id;
  final String listingId;
  final String buyerId;
  final String sellerId;
  final String lastMessage;
  final DateTime updatedAt;

  ChatRoomModel({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.sellerId,
    required this.lastMessage,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory ChatRoomModel.fromMap(Map<String, dynamic> map, String docId) {
    return ChatRoomModel(
      id: docId,
      listingId: map['listing_id'] as String,
      buyerId: map['buyer_id'] as String,
      sellerId: map['seller_id'] as String,
      lastMessage: map['last_message'] as String? ?? '',
      updatedAt: map['updated_at'] is DateTime ? map['updated_at'] as DateTime : (map['updated_at'] is String ? DateTime.parse(map['updated_at'] as String) : DateTime.now()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'listing_id': listingId,
      'buyer_id': buyerId,
      'seller_id': sellerId,
      'last_message': lastMessage,
      'updated_at': updatedAt,
    };
  }
}
