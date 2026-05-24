import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../service/chat_service.dart';
import 'chat_screen.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  String? _processingRequestId;

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D1E),
      appBar: AppBar(title: const Text("Friend Requests")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('friend_requests')
            .where('to', isEqualTo: currentUserId)
            .where('status', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No requests", style: TextStyle(color: Colors.white54)));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final senderId = doc['from'];
              final isProcessing = _processingRequestId == doc.id;

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(senderId).get(),
                builder: (context, userSnap) {
                  final userData = userSnap.data?.data() as Map<String, dynamic>?;
                  final username = userData?['username'] ?? "User";

                  return ListTile(
                    title: Text("Request from $username", style: const TextStyle(color: Colors.white)),
                    trailing: isProcessing
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                        : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Accept
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () async {
                            setState(() => _processingRequestId = doc.id);
                            try {
                              await FirebaseFirestore.instance.collection('friends').add({
                                'users': [currentUserId, senderId]
                              });
                              await doc.reference.delete();
                              final chatId = await ChatService().getOrCreateChatId(senderId);

                              if (!mounted) return;
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => ChatScreen(chatId: chatId)),
                              );
                            } catch (e) {
                              if (!mounted) return;
                              setState(() => _processingRequestId = null);
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Error: $e")));
                            }
                          },
                        ),
                        // Decline
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () async => await doc.reference.delete(),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}