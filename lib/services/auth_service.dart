import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<AppUser?> getProfile(String uid) async {
    final snapshot = await _firestore.collection('users').doc(uid).get();
    if (!snapshot.exists) return null;
    return AppUser.fromMap(uid, snapshot.data()!);
  }

  Future<void> ensureTouristProfile(User user) async {
    final reference = _firestore.collection('users').doc(user.uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (snapshot.exists) return;
      transaction.set(reference, {
        'name': user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : 'Viajero',
        'email': user.email ?? '',
        'role': AppRole.tourist.name,
        if (user.phoneNumber != null) 'phone': user.phoneNumber,
        if (user.photoURL != null) 'photoUrl': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase no devolvió el usuario recién registrado.');
    }

    try {
      await user.updateDisplayName(name.trim());
      await user.sendEmailVerification();
      await _firestore.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': user.email,
        'role': AppRole.tourist.name,
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return AppUser(
        uid: user.uid,
        name: name.trim(),
        email: user.email ?? email.trim(),
        role: AppRole.tourist,
        phone: phone,
      );
    } catch (error) {
      await user.delete();
      rethrow;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());
}
