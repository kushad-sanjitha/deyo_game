import 'dart:developer';
import 'dart:io';

import 'package:deyo_mobile/core/service_locator/service_locator.dart';
import 'package:deyo_mobile/data/models/user.dart';
import 'package:deyo_mobile/data/sources/user/user_datasource.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

class UserService extends UserDataSource {
  final Dio _dio = getIt<Dio>();

  @override
  Future<User> getProfile() async {
    try {
      final response = await _dio.get('auth/profile');

      log("get profile response ${response.data}");

      if (response.statusCode == 200) {
        return User.fromMap(response.data['user']);
      } else {
        throw Exception('Failed to load games');
      }
    } catch (e) {
      rethrow;
    }
  }

  // @override
  // Future<User> updateProfile(Map<String, dynamic> updatedData) async {
  //   try {
  //     final response = await _dio.put('auth/profile', data: updatedData);
  //     if (response.statusCode == 200) {
  //       return User.fromMap(response.data['user']);
  //     } else {
  //       throw Exception('Failed to update profile');
  //     }
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  @override
  Future<User> updateProfile(
      Map<String, dynamic> updatedData, File? imageFile) async {
    try {
      late Response response;

      //print("object ${updatedData.toString()}");

      if (imageFile != null) {
        final mimeType = lookupMimeType(imageFile.path); 
        final parts = mimeType!.split('/'); 

        final formData = FormData.fromMap({
          ...updatedData,
          'profilePicture': await MultipartFile.fromFile(
            imageFile.path,
            filename: 'avatar_${DateTime.now().millisecondsSinceEpoch}.${parts[1]}',
            contentType: MediaType(parts[0], parts[1]),
          ),

        });

        print("form data $formData");

        response = await _dio.put(
          'auth/profile',
          data: formData,
          options: Options(
            contentType: 'multipart/form-data',
          ),
          onSendProgress: (sent, total) {
            print(
                'Upload progress: ${(sent / total * 100).toStringAsFixed(0)}%');
          },
        );
      } else {
        final formData = FormData.fromMap({
          ...updatedData,
        });

        response = await _dio.put(
          'auth/profile',
          data: formData,
          options: Options(
            contentType: 'application/json',
          ),
        );
      }

      if (response.statusCode == 200) {
        return User.fromMap(response.data['user']);
      } else {
        throw Exception('Failed to update profile: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(
            'Server error: ${e.response?.data['message'] ?? e.response?.statusCode}');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  @override
  Future<List<User>> getAllUsers() async {
    try {
      final response = await _dio.get('users');
      if (response.statusCode == 200) {
        List<dynamic> usersJson = response.data['data'];
        List<User> users = usersJson
            .map((userMap) => User.fromMap(userMap as Map<String, dynamic>))
            .toList();
        return users;
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> updateUserProfileAvatar(File file) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          file.path,
          filename: 'avatar_${DateTime.now().millisecondsSinceEpoch}.png',
        ),
      });

      final response = await _dio.post(
        'upload',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
        onSendProgress: (sent, total) {
          print('Upload progress: ${(sent / total * 100).toStringAsFixed(0)}%');
        },
      );

      if (response.statusCode == 200) {
        print('Upload successful: ${response.data}');
        return response.data;
      } else {
        print('Upload failed with status: ${response.statusCode}');
        print('Server response: ${response.data}');
        return {};
      }
    } on DioException catch (e) {
      print('Dio error uploading avatar: ${e.message}');
      if (e.response != null) {
        print('Server response: ${e.response?.data}');
      }
      throw Exception('Failed to load users');
    } catch (e) {
      throw Exception('Failed to load users');
    }
  }
}
