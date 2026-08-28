class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.premium,
  });

  final String id;
  final String email;
  final String displayName;
  final bool premium;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String,
        email: (json['email'] as String?) ?? '',
        displayName: (json['displayName'] as String?) ?? 'Parent',
        premium: json['premium'] == true,
      );
}

abstract class AuthService {
  Future<String?> currentIdToken();
  Future<String?> signIn();
  Future<void> signOut();
  String get displayNameHint;
}
