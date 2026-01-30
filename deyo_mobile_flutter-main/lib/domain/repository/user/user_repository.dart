import 'dart:io';

import 'package:deyo_mobile/data/models/user.dart';

abstract class UserRepository {
  Future<User> getUserProfile();

  Future<User> updateUserProfile(Map<String, dynamic> profileData,File imageFile);

  Future<Map<String,dynamic>> updateUserProfileAvatar(File file);

  Future<List<User>> getAllUsers();
}
