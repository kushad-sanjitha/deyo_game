

import 'package:firebase_auth/firebase_auth.dart' as auth;

abstract class AuthDataSource {
  String get userId;

  auth.User? get currentUser;

  Future<auth.User?> signUp({
    required String email,
    required String password,
    required String name,
  });

  Future<auth.User?> signIn({
    required String email,
    required String password,
  });
  
  Future<void> signOut();

  Future<auth.User?> signInWithGoogle();
  Future<auth.User?> signInWithFacebook();
  Future<void> sendPasswordResetEmail({required String email});
  Future<void> changePassword({required String oldPassword, required String newPassword});
}