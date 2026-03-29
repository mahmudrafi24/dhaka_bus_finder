import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_bus_finder/models/app_user.dart';
import 'package:local_bus_finder/core/constants/firestore_collections.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail(String email, String password) async {
    AppLogger.auth('signInWithEmail called', data: {'email': email});
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      AppLogger.auth('signInWithEmail SUCCESS', data: {'uid': credential.user?.uid});
      return credential;
    } catch (e, st) {
      AppLogger.error('signInWithEmail FAILED', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<UserCredential> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    AppLogger.auth('registerWithEmail called', data: {'name': name, 'email': email});
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      AppLogger.auth('registerWithEmail SUCCESS', data: {'uid': credential.user?.uid});
      await _createUserDoc(credential.user!, name);
      return credential;
    } catch (e, st) {
      AppLogger.error('registerWithEmail FAILED', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    AppLogger.auth('signInWithGoogle called');
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        AppLogger.warning('signInWithGoogle cancelled by user');
        throw Exception('Google sign in cancelled');
      }
      AppLogger.auth('Google account selected', data: {'googleEmail': googleUser.email});
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final isNew = userCredential.additionalUserInfo?.isNewUser ?? false;
      AppLogger.auth('signInWithGoogle SUCCESS', data: {
        'uid': userCredential.user?.uid,
        'isNewUser': isNew,
      });
      if (isNew) {
        await _createUserDoc(
          userCredential.user!,
          userCredential.user!.displayName ?? '',
        );
      }
      return userCredential;
    } catch (e, st) {
      AppLogger.error('signInWithGoogle FAILED', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<void> _createUserDoc(User user, String name) async {
    AppLogger.firebase('Creating user doc', data: {'uid': user.uid, 'name': name});
    await _firestore
        .collection(FirestoreCollections.users)
        .doc(user.uid)
        .set({
      'name': name,
      'email': user.email ?? '',
      'profileImage': user.photoURL ?? '',
      'recentSearches': [],
    });
    AppLogger.firebase('User doc created', data: {'uid': user.uid});
  }

  Future<void> ensureUserProfile(User user) async {
    final doc = await _firestore
        .collection(FirestoreCollections.users)
        .doc(user.uid)
        .get();
    if (!doc.exists) {
      AppLogger.firebase('ensureUserProfile: creating missing doc', data: {'uid': user.uid});
      await _createUserDoc(user, user.displayName ?? 'User');
    }
  }

  Future<AppUser?> getUserProfile(String uid) async {
    AppLogger.firebase('getUserProfile called', data: {'uid': uid});
    try {
      final doc = await _firestore
          .collection(FirestoreCollections.users)
          .doc(uid)
          .get();
      if (!doc.exists) {
        AppLogger.warning('getUserProfile: doc not found', data: {'uid': uid});
        return null;
      }
      AppLogger.firebase('getUserProfile SUCCESS', data: {'uid': uid});
      return AppUser.fromFirestore(doc);
    } catch (e, st) {
      AppLogger.error('getUserProfile FAILED', error: e, stackTrace: st, data: {'uid': uid});
      rethrow;
    }
  }

  Future<void> updateProfileImage(String uid, String imageUrl) async {
    AppLogger.firebase('updateProfileImage called', data: {'uid': uid});
    try {
      await _firestore
          .collection(FirestoreCollections.users)
          .doc(uid)
          .update({
        'profileImage': imageUrl,
      });
      AppLogger.firebase('updateProfileImage SUCCESS', data: {'uid': uid});
    } catch (e, st) {
      AppLogger.error('updateProfileImage FAILED', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<void> updateUserName(String uid, String name) async {
    AppLogger.firebase('updateUserName called', data: {'uid': uid, 'name': name});
    try {
      await _firestore
          .collection(FirestoreCollections.users)
          .doc(uid)
          .update({
        'name': name,
      });
      AppLogger.firebase('updateUserName SUCCESS', data: {'uid': uid});
    } catch (e, st) {
      AppLogger.error('updateUserName FAILED', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<void> saveSearch({required String from, required String to}) async {
    final uid = currentUser?.uid;
    if (uid == null) {
      AppLogger.warning('saveSearch skipped: user not authenticated');
      return;
    }
    AppLogger.firebase('saveSearch called', data: {'uid': uid, 'from': from, 'to': to});
    try {
      await _firestore
          .collection(FirestoreCollections.users)
          .doc(uid)
          .update({
        'recentSearches': FieldValue.arrayUnion([
          {'from': from, 'to': to, 'timestamp': Timestamp.now()},
        ]),
      });
      AppLogger.firebase('saveSearch SUCCESS', data: {'from': from, 'to': to});
    } catch (e, st) {
      AppLogger.error('saveSearch FAILED', error: e, stackTrace: st);
    }
  }

  Future<void> signOut() async {
    AppLogger.auth('signOut called');
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      AppLogger.auth('signOut SUCCESS');
    } catch (e, st) {
      AppLogger.error('signOut FAILED', error: e, stackTrace: st);
      rethrow;
    }
  }
}
