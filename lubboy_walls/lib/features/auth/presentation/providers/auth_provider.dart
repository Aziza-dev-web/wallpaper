import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/config/app_config.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  if (!AppConfig.isFirebaseReady) return Stream.value(null);
  return FirebaseAuth.instance.authStateChanges();
});

final authControllerProvider = Provider((ref) => AuthController());

class AuthController {
  final _googleSignIn = GoogleSignIn();

  Future<User?> signInWithGoogle() async {
    if (!AppConfig.isFirebaseReady) return null;

    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final cred = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCred = await FirebaseAuth.instance.signInWithCredential(cred);
    final user = userCred.user;

    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoUrl': user.photoURL,
        'lastLoginAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    return user;
  }

  Future<void> signOut() async {
    if (!AppConfig.isFirebaseReady) return;
    await _googleSignIn.signOut();
    await FirebaseAuth.instance.signOut();
  }
}
