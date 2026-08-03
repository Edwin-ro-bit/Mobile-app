// import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final bool read;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    this.read = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ChatMessageModel.fromMap(Map<String, dynamic> map, String docId) {
    return ChatMessageModel(
      id: docId,
      senderId: map['sender_id'] as String,
      text: map['text'] as String,
      read: map['read'] as bool? ?? false,
      createdAt: map['created_at'] is DateTime ? map['created_at'] as DateTime : (map['created_at'] is String ? DateTime.parse(map['created_at'] as String) : DateTime.now()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sender_id': senderId,
      'text': text,
      'read': read,
      'created_at': createdAt,
    };
  }
}
