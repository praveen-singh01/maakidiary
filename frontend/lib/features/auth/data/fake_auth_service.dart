import '../domain/auth_service.dart';

class FakeAuthService implements AuthService {
  String? _token = 'dev';

  @override
  Future<String?> currentIdToken() async => _token;

  @override
  Future<String?> signIn() async {
    _token = 'dev';
    return _token;
  }

  @override
  Future<void> signOut() async {
    _token = null;
  }

  @override
  String get displayNameHint => 'Priya';
}
