import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/messaging_service.dart';
import 'core/network/api_client.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();

  if (config.firebaseConfigured) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await MessagingService(messaging: FirebaseMessaging.instance).initialize();
  }

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        // Fake-auth local only: seed a demo bearer token.
        if (!config.firebaseConfigured) bearerTokenProvider.overrideWith((ref) => 'dev'),
      ],
      child: const MaakiDiaryApp(),
    ),
  );
}
