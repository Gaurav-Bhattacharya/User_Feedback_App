import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:user_feedback_app/core/error/exception.dart';

import '../models/owner_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<OwnerModel> signInWithGoogle();
  Future<void> signOut();
  OwnerModel? getCurrentOwner();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required this._firebaseAuth,
    required this._googleSignIn,
  });

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  @override
  Future<OwnerModel> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('Google Sign-In was cancelled.');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user == null) {
        throw const AuthException('Unable to retrieve signed-in user.');
      }

      return OwnerModel.fromFirebaseUser(user);
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Firebase authentication failed.');
    } catch (e) {
      throw AuthException('Google Sign-In failed: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await Future.wait<void>([
        _googleSignIn.signOut(),
        _firebaseAuth.signOut(),
      ]);
    } catch (e) {
      throw AuthException('Sign-out failed: $e');
    }
  }

  @override
  OwnerModel? getCurrentOwner() {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return OwnerModel.fromFirebaseUser(user);
  }
}