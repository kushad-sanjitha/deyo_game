// all_users_provider.dart
import 'dart:async';
import 'package:deyo_mobile/data/models/user.dart';
import 'package:deyo_mobile/domain/usecases/user/get_all_users.dart';
import 'package:flutter/material.dart';

class AllUsersProvider extends ChangeNotifier {
  final GetAllUsers getAllUsers;
  List<User> _users = [];
  List<User> _sortedUsers = [];
  String? error;
  bool _isLoading = false;
  Timer? _debounce;

  List<User> get users => _sortedUsers;
  bool get isLoading => _isLoading;

  AllUsersProvider({required this.getAllUsers});

  Future<void> fetchAllUsers() async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(Duration(milliseconds: 500), () async {
      _isLoading = true;
      error = null;
      notifyListeners();

      try {
        _users = await getAllUsers();
        _sortedUsers = [..._users]..sort((a, b) => b.totalScore.compareTo(a.totalScore));

      } catch (e) {
        error = e.toString();
        _sortedUsers = [];
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  void setUsers(List<User> users) {
    _users = users;
    _sortedUsers = [... _users]..sort((a, b) => b.totalScore.compareTo(a.totalScore));
    notifyListeners();
  }

  void clearUsers() {
    _users = [];
    _sortedUsers = [];
    notifyListeners();
  }
}