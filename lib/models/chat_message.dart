import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.uid,
    required this.sender,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String uid;
  final String sender;
  final String text;

  /// Null for a moment after sending, until the server sets the time.
  final DateTime? createdAt;

  factory ChatMessage.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return ChatMessage(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      sender: data['sender'] as String? ?? 'user',
      text: data['text'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
