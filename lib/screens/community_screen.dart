import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../service/chat_service.dart';
import 'chat_list_screen.dart';
import 'chat_screen.dart';
import 'friend_request_screen.dart';
import 'friends_list_screen.dart';

class CommunityScreen extends StatelessWidget {
  CommunityScreen({super.key});
  final CollectionReference _postsRef = FirebaseFirestore.instance.collection('posts');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0D1E),
      appBar: AppBar(
        title: const Text('Community'),
        actions: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('friend_requests')
                .where('to', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                .where('status', isEqualTo: 'pending').snapshots(),
            builder: (context, snapshot) {
              int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
              return Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FriendRequestsScreen())),
                ),
              );
            },
          ),
          IconButton(icon: const Icon(Icons.group), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FriendsListScreen()))),
          IconButton(icon: const Icon(Icons.chat_bubble_outline), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatsListScreen()))),
          IconButton(icon: const Icon(Icons.search), onPressed: () => showSearch(context: context, delegate: UserSearchDelegate())),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut()),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _postsRef.orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              final avatarUrl = data['userAvatar'];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty) ? NetworkImage(avatarUrl) : null,
                  child: (avatarUrl == null || avatarUrl.isEmpty) ? const Icon(Icons.person) : null,
                ),
                title: Text(data['username'] ?? 'Anonymous', style: const TextStyle(color: Colors.white)),
                subtitle: Text(data['content'] ?? '', style: const TextStyle(color: Colors.white70)),
              );
            },
          );
        },
      ),
    );
  }
}

class UserSearchDelegate extends SearchDelegate {
  @override
  Widget buildResults(BuildContext context) {
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').where('username', isGreaterThanOrEqualTo: query).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final filteredDocs = snapshot.data!.docs.where((doc) => doc.id != currentUserId).toList();
        if (filteredDocs.isEmpty) return const Center(child: Text("No users found", style: TextStyle(color: Colors.white)));
        return ListView.builder(
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) => FriendActionTile(peerId: filteredDocs[index].id, username: filteredDocs[index]['username']),
        );
      },
    );
  }
  @override
  Widget buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));
  @override
  List<Widget>? buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = "")];
  @override
  Widget buildSuggestions(BuildContext context) => Container();
}

class FriendActionTile extends StatefulWidget {
  final String peerId;
  final String username;
  const FriendActionTile({super.key, required this.peerId, required this.username});
  @override
  State<FriendActionTile> createState() => _FriendActionTileState();
}

class _FriendActionTileState extends State<FriendActionTile> {
  bool _isSending = false;
  bool _requestSent = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(widget.username, style: const TextStyle(color: Colors.white)),
      trailing: FutureBuilder<List<bool>>(
        future: Future.wait([
          ChatService().areFriends(widget.peerId),
          ChatService().hasPendingRequest(widget.peerId)
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator(strokeWidth: 2);

          final isFriend = snapshot.data?[0] ?? false;
          final isPending = snapshot.data?[1] ?? false;

          if (isFriend) {
            return IconButton(icon: const Icon(Icons.chat, color: Colors.green), onPressed: () async {
              String chatId = await ChatService().getOrCreateChatId(widget.peerId);
              if (!context.mounted) return;
              Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: chatId)));
            });
          }

          if (isPending || _requestSent) return const Text("Pending", style: TextStyle(color: Colors.orange));

          return _isSending
              ? const CircularProgressIndicator(strokeWidth: 2)
              : ElevatedButton(child: const Text("Add"), onPressed: () async {
            setState(() => _isSending = true);
            await ChatService().sendFriendRequest(widget.peerId);
            if (mounted) setState(() { _isSending = false; _requestSent = true; });
          });
        },
      ),
    );
  }
}