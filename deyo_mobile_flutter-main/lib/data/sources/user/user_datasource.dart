import 'dart:io';

import 'package:deyo_mobile/data/models/user.dart';

abstract class UserDataSource {
  Future<User> getProfile();

  Future<User> updateProfile(Map<String, dynamic> updatedData,File? imageFile);

  Future<Map<String,dynamic>> updateUserProfileAvatar(File file);

  Future<List<User>> getAllUsers();
}
