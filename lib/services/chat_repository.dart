import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';

/// One public room called "general". New messages arrive in real time.
class ChatRepository {
  ChatRepository(this._db, this._uid, this._name);
  final FirebaseFirestore _db;
  final String _uid;
  final String _name;

  CollectionReference<Map<String, dynamic>> get _messages =>
      _db.collection('chat').doc('general').collection('messages');

  /// Newest first, so the list can be shown from the bottom.
  Stream<List<ChatMessage>> watch() => _messages
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(ChatMessage.fromDoc).toList());

  Future<void> send(String text) => _messages.add({
        'uid': _uid,
        'sender': _name,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
}
