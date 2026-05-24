import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ── Models ───────────────────────────────────────────────────────────────────
class CommunityPost {
  final String id;
  final String uid; // Author's Unique ID
  final String username;
  final String userAvatar;
  final DateTime timestamp;
  final String content;
  int likes;
  bool isLiked;
  final String? attachedMediaTitle;
  final String? attachedMediaImage;
  final String? mediaType;

  CommunityPost({
    required this.id,
    required this.uid,
    required this.username,
    required this.userAvatar,
    required this.timestamp,
    required this.content,
    required this.likes,
    this.isLiked = false,
    this.attachedMediaTitle,
    this.attachedMediaImage,
    this.mediaType,
  });

  factory CommunityPost.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final List likedBy = data['likedByUsers'] ?? [];

    return CommunityPost(
      id: doc.id,
      uid: data['uid'] ?? '',
      username: data['username'] ?? 'Anonymous',
      userAvatar: data['userAvatar'] ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      content: data['content'] ?? '',
      likes: data['likes'] ?? 0,
      isLiked: currentUser != null && likedBy.contains(currentUser.uid),
      attachedMediaTitle: data['attachedMediaTitle'],
      attachedMediaImage: data['attachedMediaImage'],
      mediaType: data['mediaType'],
    );
  }
}

// ── Main Screen ──────────────────────────────────────────────────────────────
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final CollectionReference _postsRef = FirebaseFirestore.instance.collection('posts');

  Future<void> _deletePost(String id) async {
    await _postsRef.doc(id).delete();
  }

  Future<void> _toggleLike(CommunityPost post) async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = _postsRef.doc(post.id);
    if (post.isLiked) {
      await docRef.update({'likes': FieldValue.increment(-1), 'likedByUsers': FieldValue.arrayRemove([user.uid])});
    } else {
      await docRef.update({'likes': FieldValue.increment(1), 'likedByUsers': FieldValue.arrayUnion([user.uid])});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0D1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: const Text('Community Hub', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut()),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _postsRef.orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.red));
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final post = CommunityPost.fromFirestore(snapshot.data!.docs[index]);
              return _buildPostCard(post);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE50914),
        onPressed: () { /* Logic for your create-post modal */ },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPostCard(CommunityPost post) {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final bool isMyPost = currentUser != null && post.uid == currentUser.uid;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF161932), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(post.userAvatar), radius: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(post.username, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              if (isMyPost)
                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deletePost(post.id)),
            ],
          ),
          const SizedBox(height: 12),
          Text(post.content, style: const TextStyle(color: Colors.white, fontSize: 15)),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                icon: Icon(post.isLiked ? Icons.favorite : Icons.favorite_border, color: post.isLiked ? Colors.red : Colors.grey),
                onPressed: () => _toggleLike(post),
              ),
              Text('${post.likes} likes', style: const TextStyle(color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }
}