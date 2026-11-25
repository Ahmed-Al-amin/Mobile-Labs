import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/last_seen.dart';

class BuddiesScreen extends StatefulWidget {
  const BuddiesScreen({super.key});

  @override
  State<BuddiesScreen> createState() => _BuddiesScreenState();
}

class _BuddiesScreenState extends State<BuddiesScreen> {
  final _currentUid = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Buddies')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No travelers yet.'));
          }

          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final isCurrentUser = doc.id == _currentUid;

              return _TravelerRow(
                uid: doc.id,
                name: data['name'] ?? 'Unknown',
                travelStyle: data['travelStyle'] ?? '',
                isCurrentUser: isCurrentUser,
                onTap: isCurrentUser
                    ? null
                    : () {
                        context.push(
                          '/chat',
                          extra: {
                            'peerId': doc.id,
                            'peerName': data['name'] ?? 'Unknown',
                          },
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

class _TravelerRow extends StatelessWidget {
  final String uid;
  final String name;
  final String travelStyle;
  final bool isCurrentUser;
  final VoidCallback? onTap;

  const _TravelerRow({
    required this.uid,
    required this.name,
    required this.travelStyle,
    required this.isCurrentUser,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$uid').onValue,
      builder: (context, snapshot) {
        String statusText = 'never seen';
        bool isOnline = false;

        if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
          final value = snapshot.data!.snapshot.value as Map?;
          if (value != null) {
            final state = value['state'] as String?;
            final lastSeen = value['lastSeen'] as int?;
            if (state == 'online') {
              isOnline = true;
              statusText = 'Online';
            } else {
              statusText = 'Last seen ${lastSeenText(lastSeen)}';
            }
          }
        }

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isOnline ? Colors.green : Colors.grey,
              radius: 6,
            ),
            title: Text(
              '$name${isCurrentUser ? ' (you)' : ''}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(travelStyle),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    color: isOnline ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
            onTap: onTap,
            trailing: onTap != null ? const Icon(Icons.chat) : null,
          ),
        );
      },
    );
  }
}