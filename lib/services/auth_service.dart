import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import '../models/watheera_models.dart';

/// Registers users with a one-time code, logs them in and out, resets
/// passwords and deletes accounts (UC-01, UC-02, PB-01).
class AuthService {
  // Created on first use, so validation can run (and be unit tested)
  // without a configured Firebase project.
  late final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  late final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _verificationId;
  String? _pendingFullName;
  String? _pendingMobile;
  String? _pendingPassword;
  DateTime? _pendingConsentAt;

  /// Saudi mobile numbers: 05XXXXXXXX or +9665XXXXXXXX.
  static final RegExp _saudiMobile = RegExp(r'^(?:\+9665|05)\d{8}$');

  /// Returns an error message, or null when the input is valid.
  static String? validateRegistration({
    required String fullName,
    required String mobile,
    required String password,
  }) {
    final m = mobile.trim().replaceAll(' ', '');
    if (fullName.trim().isEmpty) return 'Full name is required.';
    if (m.isEmpty) return 'Mobile number is required.';
    if (!_saudiMobile.hasMatch(m)) {
      return 'Enter a Saudi mobile number such as 05XXXXXXXX.';
    }
    if (password.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  /// Converts 05XXXXXXXX to the international form +9665XXXXXXXX.
  static String normalizeMobile(String mobile) {
    final m = mobile.trim().replaceAll(' ', '');
    return m.startsWith('05') ? '+966${m.substring(1)}' : m;
  }

  static String _emailAlias(String mobile) =>
      '${normalizeMobile(mobile).replaceAll('+', '')}@watheera.app';

  /// Validates the input and sends the OTP. Nothing is sent to Firebase
  /// when validation or consent fails.
  Future<void> register({
    required String fullName,
    required String mobile,
    required String password,
    required bool privacyAccepted,
  }) async {
    final error = validateRegistration(
        fullName: fullName, mobile: mobile, password: password);
    if (error != null) throw ArgumentError(error);
    if (!privacyAccepted) {
      throw StateError(
          'Privacy consent is required before registration (NFR-05).');
    }
    _pendingFullName = fullName.trim();
    _pendingMobile = normalizeMobile(mobile);
    _pendingPassword = password;
    _pendingConsentAt = DateTime.now();

    final codeSent = Completer<void>();
    await _auth.verifyPhoneNumber(
      phoneNumber: _pendingMobile!,
      verificationCompleted: (fb_auth.PhoneAuthCredential credential) async {
        // Android can read the SMS automatically; the user still confirms on
        // the OTP screen, so nothing is done here.
      },
      verificationFailed: (fb_auth.FirebaseAuthException e) {
        if (!codeSent.isCompleted) {
          codeSent.completeError(
              Exception(e.message ?? 'OTP verification failed'));
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        if (!codeSent.isCompleted) codeSent.complete();
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
    return codeSent.future;
  }

  Future<User> verifyOtp(String code) async {
    if (_verificationId == null) {
      throw StateError('Verification code was not requested.');
    }
    final credential = fb_auth.PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: code.trim(),
    );
    final result = await _auth.signInWithCredential(credential);
    final uid = result.user!.uid;

    // Link a password so the user can log in later with mobile + password.
    if (_pendingPassword != null) {
      try {
        await result.user!.linkWithCredential(
          fb_auth.EmailAuthProvider.credential(
            email: _emailAlias(_pendingMobile!),
            password: _pendingPassword!,
          ),
        );
      } on fb_auth.FirebaseAuthException catch (e) {
        if (e.code != 'provider-already-linked') rethrow;
      }
    }

    final user = User(
      userId: uid,
      fullName: _pendingFullName ?? 'Driver',
      mobileNumber: _pendingMobile ?? '',
      privacyConsentAt: _pendingConsentAt ?? DateTime.now(),
    );

    await _firestore.collection('users').doc(uid).set({
      'user_id': user.userId,
      'full_name': user.fullName,
      'mobile_number': user.mobileNumber,
      'language': user.language.name,
      'confirmation_period_sec': user.confirmationPeriodSec,
      'sound_alerts_on': user.soundAlertsOn,
      'privacy_consent_at': user.privacyConsentAt?.toIso8601String(),
      'created_at': user.createdAt.toIso8601String(),
    });

    _pendingPassword = null;
    return user;
  }

  Future<User> login(String mobile, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: _emailAlias(mobile),
      password: password,
    );
    final doc =
        await _firestore.collection('users').doc(result.user!.uid).get();
    final data = doc.data() ?? {};
    return User(
      userId: result.user!.uid,
      fullName: (data['full_name'] as String?) ?? 'Driver',
      mobileNumber: normalizeMobile(mobile),
      language: data['language'] == 'english'
          ? Language.english
          : Language.arabic,
      privacyConsentAt: data['privacy_consent_at'] != null
          ? DateTime.parse(data['privacy_consent_at'] as String)
          : null,
    );
  }

  Future<void> resetPassword(String mobile) async {
    await _auth.sendPasswordResetEmail(email: _emailAlias(mobile));
  }

  Future<void> logOut() async {
    await _auth.signOut();
  }

  Future<void> deleteAccount(User user) async {
    await _firestore.collection('users').doc(user.userId).delete();
    await _auth.currentUser?.delete();
  }
}
