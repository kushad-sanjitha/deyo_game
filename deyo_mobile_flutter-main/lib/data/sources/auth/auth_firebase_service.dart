import 'dart:convert';
import 'dart:developer';

import 'package:deyo_mobile/core/api/api_config.dart';
import 'package:deyo_mobile/data/sources/auth/auth_datasource.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class AuthError implements Exception {
  final String message;
  final String? code;

  AuthError(this.message, {this.code});

  @override
  String toString() => message;
}

class FirebaseAuthError extends AuthError {
  FirebaseAuthError(String message, {String? code})
      : super(message, code: code);

  factory FirebaseAuthError.fromFirebase(auth.FirebaseAuthException e) {
    String message;
    switch (e.code) {
      case 'account-exists-with-different-credential':
        message = 'An account already exists with a different credential';
        break;
      case 'invalid-credential':
        message = 'Invalid credentials provided';
        break;
      case 'user-disabled':
        message = 'This user account has been disabled';
        break;
      case 'user-not-found':
        message = 'No user found with these credentials';
        break;
      case 'wrong-password':
        message = 'Incorrect old password';
        break;
      case 'email-already-in-use':
        message = 'The email address is already in use';
        break;
      case 'weak-password':
        message = 'The new password is too weak';
        break;
      case 'requires-recent-login':
        message = 'Please sign in again to change your password';
        break;
      default:
        message = e.message ?? 'An authentication error occurred';
    }
    return FirebaseAuthError(message, code: e.code);
  }

  @override
  String toString() => message;
}

class AuthService extends AuthDataSource {
  final auth.FirebaseAuth _firebaseAuth;
  GoogleSignIn? _googleSignIn;
  //final GoogleSignIn _googleSignIn;
  final FacebookAuth _facebookAuth;

  @override
  String get userId => _firebaseAuth.currentUser?.uid ?? '';

  @override
  auth.User? get currentUser => auth.FirebaseAuth.instance.currentUser;

  //AuthService({auth.FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth ?? auth.FirebaseAuth.instance;

  AuthService({
    auth.FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    FacebookAuth? facebookAuth,
  })  : _firebaseAuth = firebaseAuth ?? auth.FirebaseAuth.instance,
        _googleSignIn = googleSignIn,
        _facebookAuth = facebookAuth ?? FacebookAuth.instance;

  GoogleSignIn _getGoogleSignIn() {
    return _googleSignIn ??= GoogleSignIn(scopes: [
      'email',
    ]);
  }

  @override
  Future<auth.User?> signUp(
      {required String email,
      required String password,
      required String name}) async {
    try {
      final userCred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update name after signup
      await userCred.user?.updateDisplayName(name);
      await _addUserIfNotExist();

      return userCred.user;
    } on auth.FirebaseAuthException catch (e) {
      return Future.error('Sign up failed: ${e.message}');
    } catch (e) {
      return Future.error('An error occurred during sign up: ${e.toString()}');
    }
  }

  @override
  Future<auth.User?> signIn(
      {required String email, required String password}) async {
    try {
      final userCred = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // await _addUserIfNotExist();
      return userCred.user;
    } on auth.FirebaseAuthException catch (e) {
      return Future.error('Sign in failed: ${e.message}');
    } catch (e) {
      return Future.error('An error occurred during sign in: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      return Future.error('Sign out failed: ${e.toString()}');
    }
  }

  Future<void> _addUserIfNotExist() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return;

    final response = await http.post(
      Uri.parse('${ApiConfig.BASE_URL}api/v1/auth/add-user'),
      headers: {
        'Content-Type': 'application/json',
        // 'Authorization': 'Bearer ${await user.getIdToken()}',
      },
      body: jsonEncode({
        'email': user.email,
        'name': user.displayName ?? '',
      }),
    );

    if (response.statusCode != 201) {
      //throw Exception('Failed to add user: ${response.body}');
    }
  }

  @override
  Future<auth.User?> signInWithGoogle({bool silent = false}) async {
    try {
      final googleSignIn = _getGoogleSignIn();

      GoogleSignInAccount? googleUser;
      // if (silent) {
      //   // Attempt silent sign-in first
      //   googleUser = await googleSignIn.signInSilently().catchError((e) {
      //     log('Silent sign-in failed: $e');
      //     return null; // Fallback to regular sign-in if silent fails
      //   });
      // }

      // If silent sign-in fails or isn't requested, proceed with regular sign-in
      googleUser ??= await googleSignIn.signIn();

      if (googleUser == null) {
        throw AuthError('Google sign-in cancelled by user', code: 'cancelled');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // if (googleAuth.accessToken == null || googleAuth.idToken == null) {
      //   throw AuthError('Failed to obtain Google authentication tokens',
      //       code: 'token-error');
      // }

      final credential = auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      // Ensure user is added to backend
      await _addUserIfNotExist();

      return userCredential.user;
    } on auth.FirebaseAuthException catch (e) {
      log('FirebaseAuthException: ${e.code}, ${e.message}',
          stackTrace: e.stackTrace);
      throw FirebaseAuthError.fromFirebase(e);
    } on PlatformException catch (e, stack) {
      // Handle platform-specific errors (e.g., Google Play Services unavailable)
      log('PlatformException: ${e.code}, ${e.message}', stackTrace: stack);
      throw AuthError(
        'Google sign-in failed: ${e.message ?? 'Platform error'}',
        code: e.code,
      );
    } catch (e, stackTrace) {
      log('Unexpected error during Google sign-in: $e', stackTrace: stackTrace);
      throw AuthError(
        'An unexpected error occurred during Google sign-in: ${e.toString()}',
        code: 'unexpected-error',
      );
    }
  }
  // Future<auth.User?> signInWithGoogle() async {
  //   log("AuthService signInWithGoogle");
  //   try {
  //     final googleSignIn = _getGoogleSignIn();
  //     final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
  //     // if (googleUser == null) {
  //     //   throw AuthError('Google sign-in cancelled by user', code: 'cancelled');
  //     // }
  //
  //     final GoogleSignInAuthentication googleAuth = await googleUser!.authentication;
  //
  //     // if (googleAuth.accessToken == null || googleAuth.idToken == null) {
  //     //   throw AuthError('Failed to obtain Google authentication tokens', code: 'token-error');
  //     // }
  //
  //     final credential = auth.GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );
  //
  //     final userCredential = await _firebaseAuth.signInWithCredential(credential);
  //     await _addUserIfNotExist();
  //
  //     return userCredential.user;
  //   } on auth.FirebaseAuthException catch (e) {
  //     log("FirebaseAuthException ${e}");
  //     throw FirebaseAuthError.fromFirebase(e);
  //   } catch (e) {
  //     log("PlatformException ${e}");
  //     throw AuthError('An unexpected error occurred during Google sign-in: ${e.toString()}', code: 'unexpected-error');
  //   }
  // }

  @override
  Future<auth.User?> signInWithFacebook() async {
    try {
      final LoginResult result = await _facebookAuth.login(
        permissions: ['email', 'public_profile'],
      );

      switch (result.status) {
        case LoginStatus.cancelled:
          throw AuthError('Facebook login cancelled by user',
              code: 'cancelled');
        case LoginStatus.failed:
          throw AuthError(
              'Facebook login failed: ${result.message ?? 'Unknown error'}',
              code: 'facebook-login-failed');
        case LoginStatus.operationInProgress:
          throw AuthError('Facebook login operation in progress',
              code: 'operation-in-progress');
        case LoginStatus.success:
          if (result.accessToken?.tokenString == null) {
            throw AuthError('Failed to obtain Facebook access token',
                code: 'token-error');
          }

          final credential = auth.FacebookAuthProvider.credential(
              result.accessToken!.tokenString);
          final userCredential =
              await _firebaseAuth.signInWithCredential(credential);
          await _addUserIfNotExist();

          return userCredential.user;
      }
    } on auth.FirebaseAuthException catch (e) {
      throw FirebaseAuthError.fromFirebase(e);
    } catch (e) {
      print("signInWithFacebook " + e.toString());
      throw AuthError(
          'An unexpected error occurred during Facebook sign-in: ${e.toString()}',
          code: 'unexpected-error');
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on auth.FirebaseAuthException catch (e) {
      throw FirebaseAuthError.fromFirebase(e);
    } catch (e) {
      throw AuthError('Failed to send password reset email: ${e.toString()}',
          code: 'unexpected-error');
    }
  }

  Future<void> changePassword(
      {required String oldPassword, required String newPassword}) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw AuthError('No user is currently signed in', code: 'no-user');
      }
      if (user.email == null) {
        throw AuthError('User email is not available', code: 'no-email');
      }

      // Reauthenticate the user
      final credential = auth.EmailAuthProvider.credential(
        email: user.email!,
        password: oldPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Update the password
      await user.updatePassword(newPassword);
    } on auth.FirebaseAuthException catch (e) {
      throw FirebaseAuthError.fromFirebase(e);
    } catch (e) {
      throw AuthError('Failed to change password: ${e.toString()}',
          code: 'unexpected-error');
    }
  }
}
