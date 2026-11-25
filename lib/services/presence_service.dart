import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  static StreamSubscription<DatabaseEvent>? _connectedSub;
  static DatabaseReference? _statusRef;
  static DatabaseReference? _connectedRef;

  static Future<void> setOnline() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    _statusRef = FirebaseDatabase.instance.ref('status/${user.uid}');
    await _statusRef!.set({
      'state': 'online',
      'lastSeen': ServerValue.timestamp,
    });
  }

  static Future<void> setOffline() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final ref = FirebaseDatabase.instance.ref('status/${user.uid}');
    await ref.set({
      'state': 'offline',
      'lastSeen': ServerValue.timestamp,
    });
  }

  static void start() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _connectedSub?.cancel();

    _connectedRef = FirebaseDatabase.instance.ref('.info/connected');
    _connectedSub = _connectedRef!.onValue.listen((event) async {
      final connected = event.snapshot.value == true;
      if (!connected) return;

      final ref = FirebaseDatabase.instance.ref('status/${user.uid}');
      await ref.onDisconnect().set({
        'state': 'offline',
        'lastSeen': ServerValue.timestamp,
      });
      await setOnline();
    });
  }

  static Future<void> stop() async {
    await _connectedSub?.cancel();
    _connectedSub = null;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final ref = FirebaseDatabase.instance.ref('status/${user.uid}');
      await ref.onDisconnect().cancel();
      await setOffline();
    }
  }
}