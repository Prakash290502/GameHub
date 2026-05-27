import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../core/exceptions/app_exception.dart';
import '../models/app_user.dart';

class UserRepository {
  UserRepository(this._firestore, this._storage);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> upsertUser(AppUser user) async {
    try {
      await _users.doc(user.uid).set(user.toJson(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Failed to save user data.');
    }
  }

  Future<AppUser?> fetchUser(String uid) async {
    try {
      final snapshot = await _users.doc(uid).get();
      if (!snapshot.exists) return null;
      return AppUser.fromJson(snapshot.data()!);
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Failed to fetch user profile.');
    }
  }

  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      return AppUser.fromJson(data);
    });
  }

  Future<void> updateFields(String uid, Map<String, dynamic> fields) async {
    try {
      await _users.doc(uid).set(fields, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Failed to update profile.');
    }
  }

  Future<String> uploadProfilePhoto({
    required String uid,
    required Uint8List bytes,
  }) async {
    try {
      final ref = _storage.ref('users/$uid/profile.jpg');
      final task = await ref.putData(bytes);
      return task.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Failed to upload profile image.');
    }
  }
}
