import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../services/notifications/push_notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this._service);

  final PushNotificationService _service;

  String? fcmToken;
  RemoteMessage? lastOpenedMessage;
  bool initialized = false;

  Future<void> initialize() async {
    if (initialized) return;
    await _service.initialize(
      onMessageOpened: (message) {
        lastOpenedMessage = message;
        notifyListeners();
      },
    );
    fcmToken = await _service.getToken();
    initialized = true;
    notifyListeners();
  }
}
