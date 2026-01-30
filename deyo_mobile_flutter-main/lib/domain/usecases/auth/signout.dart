

import 'package:deyo_mobile/data/repository/auth/auth_repository_impl.dart';

class SignOut {
  final AuthRepositoryImpl repository;

  SignOut(this.repository);

  Future<void> call() async {
    try {
      await repository.signOut();
    } catch (e) {
      rethrow; // Re-throw the error for further handling if needed
    }
  }
}
