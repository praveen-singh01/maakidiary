import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';

/// Thin FCM wrapper — no-op when Firebase is not configured.
class MessagingService {
  MessagingService({FirebaseMessaging? messaging}) : _messaging = messaging;

  final FirebaseMessaging? _messaging;

  Future<void> initialize() async {
    final messaging = _messaging;
    if (messaging == null) {
      debugPrint('FCM skipped: Firebase not configured.');
      return;
    }

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('FCM permission: ${settings.authorizationStatus}');
  }

  Future<String?> getToken() async => _messaging?.getToken();

  /// Registers device token with backend after a successful auth session.
  Future<void> registerWithBackend(ApiClient api) async {
    final token = await getToken();
    if (token == null || token.isEmpty) return;
    try {
      await api.post('/me/fcm-token', data: {'token': token});
      debugPrint('FCM token registered with API');
    } catch (e) {
      debugPrint('FCM register failed: $e');
    }
  }
}

final messagingServiceProvider = Provider<MessagingService?>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.firebaseConfigured) return null;
  return MessagingService(messaging: FirebaseMessaging.instance);
});
