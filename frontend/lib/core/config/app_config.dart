/// Runtime configuration. Secrets and Firebase options are never hardcoded.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.firebaseConfigured = true,
  });

  /// Base URL for the Node backend (verifies Firebase ID tokens).
  final String apiBaseUrl;

  /// True after FlutterFire `firebase_options.dart` is present.
  final bool firebaseConfigured;

  /// Production defaults — HTTPS API + Google Sign-In.
  ///
  /// Local/fake auth:
  /// ```bash
  /// flutter run \
  ///   --dart-define=API_BASE_URL=http://10.0.2.2:4001 \
  ///   --dart-define=FIREBASE_CONFIGURED=false
  /// ```
  static AppConfig fromEnvironment() {
    const rawUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://maa.yaaro.online',
    );
    return AppConfig(
      apiBaseUrl: sanitizeApiBaseUrl(rawUrl),
      firebaseConfigured: const bool.fromEnvironment(
        'FIREBASE_CONFIGURED',
        defaultValue: true,
      ),
    );
  }

  /// Alias used by release / store builds.
  static AppConfig get production => fromEnvironment();

  static const development = AppConfig(
    apiBaseUrl: 'http://127.0.0.1:4001',
    firebaseConfigured: false,
  );

  /// Strips accidental trailing junk so Dio can parse the URI.
  static String sanitizeApiBaseUrl(String raw) {
    var url = raw.trim();
    while (url.endsWith('~') || url.endsWith('/') || url.endsWith('\\')) {
      url = url.substring(0, url.length - 1).trimRight();
    }
    return url;
  }
}
