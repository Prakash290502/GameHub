import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/exceptions/app_exception.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authRepository);

  final AuthRepository _authRepository;
  StreamSubscription? _authSubscription;

  bool onboardingDone = false;
  bool isLoggedIn = false;
  bool otpVerified = false;
  bool isLoading = false;
  String? errorMessage;

  String? registeredEmail;
  String? userName;
  String? phoneNumber;

  Future<void> initialize() async {
    onboardingDone = _authRepository.onboardingDone;
    otpVerified = await _authRepository.isOtpVerified();
    final current = _authRepository.currentUser;
    isLoggedIn = current != null;
    registeredEmail = current?.email;

    _authSubscription?.cancel();
    _authSubscription = _authRepository.authStateChanges().listen((user) {
      isLoggedIn = user != null;
      registeredEmail = user?.email ?? registeredEmail;
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboardingDone = true;
    await _authRepository.setOnboardingDone(true);
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.signUp(
        name: name,
        email: email,
        password: password,
      );
      userName = name;
      registeredEmail = email;
      otpVerified = false;
      isLoggedIn = false;
      return true;
    } on AppException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.signIn(email: email, password: password);
      registeredEmail = email;
      otpVerified = await _authRepository.isOtpVerified();
      return true;
    } on AppException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> forgotPassword(String email) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.sendResetPasswordEmail(email);
      return true;
    } on AppException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp(String code) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final verified = await _authRepository.checkEmailVerificationStatus();
      otpVerified = verified;
      if (!verified) {
        errorMessage = 'Email not verified yet. Please click the verification link in your inbox.';
      }
      return verified;
    } on AppException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> startPhoneOtp(String phone) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.startPhoneVerification(
        phoneNumber: phone,
        onAutoVerified: () {},
        onFailed: (error) => errorMessage = error,
      );
      phoneNumber = phone;
      return true;
    } on AppException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resendEmailVerification() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.resendEmailVerification();
      return true;
    } on AppException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authRepository.signOut();
    isLoggedIn = false;
    otpVerified = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
