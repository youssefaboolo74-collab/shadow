import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService(this._auth);
  final FirebaseAuth _auth;

  Stream<User?> get changes => _auth.userChanges();

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> signUp(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await result.user?.sendEmailVerification();
  }

  Future<void> resendVerification() async =>
      _auth.currentUser?.sendEmailVerification();

  Future<void> refreshUser() async {
    await _auth.currentUser?.reload();
    await _auth.currentUser?.getIdToken(true); // updates email_verified claim
  }

  Future<void> signOut() => _auth.signOut();
}
