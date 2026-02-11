import '../database/database_helper.dart';
import '../model/admin.dart';

class AuthService {
  static Future<AdminModel?> login(String username, String password) async {
    final dbResult = await DatabaseHelper.instance.login(username, password);
    if (dbResult != null) {
      return AdminModel.fromMap(dbResult);
    }
    return null;
  }
}
