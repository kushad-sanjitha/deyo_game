import 'dart:developer';

import 'package:deyo_mobile/data/repository/auth/auth_repository_impl.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

class SignInWithEmail {
  final AuthRepositoryImpl repository;
  SignInWithEmail(this.repository);

  Future<auth.User?> call(String email, String password) async {
    final user = await repository.signIn(email: email, password: password);
    return user;
  }

  Future<auth.User?> google() async {
    log("SignInWithEmail google");
    try {
      final user = await repository.signInWithGoogle();
      return user;
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  Future<auth.User?> facebook() async {
    try {
      final user = await repository.signInWithFacebook();
      return user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await repository.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      rethrow;
    }
  }
}
