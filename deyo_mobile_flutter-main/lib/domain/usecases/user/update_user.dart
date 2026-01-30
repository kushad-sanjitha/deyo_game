import 'dart:io';

import 'package:deyo_mobile/data/models/user.dart';
import 'package:deyo_mobile/data/repository/user/user_repository_impl.dart';

class UpdateUser {
  final UserRepositoryImpl repository;
  UpdateUser(this.repository);

  Future<User> call(Map<String, dynamic> profileData,File? imageFile) async {
    final user = await repository.updateUserProfile(profileData,imageFile);
    return user;
  }
}
