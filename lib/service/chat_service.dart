import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> getOrCreateChatId(String peerId) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    List<String> ids = [currentUserId, peerId];
    ids.sort();
    String chatId = ids.join('_');

    final chatRef = _firestore.collection('chats').doc(chatId);
    final chatDoc = await chatRef.get();

    if (!chatDoc.exists) {
      await chatRef.set({
        'participants': [currentUserId, peerId],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return chatId;
  }

  Future<bool> areFriends(String peerId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final querySnapshot = await _firestore.collection('friends')
        .where('users', arrayContains: uid)
        .get();

    return querySnapshot.docs.any((doc) => (doc['users'] as List).contains(peerId));
  }

  // ADD THIS METHOD to check for pending status
  Future<bool> hasPendingRequest(String peerId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await _firestore.collection('friend_requests')
        .where('from', isEqualTo: uid)
        .where('to', isEqualTo: peerId)
        .where('status', isEqualTo: 'pending')
        .get();

    return snapshot.docs.isNotEmpty;
  }

  Future<void> sendFriendRequest(String peerId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final existing = await _firestore.collection('friend_requests')
        .where('from', isEqualTo: uid)
        .where('to', isEqualTo: peerId)
        .where('status', isEqualTo: 'pending')
        .get();

    if (existing.docs.isEmpty) {
      await _firestore.collection('friend_requests').add({
        'from': uid,
        'to': peerId,
        'status': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }
}