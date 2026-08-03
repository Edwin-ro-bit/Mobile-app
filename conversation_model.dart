import 'package:cloud_firestore/cloud_firestore.dart';

class ConversationModel {
  final String id;
  final List<String> participantIds;
  final String lastMessage;
  final String lastSenderId;
  final DateTime lastMessageTime;
  final int unreadCount;
  final Map<String, dynamic> participantData;

  ConversationModel({
    required this.id,
    required this.participantIds,
    required this.lastMessage,
    required this.lastSenderId,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.participantData,
  });

  factory ConversationModel.fromMap(Map<String, dynamic> map, String id) {
    return ConversationModel(
      id: id,
      participantIds: List<String>.from(map['participant_ids'] as List? ?? []),
      lastMessage: map['last_message'] as String? ?? '',
      lastSenderId: map['last_sender_id'] as String? ?? '',
      lastMessageTime:
          (map['last_message_time'] as Timestamp?)?.toDate() ?? DateTime.now(),
      unreadCount: map['unread_count'] as int? ?? 0,
      participantData: map['participant_data'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
    'participant_ids': participantIds,
    'last_message': lastMessage,
    'last_sender_id': lastSenderId,
    'last_message_time': Timestamp.fromDate(lastMessageTime),
    'unread_count': unreadCount,
    'participant_data': participantData,
  };

  ConversationModel copyWith({
    String? id,
    List<String>? participantIds,
    String? lastMessage,
    String? lastSenderId,
    DateTime? lastMessageTime,
    int? unreadCount,
    Map<String, dynamic>? participantData,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      lastMessage: lastMessage ?? this.lastMessage,
      lastSenderId: lastSenderId ?? this.lastSenderId,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      participantData: participantData ?? this.participantData,
    );
  }
}
