import 'dart:io';
import 'package:deyo_mobile/data/repository/user/user_repository_impl.dart';

class UpdateUserAvatar {
  final UserRepositoryImpl repository;
  UpdateUserAvatar(this.repository);

  Future<Map<String, dynamic>> call(File profileData) async {
    final user = await repository.updateUserProfileAvatar(profileData);
    return user;
  }
}
