import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/registration_model.dart';
import 'package:flutter/widgets.dart';

enum AuthStatus { unauthenticated, authenticating, authenticated, error }

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  ConfirmationResult? _webConfirmationResult;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(PhoneAuthCredential) verificationCompleted,
    required void Function(FirebaseAuthException) verificationFailed,
    required void Function(String, int?) codeSent,
    required void Function(String) codeAutoRetrievalTimeout,
  }) async {
    final formattedPhone = normalizePhoneNumber(phoneNumber);
    debugPrint('AuthRepository: Verifying phone number: $formattedPhone');

    if (kIsWeb) {
      try {
        _webConfirmationResult = await _auth.signInWithPhoneNumber(
          formattedPhone,
        );
        // On Web, we don't get a verificationId immediately in the same way,
        // but we need to trigger codeSent to move UI forward.
        codeSent('WEB_VERIFICATION_ID', null);
      } on FirebaseAuthException catch (e) {
        verificationFailed(e);
      }
    } else {
      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        verificationCompleted: verificationCompleted,
        verificationFailed: verificationFailed,
        codeSent: codeSent,
        codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
      );
    }
  }

  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    if (kIsWeb && _webConfirmationResult != null) {
      return await _webConfirmationResult!.confirm(otp);
    } else {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      return await _auth.signInWithCredential(credential);
    }
  }

  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    return await _auth.signInWithCredential(credential);
  }

  Future<void> submitRegistration(Registration registration) async {
    // Determine ID typically by phone number or auto-gen
    final normalizedReg = registration.copyWith(
      phone: normalizePhoneNumber(registration.phone),
    );
    await _firestore.collection('registrations').add(normalizedReg.toMap());
  }

  Future<bool> isRegisteredOwner(String phoneNumber) async {
    try {
      final formattedPhone = normalizePhoneNumber(phoneNumber);
      final querySnapshot = await _firestore
          .collection('registrations')
          .where('phone', isEqualTo: formattedPhone)
          .limit(1)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('AuthRepository: Error checking owner status: $e');
      return false; // Fail safe
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Normalizes phone number to E.164 format.
  /// Assumes +91 (India) if no country code provided.
  String normalizePhoneNumber(String phone) {
    String p = phone.trim().replaceAll(RegExp(r'\s+'), '');
    if (!p.startsWith('+')) {
      if (p.length == 10) {
        p = '+91$p';
      } else if (p.startsWith('91') && p.length == 12) {
        p = '+$p';
      }
    }
    return p;
  }
}
