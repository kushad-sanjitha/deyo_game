import 'dart:io';

import 'package:deyo_mobile/data/models/user.dart';
import 'package:deyo_mobile/data/sources/user/user_datasource.dart';
import 'package:deyo_mobile/domain/repository/user/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserDataSource remoteDataSource;

  UserRepositoryImpl(this.remoteDataSource);

  @override
  Future<User> getUserProfile() async {
    final user = await remoteDataSource.getProfile();
    return user;
  }

  @override
  Future<User> updateUserProfile(
      Map<String, dynamic> updatedData, File? imageFile) async {
    final user = await remoteDataSource.updateProfile(updatedData, imageFile);
    return user;
  }

  @override
  Future<List<User>> getAllUsers() async {
    final users = await remoteDataSource.getAllUsers();
    return users;
  }

  @override
  Future<Map<String, dynamic>> updateUserProfileAvatar(File file) async {
    final users = await remoteDataSource.updateUserProfileAvatar(file);
    return users;
  }
}
