import 'package:deyo_mobile/data/models/user.dart';
import 'package:deyo_mobile/data/repository/user/user_repository_impl.dart';

class GetUser {
  final UserRepositoryImpl repository;
  GetUser(this.repository);

  Future<User> call() async {
    final user = await repository.getUserProfile();
    return user;
  }
}
