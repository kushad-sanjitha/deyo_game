import 'package:deyo_mobile/data/models/user.dart';
import 'package:deyo_mobile/data/repository/user/user_repository_impl.dart';

class GetAllUsers {
  final UserRepositoryImpl repository;
  GetAllUsers(this.repository);


  Future<List<User>> call() async {
    final users = await repository.getAllUsers();
    return users;
  }

}
