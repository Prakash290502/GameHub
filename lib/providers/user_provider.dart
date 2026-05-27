import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/exceptions/app_exception.dart';
import '../models/app_user.dart';
import '../repositories/user_repository.dart';

class UserProvider extends ChangeNotifier {
  UserProvider(this._userRepository);

  final UserRepository _userRepository;

  AppUser? user;
  bool isLoading = false;
  String? errorMessage;
  StreamSubscription<AppUser?>? _subscription;

  Future<void> loadProfile(String uid) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      user = await _userRepository.fetchUser(uid);
    } on AppException catch (e) {
      errorMessage = e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void watchProfile(String uid) {
    _subscription?.cancel();
    _subscription = _userRepository.watchUser(uid).listen((profile) {
      user = profile;
      notifyListeners();
    });
  }

  Future<void> updateDisplayName(String uid, String displayName) async {
    await _userRepository.updateFields(
      uid,
      {
        'displayName': displayName,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _userRepository.updateFields(
      uid,
      {
        'fcmToken': token,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
