import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Current User
  User? get currentUser => _auth.currentUser;

  // Sign Up with Email & Password
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required DateTime dob,
  }) async {
    try {
      // 1. Create Auth User
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Add to Firestore
      await _saveUserToFirestore(credential.user!, name, dob);

      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // Login with Email & Password
  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Sign In with Google
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(
          code: 'ERROR_ABORTED_BY_USER',
          message: 'Sign in aborted by user',
        );
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      User user = userCredential.user!;

      // Check if user exists in Firestore
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        return {'userCredential': userCredential, 'isNewUser': true};
      } else {
        return {'userCredential': userCredential, 'isNewUser': false};
      }
    } catch (e) {
      rethrow;
    }
  }

  // Complete Google Signup (Save details)
  Future<void> completeGoogleSignup({
    required String name,
    required DateTime dob,
  }) async {
    User? user = _auth.currentUser;
    if (user != null) {
      await _saveUserToFirestore(user, name, dob);
    }
  }

  Future<void> _saveUserToFirestore(
    User user,
    String name,
    DateTime dob,
  ) async {
    final newUser = UserModel(
      userId: user.uid,
      name: name,
      email: user.email ?? '',
      phone: user.phoneNumber ?? '',
      photoUrl: user.photoURL ?? '',
      dob: dob,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isBlocked: false,
      lastActiveAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(newUser.toFirestore(), SetOptions(merge: true));
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
