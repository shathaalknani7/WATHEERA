import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../models/watheera_models.dart';

class AuthService {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? _verificationId;
  String? _pendingFullName;
  String? _pendingMobile;
  DateTime? _pendingConsentAt;

  Future<void> register({
    required String fullName,
    required String mobile,
    required String password,
    required bool privacyAccepted,
  }) async {
    if (!privacyAccepted) {
      throw StateError(
          'Privacy consent is required before registration (NFR-05).');
    }
    _pendingFullName = fullName.trim();
    _pendingMobile = mobile.trim();
    _pendingConsentAt = DateTime.now();

    await _auth.verifyPhoneNumber(
      phoneNumber: _pendingMobile!,
      verificationCompleted: (fb_auth.PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (fb_auth.FirebaseAuthException e) {
        throw Exception(e.message ?? 'OTP verification failed');
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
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

    return user;
  }

  Future<User> login(String mobile, String password) async {
    final emailAlias = '${mobile.replaceAll('+', '')}@watheera.app';
    final result = await _auth.signInWithEmailAndPassword(
      email: emailAlias,
      password: password,
    );
    final doc = await _firestore.collection('users').doc(result.user!.uid).get();
    final data = doc.data() ?? {};
    return User(
      userId: result.user!.uid,
      fullName: (data['full_name'] as String?) ?? 'Driver',
      mobileNumber: mobile,
      privacyConsentAt: data['privacy_consent_at'] != null
          ? DateTime.parse(data['privacy_consent_at'] as String)
          : null,
    );
  }

  Future<void> resetPassword(String mobile) async {
    final emailAlias = '${mobile.replaceAll('+', '')}@watheera.app';
    await _auth.sendPasswordResetEmail(email: emailAlias);
  }

  Future<void> logOut() async {
    await _auth.signOut();
  }

  Future<void> deleteAccount(User user) async {
    await _firestore.collection('users').doc(user.userId).delete();
    await _auth.currentUser?.delete();
  }
}