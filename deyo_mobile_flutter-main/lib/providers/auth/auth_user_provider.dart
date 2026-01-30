import 'dart:developer';

import 'package:deyo_mobile/data/sources/auth/auth_firebase_service.dart';
import 'package:deyo_mobile/domain/usecases/auth/change_password.dart';
import 'package:deyo_mobile/domain/usecases/auth/sigin.dart';
import 'package:deyo_mobile/domain/usecases/auth/signout.dart';
import 'package:deyo_mobile/domain/usecases/auth/signup.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter/foundation.dart';

class AuthUserProvider with ChangeNotifier {
  final SignInWithEmail signIn;
  final SignUpWithEmail signUp;
  final SignOut signOut;
  final ChangePassword changePassword;

  AuthUserProvider({
    required this.signIn,
    required this.signUp,
    required this.signOut,
    required this.changePassword,
  });

  auth.User? currentUser;
  bool isLoading = false;
  String? error;

  Future<void> login(String email, String password) async {
    try {
      isLoading = true;
      notifyListeners();
      currentUser = await signIn(email, password);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String email, String password, String name) async {
    try {
      isLoading = true;
      notifyListeners();
      currentUser = await signUp(email, password, name);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await signOut();
    currentUser = null;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    log("signInWithGoogle");
    try {
      isLoading = true;
      notifyListeners();
      currentUser = await signIn.google();
    } catch (e) {
      error = _formatError(e);
      log("signInWithGoogle ${error.toString()}");
      throw _formatError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithFacebook() async {
    try {
      isLoading = true;
      notifyListeners();
      currentUser = await signIn.facebook();
    } catch (e) {
      error = e.toString();
      throw _formatError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      isLoading = true;
      notifyListeners();
      await signIn.sendPasswordResetEmail(email: email);
      error = null; // Clear any previous errors
      // developer.log('Password reset email sent to $email',
      //     name: 'AuthUserProvider');
    } catch (e) {
      error = _formatError(e);
      //developer.log('Password reset error: $error', name: 'AuthUserProvider');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> passwordChange(String oldPassword, String newPassword) async {
    try {
      isLoading = true;
      notifyListeners();
      await changePassword(oldPassword, newPassword);
      error = null;
      //developer.log('Password changed successfully', name: 'AuthUserProvider');
    } catch (e) {
      error = _formatError(e);
      //developer.log('Change password error: $error', name: 'AuthUserProvider');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _formatError(dynamic e) {
    if (e is AuthError) {
      return e.message;
    } else if (e is FirebaseAuthError) {
      return e.message;
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}
