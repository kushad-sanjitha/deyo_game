import 'package:deyo_mobile/data/repository/auth/auth_repository_impl.dart';

class ChangePassword {
  final AuthRepositoryImpl repository;

  ChangePassword(this.repository);

  Future<void> call(String oldPassword, String newPassword) async {
    try {
      await repository.changePassword(
          oldPassword: oldPassword, newPassword: newPassword);
    } catch (e) {
      rethrow;
    }
  }
}
