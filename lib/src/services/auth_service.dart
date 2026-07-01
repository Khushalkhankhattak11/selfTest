import 'package:firebase_auth/firebase_auth.dart';

import 'firestore_service.dart';

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth, FirestoreService? firestoreService})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _firestoreService = firestoreService ?? FirestoreService();

  final FirebaseAuth _firebaseAuth;
  final FirestoreService _firestoreService;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<void> ensureCurrentUserDocument() async {
    final user = currentUser;
    if (user != null) {
      await user.getIdToken(true);
      await _firestoreService.ensureUserDocument(user);
    }
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      await user.getIdToken(true);
      await _firestoreService.ensureUserDocument(user);
    }
    return credential;
  }

  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(name.trim());
    final user = credential.user;
    if (user != null) {
      await user.getIdToken(true);
      await _firestoreService.ensureUserDocument(user, name: name);
    }
    return credential;
  }

  Future<void> signOut() => _firebaseAuth.signOut();
}
