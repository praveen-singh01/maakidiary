import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../domain/auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
      : _auth = auth ?? FirebaseAuth.instance,
        _google = googleSignIn ?? GoogleSignIn(scopes: ['email', 'profile']);

  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  @override
  Future<String?> currentIdToken() => _auth.currentUser?.getIdToken() ?? Future.value(null);

  @override
  Future<String?> signIn() async {
    final account = await _google.signIn();
    if (account == null) return null;
    final ga = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: ga.accessToken,
      idToken: ga.idToken,
    );
    await _auth.signInWithCredential(credential);
    return _auth.currentUser?.getIdToken();
  }

  @override
  Future<void> signOut() async {
    await _google.signOut();
    await _auth.signOut();
  }

  @override
  String get displayNameHint => _auth.currentUser?.displayName ?? 'Parent';
}
