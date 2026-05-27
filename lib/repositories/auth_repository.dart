import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../services/auth/firebase_auth_service.dart';
import '../services/storage/secure_storage_service.dart';
import 'user_repository.dart';

class AuthRepository {
  AuthRepository({
    required FirebaseAuthService authService,
    required UserRepository userRepository,
    required SharedPreferences sharedPreferences,
    required SecureStorageService secureStorageService,
  })  : _authService = authService,
        _userRepository = userRepository,
        _sharedPreferences = sharedPreferences,
        _secureStorageService = secureStorageService;

  final FirebaseAuthService _authService;
  final UserRepository _userRepository;
  final SharedPreferences _sharedPreferences;
  final SecureStorageService _secureStorageService;

  static const onboardingKey = 'onboarding_done';

  Stream<User?> authStateChanges() => _authService.authStateChanges();
  User? get currentUser => _authService.currentUser;

  bool get onboardingDone => _sharedPreferences.getBool(onboardingKey) ?? false;

  Future<void> setOnboardingDone(bool value) async {
    await _sharedPreferences.setBool(onboardingKey, value);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _authService.signUpWithEmail(
      email: email,
      password: password,
    );
    final user = credential.user!;
    final now = DateTime.now();
    await _userRepository.upsertUser(
      AppUser(
        uid: user.uid,
        email: email,
        displayName: name,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _authService.sendEmailVerification();
    await _secureStorageService.writeOtpVerified(false);
    await _authService.signOut();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _authService.signInWithEmail(email: email, password: password);
    final verified = await _authService.reloadAndCheckEmailVerified();
    await _secureStorageService.writeOtpVerified(verified);
  }

  Future<void> resendEmailVerification() {
    return _authService.sendEmailVerification();
  }

  Future<bool> checkEmailVerificationStatus() async {
    final verified = await _authService.reloadAndCheckEmailVerified();
    await _secureStorageService.writeOtpVerified(verified);
    return verified;
  }

  Future<void> sendResetPasswordEmail(String email) {
    return _authService.sendPasswordResetEmail(email);
  }

  Future<void> signOut() async {
    await _secureStorageService.clearAuthState();
    await _authService.signOut();
  }

  Future<void> verifyOtpForCurrentSession() {
    return _secureStorageService.writeOtpVerified(true);
  }

  Future<bool> isOtpVerified() {
    return _secureStorageService.readOtpVerified();
  }

  Future<void> startPhoneVerification({
    required String phoneNumber,
    required void Function() onAutoVerified,
    required void Function(String errorMessage) onFailed,
  }) {
    return _authService.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      onCodeSent: _secureStorageService.writePhoneVerificationId,
      onFailed: (e) => onFailed(e.message),
      onAutoVerified: (_) async {
        await _secureStorageService.writeOtpVerified(true);
        onAutoVerified();
      },
    );
  }

  Future<void> verifyPhoneOtp(String smsCode) async {
    final verificationId = await _secureStorageService.readPhoneVerificationId();
    if (verificationId == null || verificationId.isEmpty) {
      return verifyOtpForCurrentSession();
    }
    await _authService.verifyPhoneOtp(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    await _secureStorageService.writeOtpVerified(true);
  }
}
