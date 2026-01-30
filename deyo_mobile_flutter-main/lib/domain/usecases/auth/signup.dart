

import 'package:deyo_mobile/data/repository/auth/auth_repository_impl.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

class SignUpWithEmail {
  final AuthRepositoryImpl repository;
  SignUpWithEmail(this.repository);

  Future<auth.User?> call(String email, String password, String name) {
    return repository.signUp(email: email, password: password, name: name);
  }
}
