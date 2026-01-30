import 'dart:developer';
import 'dart:io';

import 'package:deyo_mobile/data/models/user.dart';
import 'package:deyo_mobile/domain/usecases/user/get_user.dart';
import 'package:deyo_mobile/domain/usecases/user/update_user.dart';
import 'package:deyo_mobile/domain/usecases/user/update_user_avatar.dart';
import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  final GetUser getUser;
  final UpdateUser updateUser;
  final UpdateUserAvatar updateUserAvatar;

  UserProvider({
    required this.getUser,
    required this.updateUser,
    required this.updateUserAvatar,
  });

  String? error;
  bool isLoading = false;

  User _user = User(
    id: '',
    name: '',
    email: '',
    lastUpdated: DateTime.now(),
    currentLevel: {},
    fluttermoji: null,
    currentScore: 0,
    totalScore: 0,
    currentRound: 0,
    isLevelCompleted: false,
    isGameCompleted: false,
  );

  User get user => _user;
  bool get isUserLoading => isLoading;

  Future<void> fetchUser() async {
    try {
      isLoading = true;
      log('UserProvider: Starting fetchUser'); // Debug log
      notifyListeners();
      _user = await getUser();
      log('UserProvider: fetchUser completed, user.name: ${_user.name}'); // Debug log
      isLoading = false;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      log('UserProvider: fetchUser error: $error'); // Debug log
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserProfile(
      Map<String, dynamic> updatedData, File? imageFile) async {
    try {
      _user = await updateUser(updatedData, imageFile);
      notifyListeners();
    } catch (e) {
      error = e.toString();
    }
  }

  Future<void> updateUserProfileAvatar(File file) async {
    try {
      await updateUserAvatar(file);
      notifyListeners();
    } catch (e) {
      error = e.toString();
    }
  }

  void setUser(Map<String, dynamic> user) {
    _user = User.fromMap(user);
    notifyListeners();
  }

  void setUserFromModel(User user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = User(
      id: '',
      name: '',
      email: '',
      fluttermoji: null,
      lastUpdated: null,
      currentLevel: {},
      currentScore: 0,
      totalScore: 0,
      currentRound: 0,
    );
    notifyListeners();
  }
}
