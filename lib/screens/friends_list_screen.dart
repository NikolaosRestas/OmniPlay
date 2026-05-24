import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FriendsListScreen extends StatelessWidget {
  const FriendsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    if (currentUid == null) {
      return const Scaffold(body: Center(child: Text("User not logged in")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D1E),
      appBar: AppBar(title: const Text("My Friends")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('friends')
            .where('users', arrayContains: currentUid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading data", style: TextStyle(color: Colors.white)));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No friends yet", style: TextStyle(color: Colors.white54)));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final List<dynamic> users = doc['users'] ?? [];
              final friendId = users.firstWhere((id) => id != currentUid, orElse: () => null);

              if (friendId == null) return const SizedBox.shrink();

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(friendId).get(),
                builder: (context, userSnap) {
                  // Handle loading
                  if (userSnap.connectionState == ConnectionState.waiting) {
                    return const ListTile(title: Text("Loading...", style: TextStyle(color: Colors.white54)));
                  }

                  // Handle missing user
                  if (!userSnap.hasData || !userSnap.data!.exists) {
                    // DEBUG: This will print the ID that isn't found in your 'users' collection
                    debugPrint("DEBUG: User document NOT FOUND for ID: $friendId");

                    return ListTile(
                      title: Text("User not found (ID: $friendId)",
                          style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async => await doc.reference.delete(),
                      ),
                    );
                  }

                  final data = userSnap.data!.data() as Map<String, dynamic>;
                  final username = data['username'] ?? "Unknown";

                  return ListTile(
                    title: Text(username, style: const TextStyle(color: Colors.white)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async => await doc.reference.delete(),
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