import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Ambil koleksi senyawa milik user yang sedang login
  CollectionReference get _userCompounds {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) throw Exception('User belum login');
    return _db.collection('users').doc(uid).collection('compounds');
  }

  // Simpan senyawa yang berhasil dibuat (Create)
  Future<void> unlockCompound(String compoundId) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      debugPrint('=== DEBUG: uid=$uid, compoundId=$compoundId');

      if (uid == null) {
        debugPrint('=== DEBUG: User belum login!');
        return;
      }

      await _userCompounds.doc(compoundId).set({
        'unlockedAt': Timestamp.now(),
        'notes': '',
      });
      debugPrint('=== DEBUG: Berhasil simpan ke Firestore!');
    } catch (e) {
      debugPrint('=== DEBUG ERROR: $e');
    }
  }

  // Ambil semua senyawa yang sudah di-unlock (Read)
  Stream<List<String>> getUnlockedCompounds() {
    return _userCompounds.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.id).toList(),
    );
  }

  // Update catatan pribadi di senyawa (Update)
  Future<void> updateNotes(String compoundId, String notes) async {
    await _userCompounds.doc(compoundId).update({'notes': notes});
  }

  // Hapus senyawa dari koleksi (Delete)
  Future<void> deleteCompound(String compoundId) async {
    await _userCompounds.doc(compoundId).delete();
  }

  Future<String> getNotes(String compoundId) async {
    try {
      final doc = await _userCompounds.doc(compoundId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['notes'] ?? '';
      }
      return '';
    } catch (e) {
      return '';
    }
  }
}