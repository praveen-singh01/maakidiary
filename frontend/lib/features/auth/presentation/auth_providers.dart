import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/messaging_service.dart';
import '../../../core/network/api_client.dart';
import '../data/fake_auth_service.dart';
import '../data/firebase_auth_service.dart';
import '../domain/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.firebaseConfigured) {
    return FirebaseAuthService();
  }
  return FakeAuthService();
});

final sessionProvider = FutureProvider<AuthUser?>((ref) async {
  final token = ref.watch(bearerTokenProvider);
  if (token == null || token.isEmpty) return null;
  final api = ref.watch(apiClientProvider);
  final data = await api.post('/session');
  return AuthUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
});

class AuthController extends StateNotifier<AsyncValue<AuthUser?>> {
  AuthController(this._ref) : super(const AsyncValue.loading()) {
    _bootstrap();
  }

  final Ref _ref;

  Future<void> _afterSession() async {
    final messaging = _ref.read(messagingServiceProvider);
    if (messaging == null) return;
    await messaging.registerWithBackend(_ref.read(apiClientProvider));
  }

  Future<void> _bootstrap() async {
    try {
      final service = _ref.read(authServiceProvider);
      final token = await service.currentIdToken();
      _ref.read(bearerTokenProvider.notifier).state = token;
      if (token == null) {
        state = const AsyncValue.data(null);
        return;
      }
      final api = _ref.read(apiClientProvider);
      final data = await api.post('/session');
      state = AsyncValue.data(AuthUser.fromJson(Map<String, dynamic>.from(data['user'] as Map)));
      await _afterSession();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refreshSession() async {
    await _bootstrap();
  }

  Future<void> signIn() async {
    state = const AsyncValue.loading();
    try {
      final token = await _ref.read(authServiceProvider).signIn();
      _ref.read(bearerTokenProvider.notifier).state = token;
      if (token == null) {
        state = const AsyncValue.data(null);
        return;
      }
      final api = _ref.read(apiClientProvider);
      final data = await api.post('/session');
      state = AsyncValue.data(AuthUser.fromJson(Map<String, dynamic>.from(data['user'] as Map)));
      await _afterSession();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signOut() async {
    await _ref.read(authServiceProvider).signOut();
    _ref.read(bearerTokenProvider.notifier).state = null;
    state = const AsyncValue.data(null);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AuthUser?>>((ref) => AuthController(ref));
