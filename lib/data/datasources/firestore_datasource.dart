import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class FirestoreDatasource {
  final FirebaseFirestore _firestore;

  FirestoreDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<bool> saveDeviceToken(String token) async {
    try {
      final docId = token.hashCode.toRadixString(16);
      await _firestore.collection('device_tokens').doc(docId).set({
        'token': token,
        'updatedAt': FieldValue.serverTimestamp(),
        'platform': GetPlatform.isAndroid ? 'android' : 'ios',
      });
      log('FCM Token saved to Firestore');
      return true;
    } catch (e) {
      log('Failed to save token to Firestore: $e');
      return false;
    }
  }
}
