import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_bus_finder/models/app_user.dart';
import 'package:local_bus_finder/core/constants/firestore_collections.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _createUserDoc(credential.user!, name);
    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google sign in cancelled');
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCredential = await _auth.signInWithCredential(credential);
    if (userCredential.additionalUserInfo?.isNewUser ?? false) {
      await _createUserDoc(
        userCredential.user!,
        userCredential.user!.displayName ?? '',
      );
    }
    return userCredential;
  }

  Future<void> _createUserDoc(User user, String name) async {
    await _firestore
        .collection(FirestoreCollections.users)
        .doc(user.uid)
        .set({
      'name': name,
      'email': user.email ?? '',
      'profileImage': user.photoURL ?? '',
      'recentSearches': [],
    });
  }

  Future<AppUser?> getUserProfile(String uid) async {
    final doc = await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  Future<void> updateProfileImage(String uid, String imageUrl) async {
    await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .update({
      'profileImage': imageUrl,
    });
  }

  Future<void> updateUserName(String uid, String name) async {
    await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .update({
      'name': name,
    });
  }

  Future<void> saveSearch({required String from, required String to}) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .update({
      'recentSearches': FieldValue.arrayUnion([
        {'from': from, 'to': to, 'timestamp': Timestamp.now()},
      ]),
    });
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
