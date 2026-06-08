import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseSetup {
  static Future<void> run() async {
    await _ensureIndexes();
  }

  static Future<void> _ensureIndexes() async {
    try {
      final existing = await FirebaseFirestore.instance.collection('_setup').limit(1).get();
      if (existing.docs.isNotEmpty) return;

      await FirebaseFirestore.instance.collection('_setup').doc('v1').set({
        'initialized': true,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error ensuring indexes: $e');
    }
  }
}
