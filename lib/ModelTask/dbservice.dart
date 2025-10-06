import 'package:easysafe/ModelTask/usermoddel.dart';
import 'UserDb.dart';

class DbService {
  Future<int> addUser(UserModel user) async =>
      await DatabaseHelper.instance.insertUser(user);
  Future<List<UserModel>>  fetchUser() async =>
      await DatabaseHelper.instance.getUsers();

  Future<int> removeId(int id) async =>
      await DatabaseHelper.instance.deleteUser(id);

}