
import 'dart:developer';

import 'package:deyo_mobile/data/sources/auth/auth_datasource.dart';
import 'package:deyo_mobile/data/sources/auth/auth_firebase_service.dart';
import 'package:deyo_mobile/domain/repository/auth/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<auth.User?> signIn({required String email, required String password}) async {
    final user = await remoteDataSource.signIn(email: email, password: password);
    return user;
  }

  @override
  Future<auth.User?> signUp({required String email, required String password, required String name}) async {
    final user = await remoteDataSource.signUp(name: name, email: email, password: password);
    return user;
  }

  @override
  Future<void> signOut() async {
    await remoteDataSource.signOut();
  }

  @override
  Future<auth.User?> signInWithGoogle() async {
    log("AuthRepositoryImpl signInWithGoogle");
    try {
      return await remoteDataSource.signInWithGoogle();
    } on AuthError {
      rethrow;
    } catch (e) {
      print("AuthRepositoryImpl ${e.toString()}");
      throw AuthError('Unexpected error during Google sign-in: ${e.toString()}', code: 'unexpected-error');
    }
  }

  @override
  Future<auth.User?> signInWithFacebook() async {
    try {
      return await remoteDataSource.signInWithFacebook();
    } on AuthError {
      rethrow;
    } catch (e) {
      throw AuthError('Unexpected error during Facebook sign-in: ${e.toString()}', code: 'unexpected-error');
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email: email.trim());
    } on AuthError {
      rethrow;
    } catch (e) {
      throw AuthError('Unexpected error during password reset: ${e.toString()}', code: 'unexpected-error');
    }
  }

    @override
  Future<void> changePassword({required String oldPassword, required String newPassword}) async {
    try {
      await remoteDataSource.changePassword(oldPassword: oldPassword, newPassword: newPassword);
    } on AuthError {
      rethrow;
    } catch (e) {
      throw AuthError('Unexpected error during password change: ${e.toString()}', code: 'unexpected-error');
    }
  }
}
