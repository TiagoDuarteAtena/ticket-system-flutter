import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_system/models/user.dart';

class AuthService {
  static User? currentUser;

  static void login(User user) {
    currentUser = user;
  }

static Future<void> logout() async {
  currentUser = null;

  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('auth_token');
}
}

bool checkIfUserIsAdmin() {
  final user = AuthService.currentUser;
  return user != null && user.role  == 'admin' /*&& user.name == user.name */;
}